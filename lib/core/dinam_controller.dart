import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import 'alerts_plan.dart';
import 'dinam_platform.dart';
import 'jyotisha.dart';
import 'l10n.dart';
import 'models.dart';
import 'porutham.dart';
import 'prefs_store.dart';
import 'tithi.dart';

/// The single source of truth for the app: persisted preferences, loaded
/// ephemeris, the current tab/overlay and every action that changes them.
class DinamController extends ChangeNotifier {
  DinamController({
    required this.platform,
    required this.store,
    DateTime Function()? clock,
    AssetBundle? bundle,
  })  : _clock = clock ?? DateTime.now,
        _bundle = bundle ?? rootBundle;

  final DinamPlatform platform;
  final PrefsStore store;
  final DateTime Function() _clock;
  final AssetBundle _bundle;

  PrefsData prefs = PrefsData();
  bool loaded = false;
  List<(String, double, double)> places = const [];
  List<String> placeStates = const [];

  /// 0 Today · 1 Calendar · 2 Jathagam · 3 Vratham · 4 More.
  int tab = 0;

  /// '' or one of 'rasi', 'about', 'shraddham', 'muhurta'.
  String overlay = '';

  /// Rasi highlighted when the Gochara screen opens from a card.
  int? focusRasi;

  int tabDirection = 0;
  int? calYear;
  int? calMonth;
  bool moonSweepDone = false;

  /// Set to true once the splash reveal has happened (UI-only).
  bool contentReady = false;
  bool revealPending = false;
  bool splashShown = false;

  /// When set, the Today tab shows the panchangam for this day instead of today.
  int? viewDayMs;

  AlertPlan? _plan;
  String _planKey = '';
  String _planDay = '';

  String? _filesDir;
  BirthChart? _chart;
  int _chartKey = 0;

  int get nowMs => _clock().millisecondsSinceEpoch;
  DateTime get now => _clock();

  Tithi get t => Tithi.instance;
  double get lat => prefs.lat;
  double get lon => prefs.lon;

  bool get hasBirth => prefs.birthMs != 0 && prefs.natalMoon >= 0;
  bool get aboutOpen => overlay == 'about';
  bool get rasiOpen => overlay == 'rasi';
  bool get shraddhamOpen => overlay == 'shraddham';
  bool get muhurtaOpen => overlay == 'muhurta';

  int basisMoment(int ms) => prefs.tithiBasis == 'sunrise'
      ? Tithi.instance.sunriseFor(ms, lat, lon)
      : Tithi.instance.sunsetFor(ms, lat, lon);

  /// The birth chart, recomputed only when birth details change.
  BirthChart? get birthChart {
    if (!hasBirth) return null;
    final usePlace = prefs.birthLat != 0 || prefs.birthLon != 0;
    final blat = usePlace ? prefs.birthLat : lat;
    final blon = usePlace ? prefs.birthLon : lon;
    final key = Object.hash(prefs.birthMs, blat, blon);
    if (_chart == null || key != _chartKey) {
      _chart = BirthChart.compute(
        birthMs: prefs.birthMs,
        lat: blat,
        lon: blon,
        place: prefs.birthPlace,
      );
      _chartKey = key;
    }
    return _chart;
  }

  /// Gochara reading for the user's Moon sign (or today's Moon before birth
  /// details are saved).
  GocharaReading get todayReading {
    final rasi = prefs.natalMoon >= 0 ? prefs.natalMoon : Tithi.instance.moonSignAt(nowMs);
    return GocharaReading.forRasi(rasi, nowMs);
  }

  Future<void> load() async {
    try {
      final raw = await store.read();
      if (raw != null && raw.isNotEmpty) {
        prefs = PrefsData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      }
    } catch (_) {
      prefs = PrefsData();
    }
    L10n.set(prefs.lang);
    await Tithi.instance.load(_bundle);
    try {
      final raw = await _bundle.loadString('assets/data/places.json');
      final arr = (jsonDecode(raw) as Map<String, dynamic>)['places'] as List<dynamic>;
      final list = <(String, double, double)>[];
      final states = <String>[];
      for (final e in arr) {
        final row = e as List<dynamic>;
        list.add((row[0] as String, (row[1] as num).toDouble(), (row[2] as num).toDouble()));
        states.add(row.length > 3 ? row[3] as String : 'India');
      }
      places = list;
      placeStates = states;
    } catch (_) {
      places = const [
        ('Dindigul', 10.3624, 77.9695),
        ('Chennai', 13.0827, 80.2707),
        ('Madurai', 9.9252, 78.1198),
        ('Coimbatore', 11.0168, 76.9558),
        ('Tiruchirappalli', 10.7905, 78.7047),
        ('Salem', 11.6643, 78.1460),
      ];
      placeStates = const ['Tamil Nadu', 'Tamil Nadu', 'Tamil Nadu', 'Tamil Nadu', 'Tamil Nadu', 'Tamil Nadu'];
    }
    loaded = true;
    notifyListeners();
    await _save(notify: false);
    unawaited(platform.scheduleJobs());
    unawaited(platform.evaluateNow());
    unawaited(platform.checkChandraNow());
  }

