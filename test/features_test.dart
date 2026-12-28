import 'dart:convert';

import 'package:vakya_naal/core/alerts_plan.dart';
import 'package:vakya_naal/core/dinam_controller.dart';
import 'package:vakya_naal/core/dinam_platform.dart';
import 'package:vakya_naal/core/festivals.dart';
import 'package:vakya_naal/core/l10n.dart';
import 'package:vakya_naal/core/models.dart';
import 'package:vakya_naal/core/muhurta_finder.dart';
import 'package:vakya_naal/core/name_letters.dart';
import 'package:vakya_naal/core/porutham.dart';
import 'package:vakya_naal/core/prefs_store.dart';
import 'package:vakya_naal/core/tithi.dart';
import 'package:vakya_naal/ui/home_shell.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

DateTime fixedNow() => DateTime.utc(2026, 12, 27, 4, 30);

PrefsData fullPrefs({String lang = 'en'}) => PrefsData(
      lang: lang,
      birthMs: DateTime.utc(1990, 8, 15, 5, 0).millisecondsSinceEpoch,
      natalMoon: 4,
      natalNak: 11,
      birthName: 'Meera',
      birthDate: '1990-08-15',
      birthTime: '10:30',
      birthPlace: 'Madurai',
      birthLat: 9.9252,
      birthLon: 78.1198,
      poruthamGirl: const MatchPerson(
        name: 'Anitha',
        ms: 0,
        moonSign: 1,
        nakshatra: 3,
        place: 'Madurai',
        lat: 0,
        lon: 0,
      ).toJson(),
      poruthamBoy: const MatchPerson(
        name: 'Karthik',
        ms: 0,
        moonSign: 4,
        nakshatra: 12,
        place: 'Madurai',
        lat: 0,
        lon: 0,
      ).toJson(),
    );

Future<DinamController> makeController({PrefsData? prefs, FakeDinamPlatform? platform}) async {
  final store = MemoryPrefsStore(prefs == null ? null : jsonEncode(prefs.toJson()));
  return DinamController(
    platform: platform ?? FakeDinamPlatform(),
    store: store,
    clock: fixedNow,
    bundle: rootBundle,
  );
}

