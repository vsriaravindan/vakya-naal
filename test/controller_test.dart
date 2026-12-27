import 'dart:convert';

import 'package:vakya_naal/core/dinam_controller.dart';
import 'package:vakya_naal/core/dinam_platform.dart';
import 'package:vakya_naal/core/models.dart';
import 'package:vakya_naal/core/prefs_store.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

DateTime fixedNow() => DateTime.utc(2026, 12, 27, 4, 30);

const kObs = Observance(
  id: 'o1',
  name: 'Pradosham',
  tithis: [13, 28],
  wallpaperUri: '/files/wall.jpg',
  restoreUri: '/files/restore.jpg',
  enabled: true,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('fresh load uses Dindigul, sunset basis and starts background work', () async {
    final platform = FakeDinamPlatform();
    final store = MemoryPrefsStore();
    final c = DinamController(platform: platform, store: store, clock: fixedNow, bundle: rootBundle);
    await c.load();
    await Future<void>.delayed(Duration.zero);
    expect(c.loaded, isTrue);
    expect(c.prefs.locName, 'Dindigul');
    expect(c.prefs.lat, 10.3624);
    expect(c.prefs.tithiBasis, 'sunrise');
    expect(c.prefs.themeMode, 'system');
    expect(c.prefs.observances, isEmpty);
    expect(platform.schedules, 1);
    expect(platform.evaluates, 1);
    expect(platform.chandraChecks, 1);
    expect(platform.syncedStates, isNotEmpty);
    final state = jsonDecode(platform.syncedStates.last) as Map<String, dynamic>;
    expect(state['lat'], 10.3624);
    expect(state['tithiBasis'], 'sunrise');
    expect(state['natalMoon'], -1);
    // The prefs file was written too.
    expect(jsonDecode(store.data!)['locName'], 'Dindigul');
    // 6,500+ Indian places loaded from the shipped GeoNames-based list.
    expect(c.places.length, greaterThan(6000));
    expect(c.placeStates.length, c.places.length);
    expect(c.placeStates.any((s) => s == 'Tamil Nadu'), isTrue);
    expect(c.places.any((p) => p.$1 == 'Dindigul'), isTrue);
  });

  test('stored preferences are restored on the next launch', () async {
    final prefs = PrefsData(
      themeMode: 'dark',
      tithiBasis: 'sunrise',
      locName: 'Chennai',
      lat: 13.0878,
      lon: 80.2785,
      natalMoon: 4,
      natalNak: 11,
      birthMs: 651234000000,
      birthName: 'Meera',
      birthDate: '1990-08-15',
      birthTime: '08:30',
      birthPlace: 'Madurai',
      observances: const [kObs],
      records: const [
        ShraddhaRecord(name: 'Thattha', ms: 1580000000000, date: '2020-01-26', time: '14:20', place: 'Madurai'),
      ],
      notifAsked: true,
    );
    final store = MemoryPrefsStore(jsonEncode(prefs.toJson()));
    final platform = FakeDinamPlatform();
    final c = DinamController(platform: platform, store: store, clock: fixedNow, bundle: rootBundle);
    await c.load();
    expect(c.prefs.themeMode, 'dark');
    expect(c.prefs.tithiBasis, 'sunrise');
    expect(c.prefs.locName, 'Chennai');
    expect(c.prefs.birthName, 'Meera');
    expect(c.prefs.natalMoon, 4);
    expect(c.prefs.natalNak, 11);
    expect(c.prefs.birthMs, 651234000000);
    expect(c.prefs.observances.single.name, 'Pradosham');
    expect(c.prefs.observances.single.tithis, [13, 28]);
    expect(c.prefs.observances.single.wallpaperUri, '/files/wall.jpg');
    expect(c.prefs.records.single.name, 'Thattha');
    expect(c.prefs.records.single.place, 'Madurai');
    expect(c.prefs.notifAsked, isTrue);
    expect(c.hasBirth, isTrue);
    // Native snapshot includes the observance for background receivers.
    final state = jsonDecode(platform.syncedStates.last) as Map<String, dynamic>;
    expect(state['natalMoon'], 4);
    expect(state['tithiBasis'], 'sunrise');
    expect((state['observances'] as List).single['n'], 'Pradosham');
    expect((state['observances'] as List).single['t'], [13, 28]);
  });

  test('theme, basis and location changes persist and sync', () async {
    final platform = FakeDinamPlatform();
    final store = MemoryPrefsStore();
    final c = DinamController(platform: platform, store: store, clock: fixedNow, bundle: rootBundle);
    await c.load();

    await c.cycleTheme();
    expect(c.prefs.themeMode, 'light');
    await c.cycleTheme();
    expect(c.prefs.themeMode, 'dark');
    await c.cycleTheme();
    expect(c.prefs.themeMode, 'system');
    expect(jsonDecode(store.data!)['themeMode'], 'system');

    await c.toggleBasis();
    expect(c.prefs.tithiBasis, 'sunset');
    await c.toggleBasis();
    expect(c.prefs.tithiBasis, 'sunrise');

    await c.setLocation('Madurai', 9.9197, 78.1194);
    expect(c.prefs.locName, 'Madurai');
    expect(c.prefs.lat, 9.9197);
    final saved = jsonDecode(store.data!) as Map<String, dynamic>;
    expect(saved['locName'], 'Madurai');
    expect(saved['lat'], 9.9197);
    final state = jsonDecode(platform.syncedStates.last) as Map<String, dynamic>;
    expect(state['lat'], 9.9197);
    expect(state['lon'], 78.1194);
  });

  test('birth details save, defaults and notification permission', () async {
    final platform = FakeDinamPlatform();
    final store = MemoryPrefsStore();
    final c = DinamController(platform: platform, store: store, clock: fixedNow, bundle: rootBundle);
    await c.load();
    await c.saveBirth(
      birthMs: 651234000000,
      natalMoon: 4,
      natalNak: 11,
      name: '   ',
      isoDate: '1990-08-15',
      hhmm: '08:30',
      place: '',
    );
    expect(c.prefs.birthName, 'Me');
    expect(c.prefs.birthPlace, 'Custom');
    expect(c.prefs.birthDate, '1990-08-15');
    expect(c.prefs.birthTime, '08:30');
    expect(c.hasBirth, isTrue);
    expect(jsonDecode(store.data!)['natalMoon'], 4);

    expect(await c.askNotifications(force: false), isTrue);
    expect(c.prefs.notifAsked, isTrue);
    // Already asked once: a non-forced ask does nothing new.
    platform.permissionGranted = false;
    expect(await c.askNotifications(force: false), isFalse);
    expect(await c.askNotifications(force: true), isFalse);
  });

  test('observance operations and wallpaper calls', () async {
    final platform = FakeDinamPlatform();
    final store = MemoryPrefsStore();
    final c = DinamController(platform: platform, store: store, clock: fixedNow, bundle: rootBundle);
    await c.load();

    await c.addObservance(kObs);
    expect(c.prefs.observances.length, 1);
    expect(c.prefs.observances.single.wallpaperUri, '/files/wall.jpg');

    await c.setObservanceEnabled('o1', false);
    expect(c.prefs.observances.single.enabled, isFalse);
    await c.replaceObservance(c.prefs.observances.single.copyWith(name: 'Renamed'));
    expect(c.prefs.observances.single.name, 'Renamed');
    expect(c.prefs.observances.single.wallpaperUri, '/files/wall.jpg');

    final applied = await c.applyObservanceWallpaper(c.prefs.observances.single);
    expect(applied, 'Wallpaper applied');
    expect(platform.applied.last, 'manual:/files/wall.jpg');

    platform.restoreResult = 'No saved wallpaper to restore';
    final restored = await c.restoreObservanceWallpaper(c.prefs.observances.single);
    expect(restored, 'No saved wallpaper to restore');
    expect(platform.restored.last, '/files/restore.jpg');

    platform.nextPickedImage = '/files/picked.jpg';
    expect(await c.pickImage(), '/files/picked.jpg');

    await c.removeObservance('o1');
    expect(c.prefs.observances, isEmpty);
    expect(jsonDecode(store.data!)['observances'], isEmpty);
  });

  test('shraddha records add, edit, remove', () async {
    final store = MemoryPrefsStore();
    final c = DinamController(platform: FakeDinamPlatform(), store: store, clock: fixedNow, bundle: rootBundle);
    await c.load();
    const rec = ShraddhaRecord(name: 'A', ms: 1000, date: '2020-01-01', time: '12:00', place: 'X');
    await c.saveRecord(-1, rec);
    expect(c.prefs.records.length, 1);
    await c.saveRecord(0, rec.copyWithName('B'));
    expect(c.prefs.records.single.name, 'B');
    await c.saveRecord(99, rec); // out-of-range edit appends, like the original
    expect(c.prefs.records.length, 2);
    await c.removeRecordAt(0);
    expect(c.prefs.records.length, 1);
    await c.removeRecordAt(-1); // ignored
    await c.removeRecordAt(99); // ignored
    expect(c.prefs.records.length, 1);
    expect((jsonDecode(store.data!)['records'] as List).length, 1);
  });

  test('wipe clears preferences, files and navigation', () async {
    final store = MemoryPrefsStore(
      jsonEncode(PrefsData(
        locName: 'Chennai',
        lat: 13.0878,
        lon: 80.2785,
        observances: const [kObs],
        themeMode: 'dark',
      ).toJson()),
    );
    final c = DinamController(platform: FakeDinamPlatform(), store: store, clock: fixedNow, bundle: rootBundle);
    await c.load();
    c.setTab(3);
    c.openAbout();
    await c.wipeAll();
    expect(c.prefs.locName, 'Dindigul');
    expect(c.prefs.observances, isEmpty);
    expect(c.prefs.themeMode, 'system');
    expect(c.tab, 0);
    expect(c.aboutOpen, isFalse);
    expect(jsonDecode(store.data!)['locName'], 'Dindigul');
  });

  test('navigation, overlay and calendar month helpers', () async {
    final c = DinamController(platform: FakeDinamPlatform(), store: MemoryPrefsStore(), clock: fixedNow, bundle: rootBundle);
    await c.load();
    c.setTab(2);
    expect(c.tab, 2);
    expect(c.tabDirection, 1);
    c.setTab(1);
    expect(c.tabDirection, -1);
    c.openAbout();
    expect(c.aboutOpen, isTrue);
    c.openRasi();
    expect(c.rasiOpen, isTrue);
    expect(c.aboutOpen, isFalse);
    c.setTab(3);
    expect(c.rasiOpen, isFalse);
    expect(c.aboutOpen, isFalse);

    c.calYear = 2026;
    c.calMonth = 11;
    c.shiftCalendarMonth(1);
    expect((c.calYear, c.calMonth), (2027, 0));
    c.shiftCalendarMonth(-1);
    expect((c.calYear, c.calMonth), (2026, 11));
    c.shiftCalendarMonth(-1);
    expect((c.calYear, c.calMonth), (2026, 10));
  });

  test('moon phase runs 0..1 and is dark at amavasya, bright at purnima', () async {
    final c = DinamController(platform: FakeDinamPlatform(), store: MemoryPrefsStore(), clock: fixedNow, bundle: rootBundle);
    await c.load();
    // 8 Dec 2026 is Amavasya (tithi 30) → nearly new moon.
    final newMoon = c.moonPhaseAt(DateTime.utc(2026, 12, 8, 3, 0).millisecondsSinceEpoch);
    expect(newMoon.$1, lessThan(0.15));
    expect(newMoon.$2, isTrue);
    // 24 Dec 2026 is Purnima (tithi 15) → nearly full moon, waxing.
    final fullMoon = c.moonPhaseAt(DateTime.utc(2026, 12, 24, 0, 0).millisecondsSinceEpoch);
    expect(fullMoon.$1, greaterThan(0.85));
    expect(fullMoon.$2, isFalse);
    final phase = c.moonPhaseAt(c.nowMs);
    expect(phase.$1, inInclusiveRange(0.0, 1.0));
  });
}

extension on ShraddhaRecord {
  ShraddhaRecord copyWithName(String name) =>
      ShraddhaRecord(name: name, ms: ms, date: date, time: time, place: place);
}
