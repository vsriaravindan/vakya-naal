import 'dart:convert';

import 'package:vakya_naal/core/astro.dart';
import 'package:vakya_naal/core/chandra_alerts.dart';
import 'package:vakya_naal/core/dinam_controller.dart';
import 'package:vakya_naal/core/dinam_platform.dart';
import 'package:vakya_naal/core/formats.dart';
import 'package:vakya_naal/core/jyotisha.dart';
import 'package:vakya_naal/core/l10n.dart';
import 'package:vakya_naal/core/models.dart';
import 'package:vakya_naal/core/porutham.dart';
import 'package:vakya_naal/core/prefs_store.dart';
import 'package:vakya_naal/core/tithi.dart';
import 'package:vakya_naal/ui/home_shell.dart';
import 'package:vakya_naal/ui/widgets.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

DateTime fixedNow() => DateTime.utc(2026, 12, 27, 4, 30);

PrefsData taPrefs({bool birth = true}) => PrefsData(
      lang: 'ta',
      birthMs: DateTime.utc(1990, 8, 15, 5, 0).millisecondsSinceEpoch,
      natalMoon: 4,
      natalNak: 11,
      birthName: 'Meera',
      birthDate: '1990-08-15',
      birthTime: '10:30',
      birthPlace: 'Madurai',
      birthLat: 9.9252,
      birthLon: 78.1198,
      observances: const [
        Observance(
          id: 'o1',
          name: 'Pradosham',
          tithis: [13, 28],
          wallpaperUri: '',
          restoreUri: '',
          enabled: true,
        ),
      ],
      records: const [
        ShraddhaRecord(name: 'Thattha', ms: 651234000000, date: '1990-08-15', time: '10:30', place: 'Madurai'),
      ],
    );

Future<DinamController> makeTa({PrefsData? prefs}) async {
  L10n.set('en');
  final store = MemoryPrefsStore(jsonEncode((prefs ?? taPrefs()).toJson()));
  return DinamController(
    platform: FakeDinamPlatform(),
    store: store,
    clock: fixedNow,
    bundle: rootBundle,
  );
}

