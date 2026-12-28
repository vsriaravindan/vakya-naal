import 'dart:convert';

import 'package:vakya_naal/core/dinam_controller.dart';
import 'package:vakya_naal/core/dinam_platform.dart';
import 'package:vakya_naal/core/models.dart';
import 'package:vakya_naal/core/prefs_store.dart';
import 'package:vakya_naal/ui/home_shell.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Fixed "today": 27 Dec 2026, 10:00 IST (04:30 UTC).
DateTime fixedNow() => DateTime.utc(2026, 12, 27, 4, 30);

Future<DinamController> makeController({PrefsData? prefs, FakeDinamPlatform? platform}) async {
  final store = MemoryPrefsStore(prefs == null ? null : jsonEncode(prefs.toJson()));
  return DinamController(
    platform: platform ?? FakeDinamPlatform(),
    store: store,
    clock: fixedNow,
    bundle: rootBundle,
  );
}

Future<void> pumpDinam(WidgetTester tester, DinamController c) async {
  tester.view.physicalSize = const Size(720, 1520);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
  // Asset reads are real I/O; let them finish before pumping the UI.
  await tester.runAsync(() => c.load());
  await tester.pumpWidget(DinamApp(controller: c));
  await tester.pump();
  // Splash timeline: 1140 ms + reveal.
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
  // Let the reveal fade finish.
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

Future<void> tapText(WidgetTester tester, String text) async {
  final f = find.text(text);
  await tester.ensureVisible(f.last);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tap(f.last, warnIfMissed: false);
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await tester.ensureVisible(f);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tap(f, warnIfMissed: false);
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

void expectClean(WidgetTester tester) {
  final e = tester.takeException();
  expect(e, isNull, reason: 'unexpected exception: $e');
}

/// Scrolls the main page to the very bottom (for footer checks).
Future<void> scrollToBottom(WidgetTester tester) async {
  final scrollable = find.byType(Scrollable).first;
  await tester.drag(scrollable, const Offset(0, -3000));
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

/// Drives the birth dialog for Meera, 15-08-1990, Madurai.
Future<void> fillBirthDialog(WidgetTester tester) async {
  expect(find.text('Birth details'), findsOneWidget);
  await tester.enterText(find.byKey(const ValueKey('field_birth_name')), 'Meera');
  await tester.tap(find.byKey(const ValueKey('field_birth_date')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const ValueKey('calendar_typed')), '15-08-1990');
  await tester.tap(find.text('Go'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField).at(3), 'Madu');
  await tester.pumpAndSettle();
  expect(find.text('Madurai'), findsOneWidget);
  await tester.tap(find.text('Madurai'));
  await tester.pumpAndSettle();
  await tapText(tester, 'Save');
}

void main() {
  testWidgets('today: panchangam hero, basis, theme, sheet, location', (tester) async {
    final c = await makeController();
    await pumpDinam(tester, c);
    expectClean(tester);

    expect(find.text('Vanakkam'), findsOneWidget);
    expect(find.text('Chaturthi'), findsOneWidget);
    expect(find.text('சதுர்த்தி'), findsOneWidget);
    expect(find.text('At sunrise'), findsOneWidget);
    expect(find.text('Krsna (theipirai) Chaturthi'), findsOneWidget);
    expect(find.text('6:35 AM'), findsOneWidget);
    expect(find.text('5:58 PM'), findsOneWidget);
    expect(find.text('Vishkambha'), findsOneWidget);
    expect(find.text('Bava'), findsOneWidget);
    expect(find.text('Panchangam'), findsOneWidget);
    expect(find.text('Dindigul'), findsOneWidget);

    // Basis toggle → sunset reading: same tithi (Chaturthi) but the sunset karana (Balava) and label.
    await tapKey(tester, 'basis_toggle');
    expectClean(tester);
    expect(find.text('At sunset'), findsOneWidget);
    expect(find.text('Chaturthi'), findsOneWidget);
    expect(find.text('Balava'), findsOneWidget);
    await tapKey(tester, 'basis_toggle');
    expect(find.text('At sunrise'), findsOneWidget);
    expect(find.text('Bava'), findsOneWidget);

    // Theme cycles AUTO → LIGHT → DARK → AUTO.
    await tapKey(tester, 'theme_toggle');
    expect(find.text('LIGHT'), findsOneWidget);
    await tapKey(tester, 'theme_toggle');
    expect(find.text('DARK'), findsOneWidget);
    expect(c.prefs.themeMode, 'dark');
    expectClean(tester);
    await tapKey(tester, 'theme_toggle');
    expect(find.text('AUTO'), findsOneWidget);
    expect(c.prefs.themeMode, 'system');

    // Panchangam sheet.
    await tapKey(tester, 'panchangam_seal');
    expect(find.text('Gowri panchangam'), findsOneWidget);
    expect(find.text('Good windows'), findsOneWidget);
    expect(find.text('Rahu kalam'), findsWidgets);
    expect(find.text('Brahma muhurta'), findsWidgets);
    expect(find.text('Sunrise'), findsWidgets);
    await tapKey(tester, 'panchanga_sunrise');
    expect(find.text('Reading at sunrise'), findsOneWidget);
    expect(find.text('Bava'), findsWidgets);
    await tapKey(tester, 'panchanga_sunset');
    expect(find.text('Reading at sunset'), findsOneWidget);
    await tapText(tester, 'Close');
    expectClean(tester);

    // Week strip opens the sheet for another day.
    await tapKey(tester, 'week_day_1');
    await tapText(tester, 'Close');

    // Location: search Chennai, save, then put Dindigul back.
    await tapKey(tester, 'change_location');
    await tester.enterText(find.byType(TextField).first, 'Chen');
    await tester.pumpAndSettle();
    expect(find.text('Chennai'), findsWidgets);
    await tapText(tester, 'Chennai');
    await tapText(tester, 'Save');
    expect(c.prefs.locName, 'Chennai');
    expect(find.text('Chennai'), findsOneWidget);
    await tapKey(tester, 'change_location');
    await tester.enterText(find.byType(TextField).first, 'Dindigul');
    await tester.pumpAndSettle();
    await tapText(tester, 'Dindigul');
    await tapText(tester, 'Save');
    expect(c.prefs.locName, 'Dindigul');
    expectClean(tester);

    // Quick link to muhurta and back.
    await tapKey(tester, 'quick_muhurta');
    expect(find.text('Auspicious windows'), findsOneWidget);
    await tapKey(tester, 'overlay_back');
    expect(find.text('Vanakkam'), findsOneWidget);
    expectClean(tester);
  });

  testWidgets('today after birth details: For You card with gochara and dasha', (tester) async {
    final c = await makeController();
    await pumpDinam(tester, c);
    await tapKey(tester, 'today_add_birth');
    await fillBirthDialog(tester);
    expectClean(tester);
    expect(c.prefs.birthName, 'Meera');
    expect(c.prefs.birthPlace, 'Madurai');
    expect(c.prefs.birthLat, closeTo(9.9252, 0.05));
    expect(find.text('For you today'), findsOneWidget);
    expect(find.text('Chandra in Rishabam'), findsOneWidget);
    expect(find.text('Tara bala'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('open_gochara')));
    await tapKey(tester, 'open_gochara');
    expect(find.text('Gochara'), findsOneWidget);
    expect(find.text('Your rasi · Chandra in'), findsOneWidget);
    expect(find.text('All twelve rasis'), findsOneWidget);
    await tapKey(tester, 'overlay_back');
    await tapKey(tester, 'open_jathagam');
    expect(find.text('Jathagam'), findsWidgets);
    expectClean(tester);
  });

  testWidgets('calendar: month grid, highlights, day detail, month shift', (tester) async {
    final c = await makeController();
    await pumpDinam(tester, c);
    await tapKey(tester, 'tab_1');
    expectClean(tester);

    expect(find.text('December 2026'), findsOneWidget);
    expect(find.textContaining('Karthigai – Margazhi'), findsOneWidget);
    expect(find.byKey(const ValueKey('cal_day_27')), findsOneWidget);
    expect(find.text('This month'), findsOneWidget);
    expect(find.text('Pradosham'), findsWidgets);
    expect(find.text('Purnima'), findsWidgets);

    // Selected day card starts on today.
    expect(find.text('Sunday, 27 December'), findsOneWidget);
    await tapKey(tester, 'cal_day_25');
    expect(find.text('Friday, 25 December'), findsOneWidget);
    await tapKey(tester, 'cal_day_27');
    expect(find.text('Sunday, 27 December'), findsOneWidget);
    await tapKey(tester, 'cal_open_day');
    expect(find.text('Panchangam'), findsOneWidget);
    await tapText(tester, 'Close');

    // Next month: January 2027 shows Pongal.
    await tapKey(tester, 'cal_next');
    expectClean(tester);
    expect(find.text('January 2027'), findsOneWidget);
    expect(find.text('Pongal'), findsWidgets);
    expect(find.text('Maatu Pongal'), findsWidgets);
    expect(find.byKey(const ValueKey('cal_today')), findsOneWidget);
    await tapKey(tester, 'cal_prev');
    expect(find.text('December 2026'), findsOneWidget);
    expectClean(tester);
  });

  testWidgets('jathagam: birth flow, charts, dasha, transits, ashtakavarga', (tester) async {
    final platform = FakeDinamPlatform();
    final c = await makeController(platform: platform);
    await pumpDinam(tester, c);
    await tapKey(tester, 'tab_2');
    expectClean(tester);
    expect(find.text('Jathagam'), findsWidgets);
    expect(find.text('Your jathagam, read from the sky at birth'), findsOneWidget);

    await tapKey(tester, 'set_birth_details');
    await fillBirthDialog(tester);
    expectClean(tester);
    expect(c.prefs.birthName, 'Meera');
    expect(c.prefs.birthPlace, 'Madurai');
    expect(c.prefs.birthMs, greaterThan(0));
    expect(platform.chandraChecks, greaterThan(0));
    expect(find.textContaining('Meera · 15-08-1990'), findsOneWidget);
    expect(find.text('Rasi · D1'), findsOneWidget);
    expect(find.text('At a glance'), findsOneWidget);
    expect(find.byKey(const ValueKey('planet_sun')), findsOneWidget);
    expect(find.text('Grahas'), findsOneWidget);

    // Navamsa toggle.
    await tapKey(tester, 'chart_navamsa');
    expect(find.text('Navamsa · D9'), findsOneWidget);
    await tapKey(tester, 'chart_rasi');
    expect(find.text('Rasi · D1'), findsOneWidget);

    // Dasha.
    await tapKey(tester, 'jtab_1');
    expect(find.text('Running now'), findsOneWidget);
    expect(find.textContaining('dasha'), findsWidgets);
    expect(find.text('Vimshottari dasha'), findsOneWidget);
    expect(find.byKey(const ValueKey('dasha_maha_0')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('dasha_maha_2')));
    await tapKey(tester, 'dasha_maha_2');
    expectClean(tester);

    // Transits.
    await tester.ensureVisible(find.byKey(const ValueKey('jtab_2')));
    await tapKey(tester, 'jtab_2');
    expect(find.text('Sade Sati'), findsOneWidget);
    expect(find.text('Gochara for Rishabam'), findsOneWidget);
    expect(find.text('Peyarchi'), findsOneWidget);
    await tapKey(tester, 'open_full_gochara');
    expect(find.text('All twelve rasis'), findsOneWidget);
    await tapKey(tester, 'overlay_back');
    expect(find.text('Jathagam'), findsWidgets);

    // Ashtakavarga.
    await tapKey(tester, 'jtab_3');
    expect(find.text('Sarvashtakavarga'), findsOneWidget);
    expect(find.text('Bhinnashtakavarga'), findsOneWidget);
    expect(find.text('Suryan in the twelve rasis'), findsOneWidget);
    await tapKey(tester, 'bav_chip_6');
    expect(find.text('Sani in the twelve rasis'), findsOneWidget);
    expectClean(tester);

    // A full scroll through Chart keeps rendering cleanly.
    await tapKey(tester, 'jtab_0');
    await scrollToBottom(tester);
    expectClean(tester);
  });

  testWidgets('gochara screen: natal card, day arrows, all rasis expand', (tester) async {
    final c = await makeController(
      prefs: PrefsData(
        birthMs: DateTime.utc(1990, 8, 15, 5, 0).millisecondsSinceEpoch,
        natalMoon: 1,
        natalNak: 3,
        birthName: 'Meera',
        birthDate: '1990-08-15',
        birthTime: '10:30',
        birthPlace: 'Madurai',
        birthLat: 9.9252,
        birthLon: 78.1198,
      ),
    );
    await pumpDinam(tester, c);
    await tapKey(tester, 'tab_4');
    await tapKey(tester, 'more_gochara');
    expectClean(tester);
    expect(find.text('Gochara'), findsOneWidget);
    expect(find.text('Your rasi · Chandra in'), findsOneWidget);
    expect(find.text('Rishabam'), findsWidgets);
    expect(find.text('All twelve rasis'), findsOneWidget);
    await tapKey(tester, 'gochara_next');
    expect(find.textContaining('Tomorrow'), findsOneWidget);
    await tapKey(tester, 'gochara_prev');
    await tapKey(tester, 'gochara_prev');
    expect(find.textContaining('Yesterday'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('rasi_card_3')));
    await tapKey(tester, 'rasi_card_3');
    expect(find.textContaining('Kadagam'), findsWidgets);
    await scrollToBottom(tester);
    expect(find.text('How this reading is built'), findsOneWidget);
    expectClean(tester);
  });

  testWidgets('more: muhurta, shraddham add/year/edit/remove, about and wipe', (tester) async {
    final c = await makeController(prefs: PrefsData(locName: 'Chennai', lat: 13.0827, lon: 80.2707));
    await pumpDinam(tester, c);

    await tapKey(tester, 'tab_4');
    expectClean(tester);
    expect(find.text('More'), findsWidgets);
    expect(find.textContaining('Chennai'), findsOneWidget);

    // Muhurta.
    await tapKey(tester, 'more_muhurta');
    expect(find.text('Auspicious windows'), findsOneWidget);
    expect(find.text('Avoid for beginnings'), findsOneWidget);
    expect(find.text('Gowri panchangam'), findsOneWidget);
    await tapKey(tester, 'muhurta_next');
    expect(find.textContaining('Tomorrow'), findsOneWidget);
    await tapKey(tester, 'overlay_back');
    expectClean(tester);

    // Shraddham.
    await tapKey(tester, 'more_shraddham');
    expect(find.text('Shraddham'), findsOneWidget);
    expect(find.textContaining('Add the date of passing'), findsOneWidget);
    await tapKey(tester, 'add_record');
    expect(find.text('Add record'), findsWidgets);
    await tester.enterText(find.byKey(const ValueKey('field_record_name')), 'Thattha');
    await tapText(tester, 'Save');
    expectClean(tester);
    expect(c.prefs.records.length, 1);
    expect(find.text('Thattha'), findsOneWidget);
    await tapKey(tester, 'record_head_0');
    await tapText(tester, 'Shraddha date');
    expect(find.text('Shraddha year'), findsOneWidget);
    await tapText(tester, 'Show');
    expect(find.textContaining('Shraddha: '), findsWidgets);
    await tapText(tester, 'Close');
    await tapText(tester, 'Edit');
    expect(find.text('Edit record'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('field_record_name')), 'Paatti');
    await tapText(tester, 'Save');
    expect(c.prefs.records.first.name, 'Paatti');
    if (find.text('Remove').evaluate().isEmpty) await tapKey(tester, 'record_head_0');
    await tapText(tester, 'Remove');
    expect(find.text('Remove record?'), findsOneWidget);
    await tapText(tester, 'Remove');
    expect(c.prefs.records, isEmpty);
    await tapKey(tester, 'overlay_back');
    expectClean(tester);

    // About + wipe.
    await tapKey(tester, 'more_about');
    expect(find.text('About Vakya Naal'), findsOneWidget);
    expect(find.textContaining('INDEPENDENT BUILD'), findsOneWidget);
    await scrollToBottom(tester);
    await tapKey(tester, 'about_clear');
    expect(find.text('Clear all my data?'), findsOneWidget);
    await tapText(tester, 'Clear');
    await tester.pumpAndSettle();
    expect(c.prefs.birthMs, 0);
    expect(c.prefs.locName, 'Dindigul');
    expect(find.text('Vanakkam'), findsOneWidget);
    expect(find.text('Chaturthi'), findsOneWidget);
    expectClean(tester);
  });

  testWidgets('vratham: add, wallpaper apply/restore, toggle, rename, remove', (tester) async {
    final platform = FakeDinamPlatform();
    final c = await makeController(platform: platform);
    await pumpDinam(tester, c);
    await tapKey(tester, 'tab_3');
    expectClean(tester);
    expect(find.textContaining('No observances yet.'), findsOneWidget);

    await tapKey(tester, 'add_observance');
    expect(find.text('New observance'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('obs_name')), 'My Pradosham');
    await tester.tap(find.text('Choose tithis'));
    await tester.pumpAndSettle();
    expect(find.byType(Checkbox), findsWidgets);
    await tapText(tester, 'Done');
    await tapText(tester, 'Save');
    expectClean(tester);
    expect(c.prefs.observances.length, 1);
    expect(c.prefs.observances.first.name, 'My Pradosham');
    expect(c.prefs.observances.first.tithis, [13, 28]);
    expect(find.text('My Pradosham'), findsOneWidget);

    // Apply with no wallpaper: flash hint (not a crash).
    await tapText(tester, 'Apply now');
    await tester.pump(const Duration(milliseconds: 2500));

    // Give it a wallpaper, apply, restore.
    final o = c.prefs.observances.first.copyWith(wallpaperUri: '/tmp/wall.jpg', restoreUri: '/tmp/restore.jpg');
    await c.replaceObservance(o);
    await tester.pumpAndSettle();
    await tapText(tester, 'Apply now');
    expect(find.text('WALLPAPER APPLIED'), findsOneWidget);
    expect(platform.applied.last, 'manual:/tmp/wall.jpg');
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();
    await tapText(tester, 'Restore');
    expect(find.text('WALLPAPER RESTORED'), findsOneWidget);
    expect(platform.restored.last, '/tmp/restore.jpg');
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(c.prefs.observances.first.enabled, isFalse);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(c.prefs.observances.first.enabled, isTrue);

    await tapText(tester, 'Rename');
    expect(find.text('Rename observance'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Pradosham v2');
    await tapText(tester, 'Save');
    expect(c.prefs.observances.first.name, 'Pradosham v2');
    expect(find.text('Pradosham v2'), findsOneWidget);

    await tapText(tester, 'Remove');
    expectClean(tester);
    expect(c.prefs.observances, isEmpty);
    expect(find.textContaining('No observances yet.'), findsOneWidget);
  });

  testWidgets('home widget button requests pin and reports the result', (tester) async {
    final platform = FakeDinamPlatform();
    final c = await makeController(platform: platform);
    await pumpDinam(tester, c);
    await tapKey(tester, 'tab_4');
    expectClean(tester);
    await tapKey(tester, 'pin_widget');
    await tester.pump(const Duration(milliseconds: 200));
    expect(platform.widgetPins, 1);
    expect(find.textContaining('confirm on your home screen'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));

    platform.pinWidgetResult = false;
    await tapKey(tester, 'pin_widget');
    await tester.pump(const Duration(milliseconds: 200));
    expect(platform.widgetPins, 2);
    expect(find.textContaining('does not support widget pinning'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    expectClean(tester);
  });

  testWidgets('dark mode keeps every main tab clean', (tester) async {
    final c = await makeController(prefs: PrefsData(themeMode: 'dark'));
    await pumpDinam(tester, c);
    expect(find.text('DARK'), findsOneWidget);
    expectClean(tester);
    for (final tab in const [1, 2, 3, 4]) {
      await tapKey(tester, 'tab_$tab');
      await tester.pump(const Duration(milliseconds: 120));
      await scrollToBottom(tester);
      expectClean(tester);
    }
  });
}
