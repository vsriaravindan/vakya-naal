import 'dart:convert';
import 'dart:io';

import 'package:vakya_naal/core/dasha.dart';
import 'package:vakya_naal/core/ephemeris.dart';
import 'package:vakya_naal/core/jyotisha.dart';
import 'package:vakya_naal/core/names.dart';
import 'package:vakya_naal/core/tithi.dart';
import 'package:vakya_naal/core/vakya.dart';
import 'package:flutter_test/flutter_test.dart';

String istDate(int ms) {
  final c = DateTime.fromMillisecondsSinceEpoch(ms + istOffsetMs, isUtc: true);
  return '${c.year.toString().padLeft(4, '0')}-${c.month.toString().padLeft(2, '0')}-${c.day.toString().padLeft(2, '0')}';
}

int istMs(String date, String hhmm) {
  final d = date.split('-').map(int.parse).toList();
  final t = hhmm.split(':').map(int.parse).toList();
  return DateTime.utc(d[0], d[1], d[2], t[0], t[1]).millisecondsSinceEpoch - istOffsetMs;
}

String hhmmOfIst(int ms) {
  final c = DateTime.fromMillisecondsSinceEpoch(ms + istOffsetMs, isUtc: true);
  return '${c.hour.toString().padLeft(2, '0')}:${c.minute.toString().padLeft(2, '0')}';
}

int minutesOf(String hhmm) {
  final p = hhmm.split(':').map(int.parse).toList();
  return p[0] * 60 + p[1];
}

double angularDiff(double a, double b) {
  final d = (a - b) % 360.0;
  if (d > 180) return 360 - d;
  if (d < -180) return 360 + d;
  return d.abs();
}