Future<void> pumpTa(WidgetTester tester, DinamController c) async {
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


Future<void> withVisible(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await tester.ensureVisible(f.first);
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> scrollToBottom(WidgetTester tester) async {
  final scrollable = find.byType(Scrollable).first;
  await tester.drag(scrollable, const Offset(0, -4000));
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

Future<void> scrollToTop(WidgetTester tester) async {
  final scrollable = find.byType(Scrollable).first;
  await tester.drag(scrollable, const Offset(0, 4000));
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

Future<void> goBack(WidgetTester tester) async {
  await scrollToTop(tester);
  await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

void main() {
  tearDown(() => L10n.set('en'));

  group('Tamil localization core', () {
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      await Tithi.instance.load();
    });
    test('turns names, dates and panchangam terms into Tamil', () {
      L10n.set('ta');
      expect(L10n.isTa, isTrue);
      expect(lRasi(0), 'மேஷம்');
      expect(lNak(4), 'மிருகசீரிஷம்');
      expect(lTamilMonth(8), 'மார்கழி');
      expect(lGregMonth(11), 'டிசம்பர்');
      expect(lWeekdayLongSun(0), 'ஞாயிற்றுக்கிழமை');
      expect(lWeekdayShort(4), 'வியா');
      expect(lOrdinal(3), '3-வது');
      expect(lTithiLabel(20), 'கிருஷ்ண பட்சம் (தேய்பிறை) பஞ்சமி');
      expect(lYoga(0), 'விஷ்கம்பம்');
      final t = Tithi.instance;
      expect(t.bareName(20), 'பஞ்சமி');
      expect(t.label(20), 'கிருஷ்ண பட்சம் (தேய்பிறை) பஞ்சமி');
      expect(karanaNameOf(6), isNot('Kaulava'));
      expect(dashaGloss('Sani'), contains('பொறுமை'));
      expect(tr('Tithi'), 'திதி');
      expect(tr('Nakshatra'), 'நட்சத்திரம்');
      expect(tr('Sunrise'), 'சூரிய உதயம்');
      expect(tr('Sunset'), 'சூரிய அஸ்தமனம்');
      expect(tr('Panchangam'), 'பஞ்சாங்கம்');
      expect(tr('Muhurta'), 'முகூர்த்தம்');
      expect(tr('Shraddham'), 'சிரார்த்தம்');
      expect(tr('Vratham'), 'விரதம்');
      expect(tr('Save'), 'சேமி');
      expect(trArgs('{n} observances and festivals', {'n': '3'}), '3 விரதங்களும் பண்டிகைகளும்');
      // Unknown strings fall back to English, never crash.
      expect(tr('No such key'), 'No such key');
      expect(dateDMonY(DateTime.utc(2026, 12, 27, 4, 30).millisecondsSinceEpoch), '27 டிச 2026');
      expect(dateEeeeDMMMMY(DateTime.utc(2026, 12, 27, 4, 30).millisecondsSinceEpoch), 'ஞாயிற்றுக்கிழமை, 27 டிசம்பர் 2026');
    });

    test('localizes gochara, Sade Sati, shraddha and alert sentences', () {
      L10n.set('ta');
      final now = DateTime.utc(2026, 12, 27, 4, 30).millisecondsSinceEpoch;
      final reading = GocharaReading.forRasi(0, now);
      expect(reading.headline, isNot(matches(RegExp('[A-Za-z]{4}'))));
      expect(reading.factors.first.phrase, contains('வீட்டில்'));
      final ss = sadeSatiAt(now, 0);
      expect(ss.label, anyOf(contains('சாடே'), contains('சனி')));
      final d = shraddhaDate(651234000000, 2026, 10.3624, 77.9695)!;
      expect(d.$2, isNot(matches(RegExp('[A-Za-z]{4}'))));
      final text = shraddhaText(651234000000, 2026, 10.3624, 77.9695);
      expect(text, contains('சிரார்த்தம்:'));
      final guide = guidanceNarrative(
        natal: 0,
        natalNak: 0,
        birthMs: 651234000000,
        nowMs: now,
        lat: 10.3624,
        lon: 77.9695,
        basisMomentMs: now,
      );
      for (final line in [...guide.today, ...guide.period, ...guide.transits]) {
        expect(line, isNot(matches(RegExp('[A-Za-z]{5,}'))), reason: line);
      }
      final msg = ChandraAlerts.instance.message(natalMoon: 0, nowMs: now);
      if (msg != null) {
        expect(msg.$1, contains('சந்திர'));
        expect(msg.$2, contains('சந்திரன்'));
      }
    });

    test('language setting persists and resets cleanly on wipe', () async {
      final c = await makeTa();
      await c.load();
      expect(c.prefs.lang, 'ta');
      expect(L10n.isTa, isTrue);
      await c.setLang('en');
      expect(c.prefs.lang, 'en');
      expect(L10n.isTa, isFalse);
      await c.setLang('ta');
      expect(c.prefs.lang, 'ta');
      await c.wipeAll();
      expect(c.prefs.lang, 'ta');
      expect(L10n.isTa, isTrue);
    });
  });

  group('Tamil UI', () {
    testWidgets('every main tab and sub-tab renders in Tamil without overflow', (tester) async {
      final c = await makeTa();
      await pumpTa(tester, c);
      expectClean(tester);

      expect(find.text('வணக்கம், Meera'), findsOneWidget);
      expect(find.text('சதுர்த்தி'), findsOneWidget);
      expect(find.text('உதயத்தில்'), findsOneWidget);
      expect(find.text('இன்று'), findsWidgets);
      expect(find.text('நாட்காட்டி'), findsOneWidget);
      expect(find.text('ஜாதகம்'), findsWidgets);
      expect(find.text('விரதம்'), findsOneWidget);
      expect(find.text('மேலும்'), findsOneWidget);
      expect(find.text('பஞ்சாங்கம்'), findsOneWidget);
      expect(find.textContaining('சந்திரன்'), findsWidgets);

      // Panchangam sheet.
      await tapKey(tester, 'panchangam_seal');
      expectClean(tester);
      expect(find.text('பஞ்சாங்கம்'), findsWidgets);
      expect(find.text('கௌரி பஞ்சாங்கம்'), findsOneWidget);
      expect(find.text('நல்ல நேரங்கள்'), findsOneWidget);
      expect(find.text('ராகு காலம்'), findsWidgets);
      await tapKey(tester, 'panchanga_sunrise');
      expect(find.text('உதய நேர வாசிப்பு'), findsOneWidget);
      expectClean(tester);
      await tapKey(tester, 'panchanga_sunset');
      await tapText(tester, 'மூடு');
      expectClean(tester);

      // Calendar.
      await tapKey(tester, 'tab_1');
      expectClean(tester);
      expect(find.text('டிசம்பர் 2026'), findsOneWidget);
      expect(find.text('இந்த மாதம்'), findsOneWidget);
      expect(find.text('முழு பஞ்சாங்கம்'), findsOneWidget);
      await scrollToBottom(tester);
      expectClean(tester);

      // Jathagam: chart, dasha, transits, ashtakavarga.
      await tapKey(tester, 'tab_2');
      expectClean(tester);
      expect(find.text('ஒரு பார்வையில்'), findsOneWidget);
      expect(find.text('ராசி · D1'), findsOneWidget);
      expectClean(tester);
      await tapKey(tester, 'jtab_1');
      expectClean(tester);
      expect(find.text('இப்போது நடப்பது'), findsOneWidget);
      expect(find.text('விம்சோத்தரி தசை'), findsOneWidget);
      await tapKey(tester, 'jtab_2');
      expectClean(tester);
      expect(find.text('சாடே சாதி'), findsOneWidget);
      expect(find.textContaining('சனி'), findsWidgets);
      await tapKey(tester, 'jtab_3');
      expectClean(tester);
      expect(find.text('சர்வாஷ்டகவர்க்கம்'), findsOneWidget);
      expect(find.text('பின்னாஷ்டகவர்க்கம்'), findsOneWidget);
      await scrollToBottom(tester);
      expectClean(tester);

      // Vratham.
      await tapKey(tester, 'tab_3');
      expectClean(tester);
      expect(find.text('விரதம்'), findsWidgets);
      expect(find.text('விரதம் சேர்'), findsOneWidget);
      await tapKey(tester, 'add_observance');
      expectClean(tester);
      expect(find.text('புதிய விரதம்'), findsOneWidget);
      expectClean(tester);
      await tapText(tester, 'ரத்து');
      await scrollToBottom(tester);

      // More: all preferences, switch language back to English and to Tamil.
      await tapKey(tester, 'tab_4');
      expectClean(tester);
      expect(find.text('கருவிகள்'), findsOneWidget);
      expect(find.text('செயலி மொழி'), findsOneWidget);
      expect(find.text('வாக்கிய நாள் 1.2.0 · ஆஃப்லைன் வாக்கிய பஞ்சாங்கம் · INTERNET அனுமதி இல்லை'), findsOneWidget);
      await scrollToBottom(tester);
      expectClean(tester);

      // Gochara overlay from More.
      await tapKey(tester, 'more_gochara');
      expectClean(tester);
      expect(find.text('கோச்சாரம்'), findsOneWidget);
      expect(find.text('பன்னிரு ராசிகளும்'), findsOneWidget);
      await scrollToBottom(tester);
      expectClean(tester);
      await goBack(tester);
      expectClean(tester);

      // Muhurta overlay.
      await tapKey(tester, 'more_muhurta');
      expectClean(tester);
      expect(find.text('சுப நேரங்கள்'), findsOneWidget);
      await scrollToBottom(tester);
      expectClean(tester);
      await goBack(tester);

      // Shraddham overlay with a record and the year dialog.
      await tapKey(tester, 'more_shraddham');
      expectClean(tester);
      expect(find.text('சிரார்த்த தேதிகள்'), findsOneWidget);
      expect(find.text('Thattha'), findsOneWidget);
      await tapKey(tester, 'record_head_0');
      expectClean(tester);
      await tester.tap(find.text('சிரார்த்த தேதி').last);
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      expect(find.text('எந்த ஆண்டு?'), findsOneWidget);
      await tapText(tester, 'காட்டு');
      expectClean(tester);
      expect(find.text('சிரார்த்த தேதி'), findsWidgets);
      await tapText(tester, 'மூடு');
      await goBack(tester);

      // About overlay.
      await tapKey(tester, 'more_about');
      expectClean(tester);
      expect(find.text('வாக்கிய நாள் பற்றி'), findsOneWidget);
      expect(find.text('உங்கள் தரவு இங்கேயே இருக்கும்'), findsOneWidget);
      await scrollToBottom(tester);
      expectClean(tester);
      await goBack(tester);
      expectClean(tester);
    });


    testWidgets('Tamil pickers and dialogs render cleanly', (tester) async {
      final c = await makeTa(prefs: PrefsData(lang: 'ta'));
      await pumpTa(tester, c);
      expectClean(tester);

      // Birth details dialog with calendar, clock and dropdown pickers.
      await tapKey(tester, 'today_add_birth');
      expectClean(tester);
      expect(find.text('பிறப்பு விவரங்கள்'), findsOneWidget);
      await tester.tap(find.byKey(fieldKey('birth_date')));
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      expectClean(tester);
      expect(find.text('டிசம்பர்  2026'), findsOneWidget);
      await tapText(tester, 'மூடு');
      await tester.tap(find.byKey(fieldKey('birth_time')));
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      expectClean(tester);
      expect(find.text('மணி'), findsOneWidget);
      expect(find.text('நிமிடம்'), findsOneWidget);
      await tapText(tester, 'ரத்து');
      // Rasi dropdown opens in Tamil.
      await tester.tap(find.text('பிறப்பு விவரங்களிலிருந்து').first);
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      expectClean(tester);
      expect(find.text('மேஷம்'), findsWidgets);
      await tester.tap(find.text('ரிஷபம்').last);
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      expectClean(tester);
      await tapText(tester, 'ரத்து');

      // Vratham add form, preset dropdown and tithi picker.
      await tapKey(tester, 'tab_3');
      await tapKey(tester, 'add_observance');
      expectClean(tester);
      expect(find.text('புதிய விரதம்'), findsOneWidget);
      await tester.tap(find.text('திதிகளைத் தேர்ந்தெடு'));
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      expectClean(tester);
      await tester.tap(find.text('முடிந்தது'));
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      expectClean(tester);
      await tapText(tester, 'ரத்து');

      // Shraddham add record form.
      await tapKey(tester, 'tab_4');
      await tapKey(tester, 'more_shraddham');
      await tapKey(tester, 'add_record');
      expectClean(tester);
      expect(find.text('பதிவு சேர்'), findsWidgets);
      expect(find.text('இறந்த தேதி'), findsOneWidget);
      await tapText(tester, 'ரத்து');
      expectClean(tester);
    });

    testWidgets('switch English/Tamil from More and settings survive', (tester) async {
      final c = await makeTa(prefs: PrefsData());
      await pumpTa(tester, c);
      expect(find.text('Vanakkam'), findsOneWidget);

      await tapKey(tester, 'tab_4');
      await scrollToBottom(tester);
      await tapKey(tester, 'lang_ta');
      expectClean(tester);
      expect(c.prefs.lang, 'ta');
      expect(L10n.isTa, isTrue);
      // Bottom nav labels are now Tamil.
      expect(find.text('இன்று'), findsOneWidget);
      await tapKey(tester, 'tab_0');
      expectClean(tester);
      expect(find.text('வணக்கம்'), findsOneWidget);

      // English dialogs open cleanly in Tamil: birth form.
      await scrollToBottom(tester);
      await visibilityOfBirthForm(tester, c);
      await tapKey(tester, 'tab_4');
      await scrollToBottom(tester);
      await tapKey(tester, 'lang_en');
      expect(c.prefs.lang, 'en');
      expect(L10n.isTa, isFalse);
      expect(find.text('More'), findsWidgets);
      expectClean(tester);
    });

    testWidgets('Tamil new features render cleanly', (tester) async {
      final c = await makeTa(prefs: taPrefs());
      await pumpTa(tester, c);
      expectClean(tester);
      await c.setMatchPerson(
        boy: true,
        person: const MatchPerson(name: 'Karthik', ms: 0, moonSign: 4, nakshatra: 12, place: 'Madurai', lat: 0, lon: 0),
      );
      await c.setMatchPerson(
        boy: false,
        person: const MatchPerson(name: 'Anitha', ms: 0, moonSign: 1, nakshatra: 3, place: 'Madurai', lat: 0, lon: 0),
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      await tapKey(tester, 'tab_4');
      await withVisible(tester, 'more_porutham');
      await tapKey(tester, 'more_porutham');
      expectClean(tester);
      expect(find.text('பொருத்த மதிப்பெண்'), findsOneWidget);
      expect(find.text('தினப் பொருத்தம்'), findsOneWidget);
      await tapKey(tester, 'overlay_back');
      await withVisible(tester, 'more_muhurta_finder');
      await tapKey(tester, 'more_muhurta_finder');
      expectClean(tester);
      expect(find.text('முகூர்த்தம் தேடல்'), findsOneWidget);
      await tapKey(tester, 'overlay_back');
      await tapKey(tester, 'tab_1');
      await tapKey(tester, 'cal_share');
      expectClean(tester);
      expect(find.text('மாத பஞ்சாங்கத்தைப் பகிர்'), findsOneWidget);
      await tapText(tester, 'மூடு');
      await tapKey(tester, 'tab_2');
      await withVisible(tester, 'jathagam_share');
      await tapKey(tester, 'jathagam_share');
      expectClean(tester);
      expect(find.text('ஜாதகத்தைப் பகிர்'), findsOneWidget);
      await tapText(tester, 'மூடு');
      await tapKey(tester, 'tab_4');
      await withVisible(tester, 'elder_mode_switch');
      await tapKey(tester, 'elder_mode_switch');
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      expectClean(tester);
      await tapKey(tester, 'tab_0');
      expectClean(tester);
      await tester.pump(const Duration(seconds: 2));
    });
  });
}

Future<void> visibilityOfBirthForm(WidgetTester tester, DinamController c) async {
  await tester.drag(find.byType(Scrollable).first, const Offset(0, 4000));
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
  final f = find.byKey(const ValueKey('today_add_birth'));
  if (f.evaluate().isEmpty) return;
  await tester.ensureVisible(f);
  await tester.tap(f, warnIfMissed: false);
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
  expect(find.text('பிறப்பு விவரங்கள்'), findsOneWidget);
  expectClean(tester);
  // Close dialog via cancel.
  final cancel = find.text('ரத்து').last;
  await tester.ensureVisible(cancel);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tap(cancel, warnIfMissed: false);
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}