Future<void> pumpApp(WidgetTester tester, DinamController c) async {
  tester.view.physicalSize = const Size(720, 1520);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
  await tester.runAsync(() => c.load());
  await tester.pumpWidget(DinamApp(controller: c));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

void expectClean(WidgetTester tester) {
  final e = tester.takeException();
  expect(e, isNull, reason: 'unexpected exception: $e');
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await tester.ensureVisible(f.first);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tap(f.first, warnIfMissed: false);
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

Future<void> tapText(WidgetTester tester, String text) async {
  final f = find.text(text).last;
  await tester.ensureVisible(f);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tap(f, warnIfMissed: false);
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

Future<void> scroll(WidgetTester tester, double dy) async {
  await tester.drag(find.byType(Scrollable).first, Offset(0, dy));
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

void main() {
  tearDown(() => L10n.set('en'));

  group('Porutham engine', () {
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      await Tithi.instance.load();
    });

    test('should return ten poruthams and count matching items', () {
      const girl = MatchPerson(name: 'G', ms: 0, moonSign: 1, nakshatra: 3, place: '', lat: 0, lon: 0);
      const boy = MatchPerson(name: 'B', ms: 0, moonSign: 4, nakshatra: 12, place: '', lat: 0, lon: 0);
      final r = computePorutham(girl, boy, fallbackLat: 10.36, fallbackLon: 77.96);
      expect(r.items.length, 10);
      expect(r.items.map((e) => e.key).toList(), [
        'dina', 'gana', 'mahendra', 'deerga', 'yoni', 'rasi', 'rasiyathipati', 'vashya', 'varna', 'nadi',
      ]);
      expect(r.score, r.items.where((e) => e.passed).length);
      expect(r.verdict, isNotEmpty);
    });

    test('should flag same Nadi and 6-8 rasi placements', () {
      // Ashwini and Ardra are both Adi nadi; Mesham -> Kanni is the 6th.
      const girl = MatchPerson(name: 'G', ms: 0, moonSign: 0, nakshatra: 0, place: '', lat: 0, lon: 0);
      const boy = MatchPerson(name: 'B', ms: 0, moonSign: 5, nakshatra: 5, place: '', lat: 0, lon: 0);
      final r = computePorutham(girl, boy, fallbackLat: 10.36, fallbackLon: 77.96);
      expect(r.items.firstWhere((e) => e.key == 'nadi').passed, isFalse);
      expect(r.items.firstWhere((e) => e.key == 'rasi').passed, isFalse);
    });

    test('should localize porutham names and details in Tamil', () {
      L10n.set('ta');
      const girl = MatchPerson(name: 'G', ms: 0, moonSign: 1, nakshatra: 3, place: '', lat: 0, lon: 0);
      const boy = MatchPerson(name: 'B', ms: 0, moonSign: 4, nakshatra: 12, place: '', lat: 0, lon: 0);
      final r = computePorutham(girl, boy, fallbackLat: 10.36, fallbackLon: 77.96);
      expect(r.items.first.name, 'தினப் பொருத்தம்');
      expect(r.verdict, isNot(contains('match')));
      expect(r.items[1].detail, contains('தேவ கணம்'));
    });
  });

  group('Muhurta finder', () {
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      await Tithi.instance.load();
    });

    test('should find matching wedding days obeying the rules', () {
      final p = muhurtaPurpose('wedding');
      final days = findMuhurtaDays(
        fromMs: DateTime.utc(2026, 12, 27, 6).millisecondsSinceEpoch,
        days: 90,
        purpose: p,
        lat: 10.3624,
        lon: 77.9695,
      );
      expect(days, isNotEmpty);
      for (final d in days) {
        expect(p.rule.weekdays.contains(d.weekday), isTrue);
        expect(p.rule.nakshatras.contains(d.nakshatra), isTrue);
        expect(d.tithi == 8 || d.tithi == 23 || d.tithi == 30, isFalse);
        expect(const {4, 9, 14, 19, 24, 29}.contains(d.tithi), isFalse);
        expect(d.goodEnd, greaterThan(d.goodStart));
        expect(d.goodMinutes, greaterThanOrEqualTo(24));
        expect(d.score, inInclusiveRange(1, 5));
      }
      expect(days.map((d) => d.ms).toSet().length, days.length);
    });

    test('should localize purpose names', () {
      L10n.set('ta');
      expect(muhurtaPurposeName(muhurtaPurpose('wedding')), 'திருமணம்');
      expect(muhurtaPurposeName(muhurtaPurpose('travel')), 'பயணம்');
    });
  });

  group('Alert plan, name letters and festivals', () {
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      await Tithi.instance.load();
    });

    test('should build morning, personal and widget plans for 45 days', () {
      final prefs = fullPrefs()
        ..morningAlert = true
        ..personalAlerts = true;
      final now = fixedNow().millisecondsSinceEpoch;
      final plan = buildAlertPlan(prefs: prefs, nowMs: now, lat: 10.3624, lon: 77.9695);
      expect(plan.widget.length, 45);
      expect(plan.morning.length, 45);
      final today = plan.morning.keys.first;
      expect(today, '2026-12-27');
      expect(plan.morning[today]!.title, contains('Morning panchangam'));
      expect(plan.morning[today]!.body, contains('Tithi:'));
      expect(plan.morning[today]!.body, contains('Tara bala'));
      final w = plan.widget[today]!;
      expect(w.tithi, contains('Chaturthi'));
      expect(w.kalam, contains('Rahu kalam'));
      expect(w.good, contains('Good time'));
      expect(plan.personal, isNotEmpty);
      expect(plan.personal.values.any((e) => e.body.contains('Janma nakshatra day')), isTrue);
    });

    test('should build localized Tamil plans', () {
      L10n.set('ta');
      final prefs = fullPrefs(lang: 'ta')
        ..morningAlert = true
        ..personalAlerts = true;
      final plan = buildAlertPlan(
        prefs: prefs,
        nowMs: fixedNow().millisecondsSinceEpoch,
        lat: 10.3624,
        lon: 77.9695,
      );
      final first = plan.morning.values.first;
      expect(first.title, contains('காலை பஞ்சாங்கம்'));
      expect(first.body, contains('திதி:'));
      expect(plan.widget.values.first.kalam, contains('ராகு காலம்'));
      expect(plan.personal.values.any((e) => e.body.contains('ஜென்ம நட்சத்திர')), isTrue);
    });

    test('should provide 108 namakaranam syllables', () {
      expect(kNameLettersEn.length, 27);
      expect(kNameLettersTa.length, 27);
      expect(kNameLettersTa.every((e) => e.length == 4), isTrue);
      expect(nameLetterFor(0, 1, tamil: true), 'சு');
      expect(nameLetterFor(0, 1, tamil: false), 'Chu');
      expect(nameLetterFor(26, 4, tamil: false), 'Chi');
    });

    test('should mark the added Tamil festivals and vrathams', () {
      final t = Tithi.instance;
      List<String> idsOn(int y, int m, int d) {
        final ms = DateTime.utc(y, m, d, 6, 30).millisecondsSinceEpoch;
        return Festivals.instance
            .forDay(ms, 10.3624, 77.9695, t.sunsetFor(ms, 10.3624, 77.9695))
            .map((e) => e.id)
            .toList();
      }

      expect(idsOn(2027, 4, 14), contains('PUTHANDU'));
      // Scan a year for Thai Poosam and Chitra Pournami to exist.
      final found = <String>{};
      for (var d = 0; d < 366; d++) {
        final ms = DateTime.utc(2027, 1, 1, 6, 30).millisecondsSinceEpoch + d * 86400000;
        found.addAll(Festivals.instance
            .forDay(ms, 10.3624, 77.9695, t.sunsetFor(ms, 10.3624, 77.9695))
            .map((e) => e.id));
      }
      expect(found, containsAll(['THAI_POOSAM', 'CHITRA_POURNAMI', 'VAIKASI_VISAKAM', 'AADI_POORAM', 'AADI_VELLI', 'PURATTASI_SATURDAY', 'KARTHIGAI_SOMAVARAM', 'THAI_AMAVASAI']));
    });
  });

  group('Controller features', () {
    test('should persist alert settings, match profiles, elder mode and backup', () async {
      final platform = FakeDinamPlatform();
      final c = await makeController(prefs: fullPrefs(), platform: platform);
      await c.load();
      await c.setMorningAlert(true);
      await c.setMorningAlertTime('06:45');
      await c.setPersonalAlerts(true);
      await c.setElderMode(true);
      final state = jsonDecode(platform.syncedStates.last) as Map<String, dynamic>;
      expect(state['dailyAlert'], isTrue);
      expect(state['dailyAlertTime'], '06:45');
      expect(state['personalAlerts'], isTrue);
      expect((state['morningAlerts'] as Map).length, 45);
      expect((state['widgetDays'] as Map).length, 45);
      expect(c.prefs.elderMode, isTrue);
      expect(platform.schedules, greaterThan(1));

      final backup = c.exportBackupJson();
      final c2 = await makeController();
      await c2.load();
      expect(c2.prefs.morningAlert, isFalse);
      expect(await c2.restoreBackupJson(backup), isTrue);
      expect(c2.prefs.morningAlert, isTrue);
      expect(c2.prefs.elderMode, isTrue);
      expect(c2.prefs.poruthamBoy?['n'], 'Karthik');
      expect(await c2.restoreBackupJson('not json'), isFalse);
    });
  });

  group('New UI', () {
    testWidgets('should show porutham, muhurta finder, filters and share sheets', (tester) async {
      final c = await makeController(prefs: fullPrefs());
      await pumpApp(tester, c);
      expectClean(tester);
      expect(find.byKey(const ValueKey('good_now_banner')), findsOneWidget);

      // More → porutham.
      await tapKey(tester, 'tab_4');
      await tapKey(tester, 'more_porutham');
      expectClean(tester);
      expect(find.text('Porutham score'), findsOneWidget);
      expect(find.text('Dina porutham'), findsOneWidget);
      expect(find.text('The ten poruthams'), findsOneWidget);
      expect(find.textContaining('/10'), findsWidgets);
      await tapKey(tester, 'overlay_back');

      // Muhurta finder.
      await tapKey(tester, 'more_muhurta_finder');
      expectClean(tester);
      expect(find.text('Muhurta finder'), findsOneWidget);
      await tapKey(tester, 'finder_range_60');
      expectClean(tester);
      expect(find.textContaining('matching days'), findsWidgets);
      await tapKey(tester, 'overlay_back');

      // Calendar filters and share sheet.
      await tapKey(tester, 'tab_1');
      await tapKey(tester, 'cal_filter_fast');
      expectClean(tester);
      await tapKey(tester, 'cal_filter_all');
      await tapKey(tester, 'cal_share');
      expectClean(tester);
      expect(find.text('Share month panchangam'), findsOneWidget);
      expect(find.byKey(const ValueKey('share_card_pdf')), findsOneWidget);
      await tapText(tester, 'Close');

      // Jathagam share + name letters.
      await tapKey(tester, 'tab_2');
      expect(find.text('Name letters'), findsOneWidget);
      await tapKey(tester, 'jathagam_share');
      expectClean(tester);
      expect(find.text('Share jathagam'), findsOneWidget);
      await tapText(tester, 'Close');
      expectClean(tester);
    });

    testWidgets('should add a festival mark to vratham from the panchangam sheet', (tester) async {
      final c = await makeController(prefs: PrefsData());
      await pumpApp(tester, c);
      await tapKey(tester, 'tab_1');
      await tapKey(tester, 'cal_day_20');
      await tapKey(tester, 'cal_open_day');
      expectClean(tester);
      expect(find.byKey(const ValueKey('add_mark_EKADASI')), findsOneWidget);
      await tapKey(tester, 'add_mark_EKADASI');
      expect(c.prefs.observances.length, 1);
      expect(c.prefs.observances.first.name, 'Ekadasi');
      expect(c.prefs.observances.first.tithis, [11, 26]);
      await tapText(tester, 'Close');
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('should toggle alerts, backup and elder mode in More', (tester) async {
      final platform = FakeDinamPlatform();
      final c = await makeController(prefs: fullPrefs(), platform: platform);
      await pumpApp(tester, c);
      await tapKey(tester, 'tab_4');
      await tapKey(tester, 'morning_alert_switch');
      expect(c.prefs.morningAlert, isTrue);
      expect(find.byKey(const ValueKey('morning_alert_time')), findsOneWidget);
      await tapKey(tester, 'personal_alert_switch');
      expect(c.prefs.personalAlerts, isTrue);
      await tapKey(tester, 'backup_export');
      expect(platform.exportedBackup, contains('"morningAlert": true'));
      platform.nextBackupImport = platform.exportedBackup;
      await tapKey(tester, 'backup_import');
      expect(find.text('Restore backup?'), findsOneWidget);
      await tapText(tester, 'Restore');
      expect(c.prefs.morningAlert, isTrue);
      await tapKey(tester, 'elder_mode_switch');
      expect(c.prefs.elderMode, isTrue);
      expectClean(tester);
      // Elder Today is the simpler layout.
      await tapKey(tester, 'tab_0');
      expectClean(tester);
      expect(find.byKey(const ValueKey('good_now_banner')), findsOneWidget);
      expect(find.byKey(const ValueKey('week_day_0')), findsNothing);
      expectClean(tester);
      for (final t in ['tab_1', 'tab_2', 'tab_3', 'tab_4']) {
        await tapKey(tester, t);
        expectClean(tester);
      }
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('should pick another date on Today and return to today', (tester) async {
      final c = await makeController(prefs: PrefsData());
      await pumpApp(tester, c);
      await tapKey(tester, 'today_pick_date');
      await tester.enterText(find.byKey(const ValueKey('calendar_typed')), '20-12-2026');
      await tapText(tester, 'Go');
      expectClean(tester);
      expect(find.textContaining('20 December 2026'), findsOneWidget);
      expect(find.byKey(const ValueKey('today_back_today')), findsOneWidget);
      await tapKey(tester, 'today_back_today');
      expect(find.textContaining('27 December 2026'), findsOneWidget);
      expectClean(tester);
    });
  });
}