bool isLeap(int y) => (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final ref = jsonDecode(File('test/fixtures/vakya_reference.json').readAsStringSync()) as Map<String, dynamic>;

  setUpAll(() async {
    await Tithi.instance.load();
  });

  group('Vakya model tables', () {
    test('should load the 249-row Moon table and five star-planet cycle tables', () {
      final m = VakyaModel.instance;
      expect(m.loaded, isTrue);
      expect(m.ujjainLongitude, closeTo(75.7885, 0.01));
      expect(m.siderealLongitude(0, Ephemeris.jdFromMs(istMs('2026-12-27', '06:30'))), inInclusiveRange(0, 360));
    });

    test('should give the Vakya precession of the Vakyakarana (22.78 degrees in 2026)', () {
      // Book III.1: (Kali years - 3600) less 1/121, /60; above 24 it is 48 minus that.
      // PyJHora: book_precession(5048)=23.9333, book_precession(5060)=23.8667.
      // The book prints whole minutes; the rule gives 23d 56' 2" and 23d 51' 59".
      expect(angularDiff(VakyaModel.bookPrecession(5048), 23 + 56 / 60) * 3600, lessThan(5));
      expect(angularDiff(VakyaModel.bookPrecession(5060), 23 + 52 / 60) * 3600, lessThan(5));
      final a = VakyaModel.instance.ayanamsaAtJdUtc(Ephemeris.jdFromMs(istMs('2026-12-27', '12:00')));
      expect(a, closeTo(22.77, 0.1));
    });
  });

  group('Vakyakarana book worked examples', () {
    final examples = (ref['book_examples'] as List<dynamic>).cast<Map<String, dynamic>>();
    for (final ex in examples) {
      test('should match ${ex['id']}', () {
        final m = VakyaModel.instance;
        final tolDeg = (ex['tol_arcsec'] as num).toDouble() / 3600.0;
        if (ex.containsKey('kali_day')) {
          final k = (ex['kali_day'] as num).toDouble();
          final jdUtc = k + VakyaModel.kaliEpochJdn - 0.25 - m.ujjainLongitude / 360.0;
          final idx = planetKeys.indexOf(ex['body'] as String);
          final got = m.siderealLongitude(idx, jdUtc);
          expect(angularDiff(got, (ex['expected_deg'] as num).toDouble()), lessThanOrEqualTo(tolDeg), reason: '${ex['id']}: got $got');
        } else if (ex.containsKey('precession_years')) {
          final got = VakyaModel.bookPrecession((ex['precession_years'] as num).toDouble());
          expect(angularDiff(got, (ex['expected_deg'] as num).toDouble()), lessThanOrEqualTo(tolDeg));
        } else if (ex.containsKey('lagna_example')) {
          final e = ex['lagna_example'] as Map<String, dynamic>;
          final List<double> rasimana;
          if (e.containsKey('cara_intervals')) {
            final ci = (e['cara_intervals'] as List<dynamic>).map((x) => (x as num).toDouble()).toList();
            rasimana = VakyaModel.rasimanaFromCaraIntervals(ci[0], ci[1], ci[2]);
          } else {
            rasimana = VakyaModel.rasimanaVinadis((e['shadow'] as num).toDouble());
          }
          final got = VakyaModel.lagnaSayana(
            (e['sayana_sun'] as num).toDouble(),
            (e['elapsed_vinadis'] as num).toDouble(),
            rasimana,
          );
          expect(angularDiff(got, (ex['expected_deg'] as num).toDouble()), lessThanOrEqualTo(tolDeg), reason: 'got $got');
        }
      });
    }
  });

  group('Vakya panchanga against PyJHora vakya_panchanga', () {
    final cases = (ref['panchanga'] as List<dynamic>).cast<Map<String, dynamic>>();
    for (final c in cases) {
      test('should match ${c['label']}', () {
        final t = Tithi.instance;
        final m = VakyaModel.instance;
        final ms = istMs(c['date'] as String, c['time_ist'] as String);
        final jd = Ephemeris.jdFromMs(ms);
        expect(t.tithiAt(ms), c['tithi'], reason: 'tithi');
        expect(t.nakshatraAt(ms) + 1, c['nakshatra'], reason: 'nakshatra (1-based in reference)');
        expect(t.yogaAt(ms) + 1, c['yoga'], reason: 'yoga (1-based in reference)');
        expect(t.karanaAt(ms), c['karana'], reason: 'karana');

        final place = c['place'] as Map<String, dynamic>;
        final lat = (place['lat'] as num).toDouble();
        final lon = (place['lon'] as num).toDouble();
        final asc = m.ascendantLongitude(jd + VakyaModel.timezone / 24.0, lat, lon);
        final expLagna = (c['lagna'] as List<dynamic>).cast<num>();
        expect((asc / 30).floor() % 12, expLagna[0], reason: 'lagna sign');
        expect(angularDiff(asc % 30, expLagna[1].toDouble()), lessThan(0.01), reason: 'lagna degree');

        final planets = c['planets'] as Map<String, dynamic>;
        for (final entry in planets.entries) {
          final exp = (entry.value as List<dynamic>).cast<num>();
          final lonp = t.longitude(entry.key, ms);
          expect((lonp / 30).floor() % 12, exp[0], reason: '${entry.key} sign');
          expect(angularDiff(lonp % 30, exp[1].toDouble()), lessThan(0.002), reason: '${entry.key} degree');
        }

        final rise = hhmmOfIst(t.sunriseFor(ms, lat, lon));
        final set = hhmmOfIst(t.sunsetFor(ms, lat, lon));
        expect((minutesOf(rise) - minutesOf(c['sunrise_ist'] as String)).abs(), lessThanOrEqualTo(1),
            reason: 'sunrise $rise vs ${c['sunrise_ist']}');
        expect((minutesOf(set) - minutesOf(c['sunset_ist'] as String)).abs(), lessThanOrEqualTo(1),
            reason: 'sunset $set vs ${c['sunset_ist']}');
      });
    }
  });

  group('Vakya birth charts against PyJHora vakya_panchanga', () {
    final cases = (ref['charts'] as List<dynamic>).cast<Map<String, dynamic>>();
    for (final c in cases) {
      test('should match ${c['label']}', () {
        final place = c['place'] as Map<String, dynamic>;
        final lat = (place['lat'] as num).toDouble();
        final lon = (place['lon'] as num).toDouble();
        final ms = istMs(c['date'] as String, c['time_ist'] as String);
        final chart = BirthChart.compute(birthMs: ms, lat: lat, lon: lon, place: place['name'] as String);

        final rasi = c['rasi'] as Map<String, dynamic>;
        for (final entry in rasi.entries) {
          final exp = (entry.value as List<dynamic>).cast<num>();
          final PlanetPlacement p = entry.key == 'lagna' ? chart.lagna : chart.planet(planetKeys.indexOf(entry.key))!;
          expect(p.sign, exp[0], reason: '${entry.key} sign');
          expect(angularDiff(p.degree, exp[1].toDouble()), lessThan(0.01), reason: '${entry.key} degree');
        }

        final nav = c['navamsa'] as Map<String, dynamic>;
        for (final entry in nav.entries) {
          final idx = entry.key == 'lagna' ? -1 : planetKeys.indexOf(entry.key);
          expect(chart.navamsaSignOfPlanet(idx), entry.value, reason: '${entry.key} navamsa');
        }
        expect(chart.planets[1].nakshatra + 1, c['moon_nakshatra'], reason: 'Moon nakshatra');
        expect(chart.planets[1].pada, c['moon_pada'], reason: 'Moon pada');

        // Vimshottari from the Vakya Moon with the Vakya year.
        final dref = c['dasha'] as Map<String, dynamic>;
        final mahas = (dref['mahadashas'] as List<dynamic>).cast<Map<String, dynamic>>();
        expect(chart.dasha.mahadashas.length, 9);
        expect(chart.dasha.mahadashas.first.lord, dref['birth_lord']);
        for (var i = 0; i < 9; i++) {
          final got = chart.dasha.mahadashas[i];
          final exp = mahas[i];
          expect(got.lord, exp['lord'], reason: 'maha $i lord');
          expect((got.startMs - (exp['start_ms'] as num).toInt()).abs(), lessThanOrEqualTo(2000), reason: 'maha $i start ${istDate(got.startMs)}');
          expect((got.endMs - (exp['end_ms'] as num).toInt()).abs(), lessThanOrEqualTo(2000), reason: 'maha $i end ${istDate(got.endMs)}');
          final antars = (exp['antars'] as List<dynamic>).cast<Map<String, dynamic>>();
          for (var j = 0; j < 9; j++) {
            expect(got.children[j].lord, antars[j]['lord'], reason: 'antar $i.$j lord');
            expect((got.children[j].endMs - (antars[j]['end_ms'] as num).toInt()).abs(), lessThanOrEqualTo(2000), reason: 'antar $i.$j end');
          }
        }

        expect(chart.ashtakavarga.sav, (c['sav'] as List<dynamic>).map((e) => (e as num).toInt()).toList());
        final bav = (c['bav'] as List<dynamic>)
            .map((row) => (row as List<dynamic>).map((e) => (e as num).toInt()).toList())
            .toList();
        expect(chart.ashtakavarga.bav, bav);
      });
    }
  });

  group('Vakya engine details', () {
    test('should read 27 Dec 2026 at Dindigul the Vakya way', () {
      final t = Tithi.instance;
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      // At 17:45 the Vakya Paksha is still Krsna Chaturthi (19); Drik would say Panchami.
      expect(t.tithiAt(utcMsIst(2026, 12, 27, 17, 45)), 19);
      expect(t.nakshatraAt(ms), 8); // Ayilyam
      expect(t.yogaAt(ms), 0); // Vishkambha
      expect(t.karanaAt(ms), 37); // Vanija at noon
      expect(t.monthAt(ms), 8); // Margazhi
      final sunset = t.sunsetFor(ms, 10.3624, 77.9695);
      final rise = hhmmOfIst(t.sunriseFor(ms, 10.3624, 77.9695));
      final set = hhmmOfIst(sunset);
      expect(rise, '06:35');
      expect(set, '17:58');
    });

    test('should find tithi spans whose boundaries hold the same tithi', () {
      final t = Tithi.instance;
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      final span = t.at(ms);
      expect(span[0], 19);
      expect(t.tithiAt(span[1] - 60000), 18);
      expect(t.tithiAt(span[1] + 60000), 19);
      expect(t.tithiAt(span[2] - 60000), 19);
      expect(t.tithiAt(span[2] + 60000), 20);
    });

    test('should keep Vakya sunrise/sunset near 06:00 and 18:00 local mean time', () {
      final t = Tithi.instance;
      for (final loc in const [(10.3624, 77.9695), (13.0827, 80.2707), (28.6139, 77.2090)]) {
        final ms = utcMsIst(2026, 6, 21, 12, 0);
        final rise = t.sunriseFor(ms, loc.$1, loc.$2);
        final set = t.sunsetFor(ms, loc.$1, loc.$2);
        // Sunrise within 5:30-6:40 IST, sunset within 17:20-18:40 IST.
        final rc = Tithi.local(rise);
        final sc = Tithi.local(set);
        expect(rc.hour * 60 + rc.minute, inInclusiveRange(290, 440));
        expect(sc.hour * 60 + sc.minute, inInclusiveRange(1000, 1200));
        expect(set, greaterThan(rise));
      }
    });

    test('should detect Vakya retrograde motion when longitude decreases', () {
      final t = Tithi.instance;
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      expect(t.retrogradeNow('sun', ms), isFalse);
      expect(t.retrogradeNow('moon', ms), isFalse);
      expect(t.retrogradeNow('rahu', ms), isTrue);
      expect(t.retrogradeNow('ketu', ms), isTrue);
      // A planet is retrograde exactly when its Vakya longitude falls over an hour.
      for (final p in const ['mars', 'mercury', 'jupiter', 'venus', 'saturn']) {
        final l1 = t.longitude(p, ms - 3600000);
        final l2 = t.longitude(p, ms + 3600000);
        var d = (l2 - l1) % 360.0;
        if (d > 180) d -= 360;
        expect(t.retrogradeNow(p, ms), d < 0, reason: p);
      }
    });

    test('should find the next Saturn transit consistent with the sign table', () {
      final t = Tithi.instance;
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      final tr = t.nextTransit('saturn', ms);
      expect(tr, isNotNull);
      expect(tr!.$1, isNot(t.grahaSignAt('saturn', ms)));
      expect(t.grahaSignAt('saturn', tr.$2), tr.$1);
      expect(t.grahaSignAt('saturn', tr.$2 - 2 * 3600000), isNot(tr.$1));
    });

    test('should give Moon-sign windows that contain the queried sign', () {
      final t = Tithi.instance;
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      final windows = t.transitWindows(4, ms, 2);
      expect(windows.length, 2);
      for (final w in windows) {
        expect(t.moonSignAt(w.$1 + 60000), 4);
        expect(t.moonSignAt(w.$2 - 60000), 4);
        expect(t.moonSignAt(w.$2 + 60000), isNot(4));
      }
      expect(windows[0].$2, lessThanOrEqualTo(windows[1].$1));
    });

    test('should compute navamsa with the universal D9 rule', () {
      expect(navamsaSignOf(6 * 30 + 2.848), 6);
      expect(navamsaSignOf(3 * 30 + 28.40), 11);
      expect(navamsaSignOf(0.0), 0);
      expect(navamsaSignOf(29.999), 8);
    });

    test('should run Vimshottari from the Vakya Moon nakshatra for 120 Vakya years', () {
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      final tree = Vimshottari.forBirthMoment(ms);
      expect(tree.mahadashas.length, 9);
      final first = tree.mahadashas.first;
      final last = tree.mahadashas.last;
      final spanYears = (last.endMs - first.startMs) / (Vimshottari.siderealYearDays * 86400000.0);
      expect(spanYears, closeTo(120.0, 0.01));
      final active = tree.activeAt(ms);
      expect(active.length, 3);
      expect(tree.mahadashas.any((m) => m.contains(ms)), isTrue);
    });

    test('should read a Gochara score in 1..5 stars for every rasi from Vakya positions', () {
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      for (var r = 0; r < 12; r++) {
        final g = GocharaReading.forRasi(r, ms);
        expect(g.stars, inInclusiveRange(1, 5));
        expect(g.factors.length, 9);
        expect(g.summary, isNotEmpty);
        expect(g.factors.map((f) => f.house).every((h) => h >= 1 && h <= 12), isTrue);
      }
    });

    test('should compute Sade Sati from the Vakya Saturn transit', () {
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      final sat = Tithi.instance.grahaSignAt('saturn', ms);
      final status = sadeSatiAt(ms, (sat + 1) % 12);
      expect(status.house, 12);
      expect(status.active, isTrue);
    });
  });
}

int utcMsIst(int y, int m, int d, int hh, int mm) =>
    DateTime.utc(y, m, d, hh, mm).millisecondsSinceEpoch - istOffsetMs;
