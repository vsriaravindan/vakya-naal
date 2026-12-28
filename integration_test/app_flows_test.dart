import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:vakya_naal/core/dinam_controller.dart';
import 'package:vakya_naal/core/dinam_platform.dart';
import 'package:vakya_naal/core/models.dart';
import 'package:vakya_naal/core/porutham.dart';
import 'package:vakya_naal/core/prefs_store.dart';
import 'package:vakya_naal/ui/home_shell.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

/// 72×152 test wallpaper (gold → teal gradient) used for the real
/// WallpaperManager apply/restore check.
const String kTestWallB64 =
    '/9j/4AAQSkZJRgABAQAAAAAAAAD/2wBDAAMCAgICAgMCAgIDAwMDBAYEBAQEBAgGBgUGCQgKCgkICQkKDA8MCgsOCwkJDRENDg8QEBEQCgwSExIQEw8QEBD/2wBDAQMDAwQDBAgEBAgQCwkLEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBD/wAARCACYAEgDAREAAhEBAxEB/8QAFgABAQEAAAAAAAAAAAAAAAAAAAQH/8QAGhAAAwEBAQEAAAAAAAAAAAAAAAETYVFi8P/EABcBAQEBAQAAAAAAAAAAAAAAAAAEBwj/xAAWEQEBAQAAAAAAAAAAAAAAAAAAEhP/2gAMAwEAAhEDEQA/ANzq8OWIa7RV4IKKvBBRV4IKKvBBRV4IKKvBBRV4IKKvBBSOr6Vwmsq+iCyr6ILKvogsq+iCyr6ILKvogsq+iCyr6ILR10qhLZXRBZXRBZXRBZXRBZXRBZXRBZXRBZXRBaOvorhNRX0IKK+hBRX0IKK+hBRX0IKK+hBRX0IKK+hBSOq0qhLRVaIKKrRBRVaIKKrRBRVaIKKrRBRVaIKKrRBSOr6V5prKvozLKvozLKvozLKvozLKvozLKvozLKvozLKvozLR10qhLZXRBZXRBZXRBZXRBZXRBZXRBZXRBZXRBaSr+ZXCayr+Ygsq/mILKv5iCyr+Ygsq/mILKv5iCyr+Ygsq/mILRU0qhLZTRBZTRBZTRBZTRBZTRBZTRBZTRBZTRBaSulcJrK6ILK6ILK6ILK6ILK6ILK6ILK6ILK6ILR1XSuE1lV0QWVXRBZVdEFlV0QWVXRBZVdEFlV0QWVXRBaOulUJbK6ILK6ILK6ILK6ILK6ILK6ILK6ILK6ILR1fSuE1lX0QWVfRBZV9EFlX0QWVfRBZV9EFlX0QWVfRBaOulWaWyujMsrozLK6MyyujMsrozLK6MyyujMsrozLSVfSuE1FX0QUVfRBRV9EFFX0QUVfRBRV9EFFX0QUVfRBSKq6VQlsquiCyq6ILKrogsquiCyq6ILKrogsquiCyq6ILR1wrhNZXBBZXBBZXBBZXBBZXBBZXBBZXBBZXBBaOulUJbK6ILK6ILK6ILK6ILK6ILK6ILK6ILK6ILSVK4S2VEFlRBZUQWVEFlRBZUQWVEFlRBb//Z';

/// Native platform used for the wallpaper/alarm calls, except that the
/// notification-permission prompt is answered "granted" here so the OS dialog
/// cannot cover the screen during the scripted flow.
class _E2EPlatform implements DinamPlatform {
  final NativeDinamPlatform _real = NativeDinamPlatform();

  @override
  Future<String> applyWallpaper(String path, {required bool manual}) =>
      _real.applyWallpaper(path, manual: manual);

  @override
  Future<bool> captureWallpaper() => _real.captureWallpaper();

  @override
  Future<String> restoreWallpaper(String fallbackPath) => _real.restoreWallpaper(fallbackPath);

  @override
  Future<void> scheduleJobs() => _real.scheduleJobs();