  Future<String> filesDir() async => _filesDir ??= await store.filesDir();

  AlertPlan _alertPlan() {
    if (!Tithi.instance.loaded) {
      return const AlertPlan(morning: {}, personal: {}, widget: {});
    }
    final day = Tithi.dayStartOf(nowMs);
    final key = [
      day,
      prefs.lat,
      prefs.lon,
      prefs.tithiBasis,
      prefs.lang,
      prefs.birthMs,
      prefs.natalMoon,
      prefs.natalNak,
      prefs.morningAlert,
      prefs.personalAlerts,
    ].join('|');
    if (_plan != null && key == _planKey && day.toString() == _planDay) return _plan!;
    _plan = buildAlertPlan(
      prefs: prefs,
      nowMs: nowMs,
      lat: lat,
      lon: lon,
    );
    _planKey = key;
    _planDay = day.toString();
    return _plan!;
  }

  Map<String, dynamic> _alertMap(Map<String, AlertEntry> m) => {
        for (final e in m.entries) e.key: e.value.toJson(),
      };

  Map<String, dynamic> _widgetMap(Map<String, WidgetDayInfo> m) => {
        for (final e in m.entries) e.key: e.value.toJson(),
      };

  Map<String, dynamic> nativeState() {
    final plan = _alertPlan();
    return {
      'lat': prefs.lat,
      'lon': prefs.lon,
      'tithiBasis': prefs.tithiBasis,
      'lang': prefs.lang,
      'natalMoon': prefs.natalMoon,
      'observances': prefs.observances.map((o) => o.toJson()).toList(),
      'dailyAlert': prefs.morningAlert,
      'dailyAlertTime': prefs.morningAlertTime,
      'personalAlerts': prefs.personalAlerts,
      'morningAlerts': _alertMap(plan.morning),
      'personalAlertsPlan': _alertMap(plan.personal),
      'widgetDays': _widgetMap(plan.widget),
    };
  }

  Future<void> _save({bool notify = true}) async {
    try {
      await store.write(jsonEncode(prefs.toJson()));
    } catch (_) {}
    unawaited(platform.syncState(jsonEncode(nativeState())));
    if (notify) notifyListeners();
  }

  // -------------------------------------------------------------- language
  Future<void> setLang(String code) async {
    prefs.lang = code == 'ta' ? 'ta' : 'en';
    L10n.set(prefs.lang);
    _chart = null;
    await _save();
  }

  // ------------------------------------------------------------- alerts
  Future<void> setMorningAlert(bool on) async {
    prefs.morningAlert = on;
    await _save();
    unawaited(platform.scheduleJobs());
  }

  Future<void> setMorningAlertTime(String hhmm) async {
    prefs.morningAlertTime = hhmm;
    await _save();
    unawaited(platform.scheduleJobs());
  }

  Future<void> setPersonalAlerts(bool on) async {
    prefs.personalAlerts = on;
    await _save();
    unawaited(platform.scheduleJobs());
  }

  // ------------------------------------------------------------ elder mode
  Future<void> setElderMode(bool on) async {
    prefs.elderMode = on;
    await _save();
  }

  // ------------------------------------------------------------ porutham
  Future<void> setMatchPerson({required bool boy, MatchPerson? person}) async {
    if (boy) {
      prefs.poruthamBoy = person?.toJson();
    } else {
      prefs.poruthamGirl = person?.toJson();
    }
    await _save();
  }

  MatchPerson? get matchBoy => MatchPerson.fromJson(prefs.poruthamBoy);
  MatchPerson? get matchGirl => MatchPerson.fromJson(prefs.poruthamGirl);

  // ------------------------------------------------------------ view date
  void setViewDay(int? ms) {
    viewDayMs = ms;
    notifyListeners();
  }

  // ------------------------------------------------------------- backup
  String exportBackupJson() =>
      const JsonEncoder.withIndent('  ').convert(prefs.toJson());

