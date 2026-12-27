/// A wallpaper-swap observance (vratham): a named list of tithis plus the
/// wallpaper that should be shown on those days and the image to put back.
class Observance {
  const Observance({
    required this.id,
    required this.name,
    required this.tithis,
    required this.wallpaperUri,
    required this.restoreUri,
    required this.enabled,
  });

  final String id;
  final String name;
  final List<int> tithis;
  final String wallpaperUri;
  final String restoreUri;
  final bool enabled;

  bool matches(int tithi) => tithis.contains(tithi);

  Observance copyWith({
    String? id,
    String? name,
    List<int>? tithis,
    String? wallpaperUri,
    String? restoreUri,
    bool? enabled,
  }) {
    return Observance(
      id: id ?? this.id,
      name: name ?? this.name,
      tithis: tithis ?? this.tithis,
      wallpaperUri: wallpaperUri ?? this.wallpaperUri,
      restoreUri: restoreUri ?? this.restoreUri,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'n': name,
        't': tithis,
        'w': wallpaperUri,
        'r': restoreUri,
        'e': enabled,
      };

  static Observance fromJson(Map<String, dynamic> o) => Observance(
        id: o['id'] as String? ?? '',
        name: o['n'] as String? ?? '',
        tithis: ((o['t'] as List<dynamic>?) ?? const []).map((e) => (e as num).toInt()).toList(),
        wallpaperUri: o['w'] as String? ?? '',
        restoreUri: o['r'] as String? ?? '',
        enabled: o['e'] as bool? ?? true,
      );
}

/// Presets offered when adding an observance. `(label, tithi numbers)`.
const List<(String, List<int>)> observancePresets = [
  ('Pradosham (Trayodasi, both pakshas)', [13, 28]),
  ('Skanda Shasti (Sukla Shasti)', [6]),
  ('Krsna Shasti (theipirai)', [21]),
  ('Shasti (both pakshas)', [6, 21]),
  ('Ekadasi (both pakshas)', [11, 26]),
  ('Ekadasi (Sukla only)', [11]),
  ('Purnima', [15]),
  ('Amavasya', [30]),
  ('Sankranti / month start (Pratipada)', [1, 16]),
  ('Custom - choose tithis yourself', []),
];

/// A shraddha record: date/time of passing and place.
class ShraddhaRecord {
  const ShraddhaRecord({required this.name, required this.ms, required this.date, required this.time, required this.place});
  final String name;
  final int ms;
  final String date; // yyyy-MM-dd
  final String time; // HH:mm (IST)
  final String place;

  Map<String, dynamic> toJson() => {'n': name, 'ms': ms, 'd': date, 't': time, 'p': place};

  static ShraddhaRecord fromJson(Map<String, dynamic> o) => ShraddhaRecord(
        name: o['n'] as String? ?? 'Unnamed',
        ms: (o['ms'] as num?)?.toInt() ?? 0,
        date: o['d'] as String? ?? '',
        time: o['t'] as String? ?? '',
        place: o['p'] as String? ?? '',
      );
}

/// Everything the app persists, in one JSON document (`vakyanaal_prefs.json`).
class PrefsData {
  PrefsData({
    this.themeMode = 'system',
    this.lang = 'en',
    this.tithiBasis = 'sunrise',
    this.locName = 'Dindigul',
    this.lat = 10.3624,
    this.lon = 77.9695,
    this.birthMs = 0,
    this.natalMoon = -1,
    this.natalNak = -1,
    this.birthName = '',
    this.birthDate = '',
    this.birthTime = '',
    this.birthPlace = '',
    this.birthLat = 0,
    this.birthLon = 0,
    this.observances = const [],
    this.records = const [],
    this.notifAsked = false,
    this.poruthamBoy,
    this.poruthamGirl,
    this.morningAlert = false,
    this.morningAlertTime = '07:00',
    this.personalAlerts = false,
    this.elderMode = false,
  });

  String themeMode;
  String lang;
  String tithiBasis;
  String locName;
  double lat;
  double lon;
  int birthMs;
  int natalMoon;
  int natalNak;
  String birthName;
  String birthDate;
  String birthTime;
  String birthPlace;
  double birthLat;
  double birthLon;
  List<Observance> observances;
  List<ShraddhaRecord> records;
  bool notifAsked;
  Map<String, dynamic>? poruthamBoy;
  Map<String, dynamic>? poruthamGirl;
  bool morningAlert;
  String morningAlertTime;
  bool personalAlerts;
  bool elderMode;

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode,
        'lang': lang,
        'tithiBasis': tithiBasis,
        'locName': locName,
        'lat': lat,
        'lon': lon,
        'birthMs': birthMs,
        'natalMoon': natalMoon,
        'natalNak': natalNak,
        'birthName': birthName,
        'birthDate': birthDate,
        'birthTime': birthTime,
        'birthPlace': birthPlace,
        'birthLat': birthLat,
        'birthLon': birthLon,
        'observances': observances.map((o) => o.toJson()).toList(),
        'records': records.map((r) => r.toJson()).toList(),
        'notifAsked': notifAsked,
        'poruthamBoy': poruthamBoy,
        'poruthamGirl': poruthamGirl,
        'morningAlert': morningAlert,
        'morningAlertTime': morningAlertTime,
        'personalAlerts': personalAlerts,
        'elderMode': elderMode,
      };

  static PrefsData fromJson(Map<String, dynamic> o) => PrefsData(
        themeMode: o['themeMode'] as String? ?? 'system',
        lang: o['lang'] as String? ?? 'en',
        tithiBasis: o['tithiBasis'] as String? ?? 'sunrise',
        locName: o['locName'] as String? ?? 'Dindigul',
        lat: (o['lat'] as num?)?.toDouble() ?? 10.3624,
        lon: (o['lon'] as num?)?.toDouble() ?? 77.9695,
        birthMs: (o['birthMs'] as num?)?.toInt() ?? 0,
        natalMoon: (o['natalMoon'] as num?)?.toInt() ?? -1,
        natalNak: (o['natalNak'] as num?)?.toInt() ?? -1,
        birthName: o['birthName'] as String? ?? '',
        birthDate: o['birthDate'] as String? ?? '',
        birthTime: o['birthTime'] as String? ?? '',
        birthPlace: o['birthPlace'] as String? ?? '',
        birthLat: (o['birthLat'] as num?)?.toDouble() ?? 0,
        birthLon: (o['birthLon'] as num?)?.toDouble() ?? 0,
        observances: ((o['observances'] as List<dynamic>?) ?? const [])
            .map((e) => Observance.fromJson(e as Map<String, dynamic>))
            .toList(),
        records: ((o['records'] as List<dynamic>?) ?? const [])
            .map((e) => ShraddhaRecord.fromJson(e as Map<String, dynamic>))
            .toList(),
        notifAsked: o['notifAsked'] as bool? ?? false,
        poruthamBoy: o['poruthamBoy'] is Map ? Map<String, dynamic>.from(o['poruthamBoy'] as Map) : null,
        poruthamGirl: o['poruthamGirl'] is Map ? Map<String, dynamic>.from(o['poruthamGirl'] as Map) : null,
        morningAlert: o['morningAlert'] as bool? ?? false,
        morningAlertTime: o['morningAlertTime'] as String? ?? '07:00',
        personalAlerts: o['personalAlerts'] as bool? ?? false,
        elderMode: o['elderMode'] as bool? ?? false,
      );
}