  @override
  Future<void> evaluateNow() => _real.evaluateNow();

  @override
  Future<void> checkChandraNow() => _real.checkChandraNow();

  @override
  Future<void> syncState(String stateJson) => _real.syncState(stateJson);

  @override
  Future<bool> requestNotificationPermission() async => true;

  @override
  Future<String?> pickImageFile(String filesDir) => _real.pickImageFile(filesDir);

  @override
  Future<String> shareCard(String path, {bool asPdf = false}) => _real.shareCard(path, asPdf: asPdf);

  @override
  Future<String> exportBackup(String json) => _real.exportBackup(json);

  @override
  Future<String?> importBackup() => _real.importBackup();

  @override
  Future<bool> pinWidget() => _real.pinWidget();
}

/// Fails fast with a readable message if a pump never completes (for example
/// when the app stops receiving frames).
Future<T> withTimeout<T>(Future<T> future, String what, {int seconds = 45}) async {
  var done = false;
  final completer = Completer<T>();
  final timer = Timer(Duration(seconds: seconds), () {
    if (!done) {
      done = true;
      completer.completeError(TestFailure('timed out after ${seconds}s waiting for $what'));
    }
  });
  future.then((value) {
    if (done) return;
    done = true;
    timer.cancel();
    completer.complete(value);
  }, onError: (Object e, StackTrace st) {
    if (done) return;
    done = true;
    timer.cancel();
    completer.completeError(e, st);
  });
  return completer.future;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Vakya Naal full flow on a real Android emulator', (tester) async {
    const e2e = MethodChannel('app.vakyanaal/e2e');
    final shotKey = GlobalKey();
    Future<void> shotLive(String name) async {
      // 1) Render the current widget tree to a PNG inside the app and save it
      //    to filesDir/e2e_shots/<name>.png. The host watcher pulls this file
      //    through `adb exec-out run-as` when it sees the marker below, so
      //    every checkpoint has a real rendered frame even if the emulator's
      //    own screen is covered by a system dialog.
      try {
        final boundary = shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final dpr = MediaQuery.devicePixelRatioOf(shotKey.currentContext!);
        final image = await boundary.toImage(pixelRatio: dpr);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        final dir = await getApplicationSupportDirectory();
        final f = File('${dir.path}/e2e_shots/$name.png');
        await f.parent.create(recursive: true);
        await f.writeAsBytes(data!.buffer.asUint8List(), flush: true);
      } catch (e) {
        // ignore: avoid_print
        print('VKNAAL_SHOT_CAPTURE_FAILED:$name:$e');
      }
      // 2) Log a marker for the host watcher (also takes a raw screencap as a
      //    fallback when the in-app PNG could not be pulled).
      try {
        await e2e.invokeMethod<void>('log', 'SHOT:$name');
      } catch (_) {
        // ignore: avoid_print
        print('VKNAAL_SHOT:$name');
      }
      await withTimeout(tester.pump(const Duration(milliseconds: 1700)), 'shot $name', seconds: 20);
    }

    Future<void> settle() => withTimeout(
          tester.pumpAndSettle(
            const Duration(milliseconds: 100),
            EnginePhase.sendSemanticsUpdate,
            const Duration(seconds: 60),
          ),
          'frame settle',
          seconds: 50,
        );

    Future<void> shot(String name) async {
      await settle();
      await shotLive(name);
    }

    Future<void> tapKey(String key) async {
      final f = find.byKey(ValueKey(key));
      await withTimeout(tester.ensureVisible(f), 'ensureVisible $key', seconds: 15);
      await withTimeout(tester.pump(const Duration(milliseconds: 80)), 'pump before $key', seconds: 15);
      await tester.tap(f);
      await settle();
    }

    Future<void> scrollTop() async {
      await withTimeout(tester.drag(find.byType(Scrollable).first, const Offset(0, 4000)), 'scroll top 1', seconds: 15);
      await settle();
      await withTimeout(tester.drag(find.byType(Scrollable).first, const Offset(0, 4000)), 'scroll top 2', seconds: 15);
      await settle();
    }

    Future<void> tapText(String text) async {
      final f = find.text(text);
      await withTimeout(tester.ensureVisible(f.last), 'ensureVisible $text', seconds: 15);
      await withTimeout(tester.pump(const Duration(milliseconds: 80)), 'pump before $text', seconds: 15);
      await tester.tap(f.last);
      await settle();
    }

    Future<void> waitForText(String text, {int seconds = 25}) async {
      final end = DateTime.now().add(Duration(seconds: seconds));
      while (DateTime.now().isBefore(end)) {
        await withTimeout(tester.pump(const Duration(milliseconds: 250)), 'waitForText $text', seconds: 15);
        if (find.text(text).evaluate().isNotEmpty) return;
      }
    }

    Future<void> typeInto(Finder finder, String text) async {
      // Typing goes through the simulated text-input channel while the real
      // soft keyboard is attached; a prefilled field can get a late composing
      // update from the IME, so clear first, type, and verify the field really
      // holds the text before moving on.
      final editable = find.descendant(of: finder, matching: find.byType(EditableText), matchRoot: true);
      String current() => tester.state<EditableTextState>(editable).textEditingValue.text;
      await withTimeout(tester.tap(finder), 'tap field', seconds: 15);
      await withTimeout(tester.pump(const Duration(milliseconds: 150)), 'pump field', seconds: 15);
      for (var attempt = 0; attempt < 4; attempt++) {
        await withTimeout(tester.enterText(finder, ''), 'clear field', seconds: 15);
        await withTimeout(tester.pump(const Duration(milliseconds: 200)), 'pump after clear', seconds: 15);
        await withTimeout(tester.enterText(finder, text), 'enter text', seconds: 15);
        await withTimeout(tester.pump(const Duration(milliseconds: 350)), 'pump after enter', seconds: 15);
        if (current() == text) break;
      }
      FocusManager.instance.primaryFocus?.unfocus();
      await withTimeout(tester.pump(const Duration(milliseconds: 300)), 'pump after unfocus', seconds: 15);
      expect(current(), text, reason: 'text field should hold "$text"');
    }

    // ---------------------------------------------------------------- boot
    final platform = _E2EPlatform();
    final c = DinamController(
      platform: platform,
      store: MemoryPrefsStore(),
      clock: () => DateTime.utc(2026, 12, 27, 4, 30),
    );
    await tester.pumpWidget(RepaintBoundary(key: shotKey, child: DinamApp(controller: c)));
    for (var i = 0; i < 100 && !c.loaded; i++) {
      await withTimeout(tester.pump(const Duration(milliseconds: 150)), 'boot wait', seconds: 20);
    }
    expect(c.loaded, isTrue);
    // Catch the in-app splash mid-animation for the logo checkpoint.
    await withTimeout(tester.pump(const Duration(milliseconds: 300)), 'splash mid wait', seconds: 20);
    await shotLive('00_splash');
    await withTimeout(tester.pump(const Duration(milliseconds: 1100)), 'splash wait', seconds: 20);
    await settle();
    await withTimeout(tester.pump(const Duration(milliseconds: 350)), 'reveal wait', seconds: 20);
    await settle();
    expect(find.text('Chaturthi'), findsWidgets);
    expect(find.text('At sunrise'), findsOneWidget);
    await shot('01_home_today');

    // Bottom of Today: quick tiles and privacy note.
    await withTimeout(tester.ensureVisible(find.textContaining('Offline and private')), 'ensureVisible footer', seconds: 15);
    await settle();
    await shot('02_home_bottom');
    await withTimeout(tester.ensureVisible(find.text('Vanakkam')), 'ensureVisible header', seconds: 15);
    await settle();

    // Dark theme then back to AUTO.
    await tapKey('theme_toggle');
    await tapKey('theme_toggle');
    expect(find.text('DARK'), findsOneWidget);
    await shot('03_home_dark');
    await tapKey('theme_toggle');
    expect(find.text('AUTO'), findsOneWidget);

    // Full panchangam sheet.
    await tapKey('panchangam_seal');
    expect(find.text('Gowri panchangam'), findsOneWidget);
    expect(find.text('Good windows'), findsOneWidget);
    await shot('04_panchangam_sheet');
    await tapKey('panchanga_sunrise');
    expect(find.text('Reading at sunrise'), findsOneWidget);
    await tapKey('panchanga_sunset');
    await tapText('Close');

    // Sunset basis (default is Vakya sunrise).
    await tapKey('basis_toggle');
    expect(find.text('Chaturthi'), findsWidgets);
    expect(find.text('At sunset'), findsOneWidget);
    await shot('05_home_sunset_basis');
    await tapKey('basis_toggle');
    expect(find.text('At sunrise'), findsOneWidget);

    // Location: search Chennai, save, then put Dindigul back.
    await tapKey('change_location');
    expect(find.text('Location'), findsOneWidget);
    await typeInto(find.byType(TextField).first, 'Chen');
    await settle();
    expect(find.text('Chennai'), findsWidgets);
    await tapText('Chennai');
    await shot('06_location_dialog');
    await tapText('Save');
    expect(c.prefs.locName, 'Chennai');
    expect(find.text('Chennai'), findsOneWidget);
    await tapKey('change_location');
    await typeInto(find.byType(TextField).first, 'Dindigul');
    await settle();
    await withTimeout(tester.tap(find.text('Dindigul').last), 'tap Dindigul', seconds: 15);
    await settle();
    await tapText('Save');
    expect(c.prefs.locName, 'Dindigul');

    // ------------------------------------------------------------ calendar
    await tapKey('tab_1');
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Sunday, 27 December'), findsOneWidget);
    await shot('07_calendar');
    await tapKey('cal_next');
    expect(find.text('January 2027'), findsOneWidget);
    expect(find.text('Pongal'), findsWidgets);
    await shot('08_calendar_january');
    await tapKey('cal_prev');
    expect(find.text('December 2026'), findsOneWidget);
    await tapKey('cal_day_27');
    expect(find.text('Sunday, 27 December'), findsOneWidget);
    await shot('09_calendar_day');
    await tapKey('cal_open_day');
    expect(find.text('Gowri panchangam'), findsOneWidget);
    await shot('10_day_panchangam');
    await tapText('Close');

    // ------------------------------------------------------------ jathagam
    await tapKey('tab_2');
    expect(find.text('Your jathagam, read from the sky at birth'), findsOneWidget);
    await shot('11_jathagam_empty');
    await tapKey('set_birth_details');
    expect(find.text('Birth details'), findsOneWidget);
    await typeInto(find.byKey(const ValueKey('field_birth_name')), 'Meera');
    await withTimeout(tester.tap(find.byKey(const ValueKey('field_birth_date'))), 'tap birth date', seconds: 15);
    await settle();
    await typeInto(find.byKey(const ValueKey('calendar_typed')), '15-08-1990');
    await tapText('Go');
    expect(find.text('Birth details'), findsOneWidget);
    await typeInto(find.byType(TextField).at(3), 'Madu');
    await settle();
    expect(find.text('Madurai'), findsOneWidget);
    await withTimeout(tester.tap(find.text('Madurai')), 'tap Madurai', seconds: 15);
    await settle();
    await shot('12_birth_dialog');
    await tapText('Save');
    expect(c.prefs.birthName, 'Meera');
    expect(c.prefs.birthPlace, 'Madurai');
    expect(find.text('Rasi · D1'), findsOneWidget);
    expect(find.textContaining('Meera · 15-08-1990'), findsOneWidget);
    await scrollTop();
    await shot('13_jathagam_chart');
    await withTimeout(tester.ensureVisible(find.text('Grahas')), 'ensureVisible Grahas', seconds: 15);
    await settle();
    await shot('14_jathagam_grahas');

    // Navamsa.
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('chart_navamsa'))), 'ensureVisible navamsa', seconds: 15);
    await settle();
    await tapKey('chart_navamsa');
    expect(find.text('Navamsa · D9'), findsOneWidget);
    await shot('15_jathagam_navamsa');
    await tapKey('chart_rasi');

    // Dasha.
    await scrollTop();
    await tapKey('jtab_1');
    expect(find.text('Running now'), findsOneWidget);
    expect(find.text('Vimshottari dasha'), findsOneWidget);
    await shot('16_jathagam_dasha');
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('dasha_maha_2'))), 'ensureVisible maha 2', seconds: 15);
    await settle();
    await tapKey('dasha_maha_2');
    await shot('17_jathagam_dasha_expanded');

    // Transits.
    await scrollTop();
    await tapKey('jtab_2');
    expect(find.text('Gochara for Rishabam'), findsOneWidget);
    expect(find.text('Sade Sati'), findsOneWidget);
    await shot('18_jathagam_transits');

    // Gochara screen for all rasis, one day forward.
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('open_full_gochara'))), 'ensureVisible gochara button', seconds: 15);
    await settle();
    await tapKey('open_full_gochara');
    expect(find.text('All twelve rasis'), findsOneWidget);
    expect(find.text('Your rasi · Chandra in'), findsOneWidget);
    await shot('19_gochara');
    await tapKey('gochara_next');
    expect(find.textContaining('Tomorrow'), findsOneWidget);
    await shot('20_gochara_tomorrow');
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('rasi_card_3'))), 'ensureVisible rasi card', seconds: 15);
    await settle();
    await tapKey('rasi_card_3');
    await shot('21_gochara_rasi_detail');
    await tapKey('overlay_back');
    expect(find.text('Jathagam'), findsWidgets);

    // Ashtakavarga.
    await scrollTop();
    await tapKey('jtab_3');
    expect(find.text('Sarvashtakavarga'), findsOneWidget);
    await shot('22_jathagam_ashtakavarga');
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('bav_chip_6'))), 'ensureVisible bav chip', seconds: 15);
    await settle();
    await tapKey('bav_chip_6');
    expect(find.text('Sani in the twelve rasis'), findsOneWidget);
    await shot('23_jathagam_bav_sani');

    // ----------------------------------------------------------------- more
    await tapKey('tab_4');
    expect(find.text('Tools'), findsOneWidget);
    await shot('24_more');

    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('more_muhurta'))), 'ensureVisible muhurta', seconds: 15);
    await settle();
    await tapKey('more_muhurta');
    expect(find.text('Auspicious windows'), findsOneWidget);
    expect(find.text('Gowri panchangam'), findsOneWidget);
    await shot('25_muhurta');
    await tapKey('muhurta_next');
    expect(find.textContaining('Tomorrow'), findsOneWidget);
    await tapKey('overlay_back');
    expect(find.text('Tools'), findsOneWidget);

    // Shraddham overlay.
    await tapKey('more_shraddham');
    expect(find.textContaining('Add the date of passing'), findsOneWidget);
    await shot('26_shraddham_empty');
    await tapKey('add_record');
    await typeInto(find.byKey(const ValueKey('field_record_name')), 'Thattha');
    await shot('27_add_record');
    await tapText('Save');
    expect(c.prefs.records.length, 1);
    expect(find.text('Thattha'), findsOneWidget);
    await shot('28_shraddham_record');
    await tapKey('record_head_0');
    await tapText('Shraddha date');
    expect(find.text('Shraddha year'), findsOneWidget);
    await shot('29_shraddha_year');
    await tapText('Show');
    expect(find.textContaining('Shraddha: '), findsWidgets);
    await shot('30_shraddha_result');
    await tapText('Close');
    await tapText('Edit');
    await typeInto(find.byKey(const ValueKey('field_record_name')), 'Paatti');
    await tapText('Save');
    expect(c.prefs.records.first.name, 'Paatti');
    if (find.text('Remove').evaluate().isEmpty) await tapKey('record_head_0');
    await tapText('Remove');
    expect(find.text('Remove record?'), findsOneWidget);
    await tapText('Remove');
    expect(c.prefs.records, isEmpty);
    await tapKey('overlay_back');
    expect(find.text('Tools'), findsOneWidget);

    // About + wipe.
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('more_about'))), 'ensureVisible about', seconds: 15);
    await settle();
    await tapKey('more_about');
    expect(find.textContaining('INDEPENDENT BUILD'), findsOneWidget);
    await shot('31_about');
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('about_clear'))), 'ensureVisible clear', seconds: 15);
    await settle();
    await tapKey('about_clear');
    expect(find.text('Clear all my data?'), findsOneWidget);
    await shot('32_clear_confirm');
    await tapText('Clear');
    await settle();
    expect(c.prefs.birthMs, 0);
    expect(c.prefs.locName, 'Dindigul');
    expect(find.text('Vanakkam'), findsOneWidget);
    expect(find.text('Chaturthi'), findsWidgets);
    await shot('33_home_after_wipe');

    // ------------------------------------------------------------- vratham
    await tapKey('tab_3');
    expect(find.textContaining('No observances yet.'), findsOneWidget);
    await shot('34_vratham_empty');
    await tapKey('add_observance');
    expect(find.text('New observance'), findsOneWidget);
    await typeInto(find.byKey(const ValueKey('obs_name')), 'Pradosham');
    await tapText('Choose tithis');
    await shot('35_tithi_picker');
    await tapText('Done');
    await shot('36_add_observance');
    await tapText('Save');
    expect(c.prefs.observances.length, 1);
    expect(find.text('Pradosham'), findsOneWidget);
    await shot('37_vratham_item');

    // Real wallpaper apply + restore through WallpaperManager.
    final dir = await getApplicationSupportDirectory();
    final wallPath = '${dir.path}/wall_test.jpg';
    await File(wallPath).writeAsBytes(base64Decode(kTestWallB64), flush: true);
    await c.replaceObservance(c.prefs.observances.first.copyWith(
      wallpaperUri: wallPath,
      restoreUri: wallPath,
    ));
    await settle();
    await tapText('Apply now');
    await waitForText('WALLPAPER APPLIED');
    expect(find.text('WALLPAPER APPLIED'), findsOneWidget);
    await shot('38_wallpaper_applied');
    await withTimeout(tester.pump(const Duration(milliseconds: 2200)), 'flash hide', seconds: 20);
    await settle();
    await tapText('Restore');
    await waitForText('WALLPAPER RESTORED');
    expect(find.text('WALLPAPER RESTORED'), findsOneWidget);
    await shot('39_wallpaper_restored');
    await withTimeout(tester.pump(const Duration(milliseconds: 2200)), 'flash hide', seconds: 20);
    await settle();

    await withTimeout(tester.tap(find.byType(Switch)), 'tap switch', seconds: 15);
    await settle();
    expect(c.prefs.observances.first.enabled, isFalse);
    await withTimeout(tester.tap(find.byType(Switch)), 'tap switch', seconds: 15);
    await settle();
    expect(c.prefs.observances.first.enabled, isTrue);

    await tapText('Rename');
    expect(find.text('Rename observance'), findsOneWidget);
    await typeInto(find.byType(TextField).last, 'Pradosham v2');
    await shot('40_rename_dialog');
    await tapText('Save');
    expect(find.text('Pradosham v2'), findsOneWidget);
    await tapText('Remove');
    expect(c.prefs.observances, isEmpty);
    expect(find.textContaining('No observances yet.'), findsOneWidget);


    // ------------------------------------------------------------ Tamil UI
    await tapKey('tab_4');
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('lang_ta'))), 'ensureVisible lang_ta', seconds: 15);
    await settle();
    await tapKey('lang_ta');
    expect(c.prefs.lang, 'ta');
    expect(find.text('மேலும்'), findsWidgets);
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('lang_ta'))), 'ensureVisible lang_ta shot', seconds: 15);
    await settle();
    await shot('41_more_tamil');

    // Seed a birth chart, an observance and a shraddha record for the Tamil screens.
    await c.saveBirth(
      birthMs: DateTime.utc(1990, 8, 15, 5, 0).millisecondsSinceEpoch,
      natalMoon: 4,
      natalNak: 11,
      name: 'Meera',
      isoDate: '1990-08-15',
      hhmm: '10:30',
      place: 'Madurai',
      birthLat: 9.9252,
      birthLon: 78.1198,
    );
    await c.addObservance(const Observance(
      id: 'e2e_ta',
      name: 'Pradosham',
      tithis: [13, 28],
      wallpaperUri: '',
      restoreUri: '',
      enabled: true,
    ));
    await c.saveRecord(-1, const ShraddhaRecord(
      name: 'Thattha',
      ms: 650679000000,
      date: '1990-08-15',
      time: '10:30',
      place: 'Madurai',
    ));
    await settle();

    await tapKey('tab_0');
    await scrollTop();
    expect(find.textContaining('வணக்கம்'), findsOneWidget);
    await shot('42_today_tamil');

    await tapKey('panchangam_seal');
    expect(find.text('கௌரி பஞ்சாங்கம்'), findsOneWidget);
    await shot('43_panchangam_tamil');
    await tapText('மூடு');

    await tapKey('tab_1');
    expect(find.text('இந்த மாதம்'), findsOneWidget);
    await shot('44_calendar_tamil');

    await tapKey('tab_2');
    expect(find.text('ராசி · D1'), findsOneWidget);
    await shot('45_jathagam_tamil');
    await tapKey('jtab_1');
    expect(find.text('இப்போது நடப்பது'), findsOneWidget);
    await shot('46_dasha_tamil');
    await tapKey('jtab_2');
    expect(find.text('சாடே சாதி'), findsOneWidget);
    await shot('47_transits_tamil');
    await tapKey('jtab_3');
    expect(find.text('சர்வாஷ்டகவர்க்கம்'), findsOneWidget);
    await shot('48_ashtakavarga_tamil');

    await tapKey('tab_4');
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('more_muhurta'))), 'ensureVisible muhurta ta', seconds: 15);
    await settle();
    await tapKey('more_muhurta');
    expect(find.text('சுப நேரங்கள்'), findsOneWidget);
    await shot('49_muhurta_tamil');
    await tapKey('overlay_back');

    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('more_gochara'))), 'ensureVisible gochara ta', seconds: 15);
    await settle();
    await tapKey('more_gochara');
    expect(find.text('கோச்சாரம்'), findsOneWidget);
    await shot('50_gochara_tamil');
    await tapKey('overlay_back');

    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('more_about'))), 'ensureVisible about ta', seconds: 15);
    await settle();
    await tapKey('more_about');
    expect(find.text('வாக்கிய நாள் பற்றி'), findsOneWidget);
    await shot('51_about_tamil');
    await tapKey('overlay_back');

    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('more_shraddham'))), 'ensureVisible shraddham ta', seconds: 15);
    await settle();
    await tapKey('more_shraddham');
    expect(find.text('சிரார்த்த தேதிகள்'), findsOneWidget);
    await shot('52_shraddham_tamil');
    await tapKey('overlay_back');

    await tapKey('tab_3');
    expect(find.text('விரதம் சேர்'), findsOneWidget);
    await shot('53_vratham_tamil');
    await tapKey('add_observance');
    expect(find.text('புதிய விரதம்'), findsOneWidget);
    await shot('54_add_observance_tamil');
    await tapText('ரத்து');


    // ------------------------------------------------------ new features 2.3
    await tapKey('tab_4');
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('lang_en'))), 'ensureVisible lang_en', seconds: 15);
    await settle();
    await tapKey('lang_en');
    expect(c.prefs.lang, 'en');
    await c.setMatchPerson(
      boy: true,
      person: const MatchPerson(name: 'Karthik', ms: 0, moonSign: 4, nakshatra: 12, place: 'Madurai', lat: 0, lon: 0),
    );
    await c.setMatchPerson(
      boy: false,
      person: const MatchPerson(name: 'Anitha', ms: 0, moonSign: 1, nakshatra: 3, place: 'Madurai', lat: 0, lon: 0),
    );
    await settle();

    // Porutham (marriage matching).
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('more_porutham'))), 'ensureVisible porutham', seconds: 15);
    await settle();
    await tapKey('more_porutham');
    expect(find.text('Porutham score'), findsOneWidget);
    await shot('55_porutham');
    await tapKey('overlay_back');

    // Muhurta finder.
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('more_muhurta_finder'))), 'ensureVisible muhurta finder', seconds: 15);
    await settle();
    await tapKey('more_muhurta_finder');
    expect(find.text('Muhurta finder'), findsOneWidget);
    await shot('56_muhurta_finder');
    await tapKey('finder_range_60');
    await settle();
    expect(find.textContaining('matching days'), findsWidgets);
    await tapKey('overlay_back');

    // Calendar filters and month share card.
    await tapKey('tab_1');
    await tapKey('cal_filter_fast');
    await settle();
    await shot('57_calendar_filter');
    await tapKey('cal_filter_all');
    await tapKey('cal_share');
    expect(find.text('Share month panchangam'), findsOneWidget);
    await shot('58_share_month_card');
    await tapText('Close');

    // Jathagam share card + Namakaranam letters.
    await tapKey('tab_2');
    expect(find.text('Name letters'), findsOneWidget);
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('jathagam_share'))), 'ensureVisible jathagam share', seconds: 15);
    await settle();
    await tapKey('jathagam_share');
    expect(find.text('Share jathagam'), findsOneWidget);
    await shot('59_share_jathagam_card');
    await tapText('Close');

    // Add a festival mark to Vratham from the day panchangam.
    await tapKey('tab_1');
    await tapKey('cal_day_20');
    await tapKey('cal_open_day');
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('add_mark_EKADASI'))), 'ensureVisible add mark', seconds: 15);
    await settle();
    await shot('60_day_marks_vratham');
    await tapKey('add_mark_EKADASI');
    await withTimeout(tester.pump(const Duration(milliseconds: 400)), 'pump add vratham', seconds: 15);
    expect(c.prefs.observances.length, 2);
    await tapText('Close');

    // Alerts, backup restore and elder mode.
    await tapKey('tab_4');
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('morning_alert_switch'))), 'ensureVisible morning alert', seconds: 15);
    await settle();
    await tapKey('morning_alert_switch');
    await withTimeout(tester.pump(const Duration(milliseconds: 500)), 'pump morning alert', seconds: 15);
    expect(c.prefs.morningAlert, isTrue);
    expect(find.byKey(const ValueKey('morning_alert_time')), findsOneWidget);
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('personal_alert_switch'))), 'ensureVisible personal alert', seconds: 15);
    await settle();
    await tapKey('personal_alert_switch');
    await withTimeout(tester.pump(const Duration(milliseconds: 500)), 'pump personal alert', seconds: 15);
    expect(c.prefs.personalAlerts, isTrue);
    await shot('61_more_alerts');
    final backupJson = c.exportBackupJson();
    expect(await c.restoreBackupJson(backupJson), isTrue);
    await withTimeout(tester.ensureVisible(find.byKey(const ValueKey('elder_mode_switch'))), 'ensureVisible elder', seconds: 15);
    await settle();
    await tapKey('elder_mode_switch');
    await withTimeout(tester.pump(const Duration(milliseconds: 400)), 'pump elder mode', seconds: 15);
    expect(c.prefs.elderMode, isTrue);
    await settle();
    await tapKey('tab_0');
    await scrollTop();
    await settle();
    expect(find.byKey(const ValueKey('week_day_0')), findsNothing);
    await shot('62_elder_today');

    // Today date picker for another day.
    await tapKey('today_pick_date');
    await settle();
    await typeInto(find.byKey(const ValueKey('calendar_typed')), '20-12-2026');
    await tapText('Go');
    await settle();
    expect(find.textContaining('20 December 2026'), findsOneWidget);
    await shot('63_today_other_date');
    await tapKey('today_back_today');
    await settle();

    // Done marker for the host watcher.
    try {
      await e2e.invokeMethod<void>('log', 'DONE');
    } catch (_) {}
  }, timeout: const Timeout(Duration(minutes: 24)));
}