  Future<bool> restoreBackupJson(String raw) async {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return false;
      final restored = PrefsData.fromJson(decoded);
      if (restored.lang != 'ta' && restored.lang != 'en') restored.lang = 'en';
      prefs = restored;
      L10n.set(prefs.lang);
      _chart = null;
      _planKey = '';
      viewDayMs = null;
      await _save();
      unawaited(platform.scheduleJobs());
      unawaited(platform.evaluateNow());
      unawaited(platform.checkChandraNow());
      return true;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------- theme
  Future<void> cycleTheme() async {
    final cur = prefs.themeMode;
    prefs.themeMode = cur == 'system' ? 'light' : (cur == 'light' ? 'dark' : 'system');
    await _save();
  }

  Future<void> setThemeMode(String mode) async {
    prefs.themeMode = mode;
    await _save();
  }

  // ------------------------------------------------------------- location
  Future<void> toggleBasis() async {
    prefs.tithiBasis = prefs.tithiBasis == 'sunrise' ? 'sunset' : 'sunrise';
    await _save();
  }

  Future<void> setBasis(String basis) async {
    prefs.tithiBasis = basis;
    await _save();
  }

  Future<void> setLocation(String name, double lat, double lon) async {
    prefs.locName = name;
    prefs.lat = lat;
    prefs.lon = lon;
    await _save();
  }

  // ---------------------------------------------------------------- birth
  Future<void> saveBirth({
    required int birthMs,
    required int natalMoon,
    required int natalNak,
    required String name,
    required String isoDate,
    required String hhmm,
    required String place,
    double? birthLat,
    double? birthLon,
  }) async {
    prefs.birthMs = birthMs;
    prefs.natalMoon = natalMoon;
    prefs.natalNak = natalNak;
    prefs.birthName = name.trim().isEmpty ? 'Me' : name;
    prefs.birthDate = isoDate;
    prefs.birthTime = hhmm;
    prefs.birthPlace = place.trim().isEmpty ? 'Custom' : place;
    prefs.birthLat = birthLat ?? 0;
    prefs.birthLon = birthLon ?? 0;
    _chart = null;
    await _save();
    unawaited(platform.scheduleJobs());
    unawaited(platform.checkChandraNow());
  }

  Future<bool> askNotifications({required bool force}) async {
    if (prefs.notifAsked && !force) return false;
    prefs.notifAsked = true;
    unawaited(_save(notify: false));
    return platform.requestNotificationPermission();
  }

  // ---------------------------------------------------------- observances
  Future<void> addObservance(Observance o) async {
    prefs.observances = [...prefs.observances, o];
    await _save();
  }

  Future<void> replaceObservance(Observance o) async {
    prefs.observances = [
      for (final e in prefs.observances) e.id == o.id ? o : e,
    ];
    await _save();
  }

  Future<void> removeObservance(String id) async {
    prefs.observances = prefs.observances.where((e) => e.id != id).toList();
    await _save();
  }

  Future<void> setObservanceEnabled(String id, bool enabled) async {
    prefs.observances = [
      for (final e in prefs.observances) e.id == id ? e.copyWith(enabled: enabled) : e,
    ];
    await _save();
  }

  Future<String> applyObservanceWallpaper(Observance o) async {
    await platform.captureWallpaper();
    return platform.applyWallpaper(o.wallpaperUri, manual: true);
  }

  Future<String> restoreObservanceWallpaper(Observance o) =>
      platform.restoreWallpaper(o.restoreUri);

  Future<String?> pickImage() async {
    final dir = await filesDir();
    return platform.pickImageFile(dir);
  }

  // ------------------------------------------------------------- records
  Future<void> saveRecord(int index, ShraddhaRecord r) async {
    final list = [...prefs.records];
    if (index >= 0 && index < list.length) {
      list[index] = r;
    } else {
      list.add(r);
    }
    prefs.records = list;
    await _save();
  }

  Future<void> removeRecordAt(int index) async {
    final list = [...prefs.records];
    if (index >= 0 && index < list.length) list.removeAt(index);
    prefs.records = list;
    await _save();
  }

  // ---------------------------------------------------------------- wipe
  Future<void> wipeAll() async {
    final lang = prefs.lang;
    prefs = PrefsData()..lang = lang;
    L10n.set(lang);
    tab = 0;
    overlay = '';
    focusRasi = null;
    calYear = null;
    calMonth = null;
    _chart = null;
    viewDayMs = null;
    _planKey = '';
    await store.wipeFiles();
    await _save();
  }

  // ---------------------------------------------------------- navigation
  void setTab(int i) {
    if (i > tab) {
      tabDirection = 1;
    } else if (i < tab) {
      tabDirection = -1;
    } else {
      tabDirection = 0;
    }
    tab = i;
    overlay = '';
    notifyListeners();
  }

  void openOverlay(String name, {int? rasi}) {
    overlay = name;
    focusRasi = rasi;
    tabDirection = 0;
    notifyListeners();
  }

  void openAbout() => openOverlay('about');

  void openRasi({int? rasi}) => openOverlay('rasi', rasi: rasi);

  void closeOverlay() {
    overlay = '';
    focusRasi = null;
    notifyListeners();
  }

  void shiftCalendarMonth(int delta) {
    var m = (calMonth ?? Tithi.local(nowMs).month - 1) + delta;
    var y = calYear ?? Tithi.local(nowMs).year;
    if (m < 0) {
      m = 11;
      y--;
    }
    if (m > 11) {
      m = 0;
      y++;
    }
    calMonth = m;
    calYear = y;
    notifyListeners();
  }

  void markMoonSweepDone() {
    moonSweepDone = true;
  }

  /// `(luminosity 0..1, waning)` at [momentMs] from the Moon-Sun elongation.
  (double, bool) moonPhaseAt(int momentMs) => Tithi.instance.moonPhaseAt(momentMs);
}
