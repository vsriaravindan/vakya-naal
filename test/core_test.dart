import 'package:vakya_naal/core/astro.dart';
import 'package:vakya_naal/core/chandra_alerts.dart';
import 'package:vakya_naal/core/dasha.dart';
import 'package:vakya_naal/core/festivals.dart';
import 'package:vakya_naal/core/formats.dart';
import 'package:vakya_naal/core/jyotisha.dart';
import 'package:vakya_naal/core/models.dart';
import 'package:vakya_naal/core/names.dart';
import 'package:vakya_naal/core/panchangam.dart';
import 'package:vakya_naal/core/tithi.dart';
import 'package:flutter_test/flutter_test.dart';

// Dindigul, the app's default location.
const double lat = 10.3624;
const double lon = 77.9695;

int utcMsIst(int y, int m, int d, int hh, int mm) =>
    DateTime.utc(y, m, d, hh, mm).millisecondsSinceEpoch - istOffsetMs;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Tithi.instance.load();
  });

  group('Vakya panchanga', () {
    test('should read 27 Dec 2026 at Dindigul as Krsna Chaturthi, Ayilyam, Vishkambha, Balava', () {
      final t = Tithi.instance;
      final noon = utcMsIst(2026, 12, 27, 12, 0);
      final sunset = t.sunsetFor(noon, lat, lon);
      final th = t.at(sunset);
      expect(th[0], 19);
      expect(t.bareName(th[0]), 'Chaturthi');
      expect(t.label(th[0]), 'Krsna (theipirai) Chaturthi');
      expect(t.scriptName(th[0]), 'சதுர்த்தி');
      expect(t.nakshatraAt(sunset), 8);
      expect(Tithi.nakshatras[t.nakshatraAt(sunset)], 'Ayilyam');
      expect(t.yogaAt(sunset), 0);
      expect(yogaNames[t.yogaAt(sunset)], 'Vishkambha');
      expect(t.karanaAt(sunset), 38);
      expect(karanaNameOf(t.karanaAt(sunset)), 'Balava');
      expect(t.karanaAt(noon), 37);
      expect(karanaNameOf(t.karanaAt(noon)), 'Bava');
    });

    test('should give Vakya sunrise 06:35 and sunset 17:58 on 27 Dec 2026 at Dindigul', () {
      final t = Tithi.instance;
      final noon = utcMsIst(2026, 12, 27, 12, 0);
      final rise = Tithi.local(t.sunriseFor(noon, lat, lon));
      final set = Tithi.local(t.sunsetFor(noon, lat, lon));
      expect(rise.hour * 60 + rise.minute, 6 * 60 + 35);
      expect(set.hour * 60 + set.minute, 17 * 60 + 58);
    });

    test('should call 27 Dec 2026 Margazhi 12', () {
      final t = Tithi.instance;
      final noon = utcMsIst(2026, 12, 27, 12, 0);
      final sunrise = t.sunriseFor(noon, lat, lon);
      expect(Tithi.months[t.monthAt(noon)], 'Margazhi');
      final md = Festivals.instance.monthAndDay(sunrise, lat, lon);
      expect(md.$1, 8);
      expect(md.$2, 12);
    });

    test('should list the week strip tithi numbers 27 Dec 2026 .. 2 Jan 2027 as 4..10', () {
      final t = Tithi.instance;
      final nums = <int>[];
      for (var i = 0; i < 7; i++) {
        final ms = utcMsIst(2026, 12, 27 + i, 12, 0);
        final th = t.at(t.sunriseFor(ms, lat, lon))[0];
        nums.add(th <= 15 ? th : th - 15);
      }
      expect(nums, [4, 5, 6, 7, 8, 9, 10]);
    });

    test('should compute spans in the 20th century as well (1905)', () {
      final t = Tithi.instance;
      final ms = utcMsIst(1905, 6, 15, 12, 0);
      final th = t.at(ms);
      expect(th[0], inInclusiveRange(1, 30));
      expect(t.monthAt(ms), inInclusiveRange(0, 11));
      expect(th[1], lessThan(ms));
      expect(th[2], greaterThan(ms));
    });
  });

  group('festivals', () {
    Map<int, List<String>> monthMarks(int year, int month) {
      final out = <int, List<String>>{};
      final days = DateTime(year, month + 1, 0).day;
      for (var d = 1; d <= days; d++) {
        final ms = DateTime.utc(year, month, d, 12).millisecondsSinceEpoch;
        final t = Tithi.instance;
        final basis = t.sunsetFor(ms, lat, lon);
        final marks = Festivals.instance.forDay(ms, lat, lon, basis);
        if (marks.isNotEmpty) out[d] = marks.map((m) => m.id).toList();
      }
      return out;
    }

    test('should mark December 2026 the Vakya way', () {
      final marks = monthMarks(2026, 12);
      expect(marks[4], ['EKADASI']);
      expect(marks[6], ['BULL']);
      expect(marks[7], ['KARTHIGAI_SOMAVARAM']);
      expect(marks[8], ['MOON_NEW']);
      expect(marks[9], ['MOON_NEW']); // Amavasya at two sunrises (vriddhi)
      expect(marks[13], ['NAMAM']); // Thiruvonam at two sunrises (vriddhi)
      expect(marks[14], ['KARTHIGAI_SOMAVARAM', 'NAMAM']);
      expect(marks[20], ['VAIKUNTA_EKADASI', 'EKADASI']);
      expect(marks[21], ['BULL']);
      expect(marks[22], ['KIRUTHIGAI']);
      expect(marks[24], ['MOON_FULL']);
      expect(marks.containsKey(12), isFalse);
      expect(marks.containsKey(27), isFalse);
    });

    test('should place Vakya Pongal on 15 Jan 2027 and Maatu Pongal on 16 Jan 2027', () {
      final t = Tithi.instance;
      final pongalMs = utcMsIst(2027, 1, 15, 12, 0);
      final pMarks = Festivals.instance.forDay(pongalMs, lat, lon, t.sunsetFor(pongalMs, lat, lon));
      expect(pMarks.first.name, 'Pongal');
      expect(pMarks.first.major, isTrue);
      final mdP = Festivals.instance.monthAndDay(t.sunriseFor(pongalMs, lat, lon), lat, lon);
      expect(mdP, (9, 1));
      final previous = utcMsIst(2027, 1, 14, 12, 0);
      final prevMarks = Festivals.instance.forDay(previous, lat, lon, t.sunsetFor(previous, lat, lon));
      expect(prevMarks.any((m) => m.name == 'Pongal'), isFalse);
      final mdPrev = Festivals.instance.monthAndDay(t.sunriseFor(previous, lat, lon), lat, lon);
      expect(mdPrev.$1, 8);
      final maatuMs = utcMsIst(2027, 1, 16, 12, 0);
      final mMarks = Festivals.instance.forDay(maatuMs, lat, lon, t.sunsetFor(maatuMs, lat, lon));
      expect(mMarks.any((m) => m.name == 'Maatu Pongal'), isTrue);
    });

    test('should tie Pradosham to the Vakya sunset tithi', () {
      final ms = utcMsIst(2026, 12, 21, 12, 0);
      final t = Tithi.instance;
      final sunset = t.sunsetFor(ms, lat, lon);
      final marks = Festivals.instance.forDay(ms, lat, lon, sunset);
      expect(marks.any((m) => m.id == 'BULL'), isTrue);
      // The 20th is not Pradosham in the Vakya reading.
      final prev = utcMsIst(2026, 12, 20, 12, 0);
      final prevMarks = Festivals.instance.forDay(prev, lat, lon, t.sunsetFor(prev, lat, lon));
      expect(prevMarks.any((m) => m.id == 'BULL'), isFalse);
    });
  });

  group('panchangam timing', () {
    test('should place Rahu kalam, Yamagandam and Kuligai in their Sunday octants', () {
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      final sunrise = Tithi.instance.sunriseFor(ms, lat, lon);
      final sunset = Tithi.instance.sunsetFor(ms, lat, lon);
      final k = Panchangam.instance.kalam(ms, sunrise, sunset);
      expect(Panchangam.instance.weekdayIndex(ms), 0);
      expect(k.$1.name, 'Rahu kalam');
      final dayLen = sunset - sunrise;
      expect(k.$1.start - sunrise, closeTo(dayLen * 7 / 8, 2));
      expect(k.$2.start - sunrise, closeTo(dayLen * 4 / 8, 2));
      expect(k.$3.start - sunrise, closeTo(dayLen * 6 / 8, 2));
    });

    test('should centre Abhijit 24 minutes either side of midday', () {
      final ab = Panchangam.instance.abhijit(1000, 9000);
      expect(ab.start, 5000 - 1440000);
      expect(ab.end, 5000 + 1440000);
    });

    test('should give Brahma muhurta as the last two muhurtas before sunrise', () {
      final b = Panchangam.instance.brahmaMuhurta(10000000);
      expect(b.start, 10000000 - 96 * 60000);
      expect(b.end, 10000000 - 48 * 60000);
    });

    test('should build 16 Gowri spans starting at sunrise and sunset', () {
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      final t = Tithi.instance;
      final sunrise = t.sunriseFor(ms, lat, lon);
      final sunset = t.sunsetFor(ms, lat, lon);
      final next = t.sunriseFor(ms + 86400000, lat, lon);
      final g = Panchangam.instance.gowri(ms, sunrise, sunset, next);
      expect(g.length, 16);
      expect(g.first.start, sunrise);
      expect(g[8].start, sunset);
      expect(Panchangam.instance.isAuspicious('Amirtham'), isTrue);
      expect(Panchangam.instance.isAuspicious('Rogam'), isFalse);
    });

    test('should return good windows that avoid every kalam window', () {
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      final t = Tithi.instance;
      final sunrise = t.sunriseFor(ms, lat, lon);
      final sunset = t.sunsetFor(ms, lat, lon);
      final next = t.sunriseFor(ms + 86400000, lat, lon);
      final good = Panchangam.instance.goodWindows(ms, sunrise, sunset, next);
      expect(good, isNotEmpty);
      final (rk, yk, kk) = Panchangam.instance.kalam(ms, sunrise, sunset);
      for (final w in good) {
        expect(w.end, greaterThan(w.start));
        for (final bad in [rk, yk, kk]) {
          expect(w.end <= bad.start || w.start >= bad.end, isTrue, reason: '${w.name} overlaps ${bad.name}');
        }
      }
      for (var i = 1; i < good.length; i++) {
        expect(good[i].start, greaterThanOrEqualTo(good[i - 1].end));
      }
    });
  });

  group('dasha', () {
    test('should start the Vimshottari cycle from the birth nakshatra lord', () {
      final birth = utcMsIst(1990, 6, 15, 8, 30);
      final t = Tithi.instance;
      final nak = t.nakshatraAt(birth);
      final cur = Dasha.instance.current(birth, nak, birth + 1000);
      expect(cur, isNotNull);
      expect(cur!.maha, Dasha.lords[nak % 9]);
      expect(cur.mahaEnd, greaterThan(birth));
      expect(cur.antarEnd, lessThanOrEqualTo(cur.mahaEnd));
      expect(Dasha.lords, contains(cur.pratyantar));
    });

    test('should have no dasha without birth details', () {
      expect(Dasha.instance.current(0, -1, 1000), isNull);
    });
  });

  group('chandra alerts', () {
    test('should produce no alert without a natal moon', () {
      expect(ChandraAlerts.instance.message(natalMoon: -1, nowMs: 0), isNull);
    });

    test('should title the alert today/tomorrow and name the 8th sign', () {
      final t = Tithi.instance;
      final now = utcMsIst(2026, 12, 27, 10, 0);
      final windows = t.transitWindows(7, now, 2);
      expect(windows, isNotEmpty);
      final start = windows.first.$1;
      final live = ChandraAlerts.instance.message(natalMoon: 0, nowMs: start + 60000);
      expect(live, isNotNull);
      expect(live!.$1, 'Chandra Ashtamam today');
      expect(live.$2, contains('Vrichigam'));
      expect(live.$2, contains('the 8th from your Chandra'));
      final before = ChandraAlerts.instance.message(natalMoon: 0, nowMs: start - 86400000);
      if (before != null) {
        expect(before.$1, 'Chandra Ashtamam tomorrow');
        expect(before.$2, contains('tomorrow'));
      }
    });
  });

  group('shraddha', () {
    test('should keep the shraddha date in the same Tamil month and tithi', () {
      final death = utcMsIst(2019, 3, 5, 14, 20);
      final t = Tithi.instance;
      final res = shraddhaDate(death, 2027, lat, lon);
      expect(res, isNotNull);
      final ms = res!.$1;
      expect(t.monthAt(ms), t.monthAt(death));
      expect(res.$2, isNotEmpty);
      expect(t.at(t.sunriseFor(ms, lat, lon))[0], t.at(death)[0]);
    });

    test('should find the next occurrence in the future within ~13 months', () {
      final death = utcMsIst(2019, 3, 5, 14, 20);
      final now = utcMsIst(2026, 12, 27, 10, 0);
      final next = nextOccurrence(death, now, 2026, lat, lon);
      expect(next, isNotNull);
      expect(next!.$1, greaterThanOrEqualTo(now - 86400000));
      expect(next.$1, lessThan(now + 400 * 86400000));
      expect(next.$2, greaterThanOrEqualTo(0));
    });

    test('should include month, tithi, date and reason in the shraddha text', () {
      final death = utcMsIst(2019, 3, 5, 14, 20);
      final text = shraddhaText(death, 2027, lat, lon);
      expect(text, contains('Shraddha: '));
      expect(text, contains(Tithi.instance.label(Tithi.instance.at(death)[0])));
    });
  });

  group('star birthdays', () {
    test('should find the janma nakshatra day in the birth month', () {
      final birth = utcMsIst(1992, 8, 14, 6, 45);
      final t = Tithi.instance;
      final nak = t.nakshatraAt(birth);
      final next = nextStarBirthday(birth, nak, utcMsIst(2026, 12, 27, 10, 0), 2026, lat, lon);
      expect(next, isNotNull);
      expect(t.nakshatraAt(next!.$1), nak);
      expect(t.monthAt(next.$1), t.monthAt(birth));
    });
  });

  group('guidance narrative', () {
    test('should produce gochara, dasha and transit sentences with birth data', () {
      final birth = utcMsIst(1990, 6, 15, 8, 30);
      final t = Tithi.instance;
      final natal = t.moonSignAt(birth);
      final nak = t.nakshatraAt(birth);
      final now = utcMsIst(2026, 12, 27, 10, 0);
      final g = guidanceNarrative(
        natal: natal,
        natalNak: nak,
        birthMs: birth,
        nowMs: now,
        lat: lat,
        lon: lon,
        basisMomentMs: t.sunriseFor(now, lat, lon),
      );
      expect(g.today, isNotEmpty);
      expect(g.period, isNotEmpty);
      expect(g.period.first, startsWith('You are in '));
      expect(g.today.any((s) => s.contains('tara bala is')), isTrue);
      expect(g.today.first, startsWith('Gochara is '));
      expect(g.transits, isNotEmpty);
    });
  });

  group('gochara scoring', () {
    test('should weigh slow grahas and return explainable factors', () {
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      final g = GocharaReading.forRasi(1, ms);
      expect(g.rasi, 1);
      expect(g.factors.length, 9);
      final sat = g.factors.firstWhere((f) => f.planet == 6);
      // Vakya Saturn is in Meenam (11), the 11th from Rishabam (1): favourable.
      expect(sat.house, 11);
      expect(sat.favourable, isTrue);
      expect(sat.weight, 3.0);
      expect(g.positives.first.weight, greaterThanOrEqualTo(g.positives.last.weight));
      final good = g.factors.where((f) => f.favourable).fold<double>(0, (a, f) => a + f.weight);
      final total = g.factors.fold<double>(0, (a, f) => a + f.weight);
      expect(g.ratio, closeTo(good / total, 1e-9));
    });

    test('should give the same reading for the same inputs and different for another rasi', () {
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      final a = GocharaReading.forRasi(3, ms);
      final b = GocharaReading.forRasi(3, ms);
      expect(a.stars, b.stars);
      expect(a.summary, b.summary);
      final c = GocharaReading.forRasi(9, ms);
      expect(c.factors.map((f) => f.house).toList() == a.factors.map((f) => f.house).toList(), isFalse);
    });
  });

  group('birth chart extras', () {
    test('should detect Kuja dosha from Lagna and Moon and compute navamsa', () {
      final ms = utcMsIst(1990, 8, 15, 10, 30);
      final chart = BirthChart.compute(birthMs: ms, lat: 9.9252, lon: 78.1198, place: 'Madurai');
      // Vakya Mars in Mesham is the 7th from Thulaam Lagna and 12th from Rishabam Moon.
      expect(chart.planets[2].sign, 0);
      expect(chart.planets[2].house, 7);
      expect(chart.manglikFromLagna(), isTrue);
      expect(chart.manglikFromMoon(), isTrue);
      expect(chart.planets[1].name, 'Chandran');
      expect(chart.planets[1].nakshatraName, 'Rohini');
      expect(chart.planets[1].pada, 3);
      expect(chart.tithiName, startsWith('Krsna'));
      expect(chart.rasiChart()[chart.lagna.sign], contains('Lagna'));
      expect(chart.houseOccupants(7), contains('Sevvai'));
      expect(chart.houseOccupants(1), isEmpty);
    });
  });

  group('observances & parsing', () {
    test('should round-trip observance JSON', () {
      const o = Observance(
        id: 'x',
        name: 'Pradosham',
        tithis: [13, 28],
        wallpaperUri: '/tmp/w.jpg',
        restoreUri: '',
        enabled: true,
      );
      final back = Observance.fromJson(o.toJson());
      expect(back.id, o.id);
      expect(back.name, o.name);
      expect(back.tithis, o.tithis);
      expect(back.wallpaperUri, o.wallpaperUri);
      expect(back.restoreUri, '');
      expect(back.enabled, isTrue);
      expect(back.matches(13), isTrue);
      expect(back.matches(14), isFalse);
    });

    test('should parse dates and times like the app formats', () {
      expect(parseDate('27-12-2026'), (27, 12, 2026));
      expect(parseDate('2026-12-27'), (27, 12, 2026));
      expect(parseDate('bad'), isNull);
      expect(fmtDate(5, 3, 2026), '05-03-2026');
      expect(fmtDateIso('2026-12-27'), '27-12-2026');
      expect(fmtTime12('00:05'), '12:05 AM');
      expect(fmtTime12('13:45'), '01:45 PM');
      expect(parseTime('03:50 PM'), (15, 50));
      expect(parseTime('12:00 AM'), (0, 0));
      expect(parseTime('12:00 PM'), (12, 0));
      expect(parseTime('10:05'), (10, 5));
      expect(ordinal(1), '1st');
      expect(ordinal(12), '12th');
      expect(ordinal(8), '8th');
      expect(shortLabel(16), 'Krsna Pratipada');
      expect(tithiName(15), 'Pournami');
      expect(tithiName(30), 'Amavasya');
      expect(tithiName(20), 'Panchami');
    });

    test('should find the next observance within 46 days', () {
      const obs = [
        Observance(
          id: 'p',
          name: 'Pradosham',
          tithis: [13, 28],
          wallpaperUri: '',
          restoreUri: '',
          enabled: true,
        ),
      ];
      final next = nextObservance(obs, utcMsIst(2026, 12, 27, 10, 0), lat, lon);
      expect(next, isNotNull);
      expect(next!.$1, 'Pradosham');
      expect(next.$3, inInclusiveRange(0, 45));
    });

    test('should use IST midnight as the chandra day start', () {
      final ms = utcMsIst(2026, 12, 27, 10, 0);
      expect(ChandraAlerts.dayStart(ms), utcMsIst(2026, 12, 27, 0, 0));
    });
  });
}
