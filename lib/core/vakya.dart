import 'dart:convert';
import 'dart:math' as math;

/// The Vakya (Vakyakarana) astronomical model, ported from PyJHora's
/// `vakya_panchanga.py` (AGPL-3.0-or-later), which passes all 68 worked
/// examples of "Vakyakarana with Laghuprakasika by Sundararaja" (Kuppanna
/// Sastri & Sarma, Kuppanna Sastri Research Institute, Madras, 1962).
///
/// Everything is arithmetic on the Kali ahargana (days since the Kali epoch
/// at Ujjain mean sunrise): the Sun's Bhupajna table, the Moon's 248-row
/// table, Rahu's fraction, the star-planet Mandala/Cycle tables, and the
/// Vakya precession, Cara and Rasimanas for sunrise, sunset and Lagna.
/// Positions are nirayana (sidereal) as the book defines them.
class VakyaModel {
  VakyaModel._();
  static final VakyaModel instance = VakyaModel._();

  static const double arc360 = 21600.0; // arc-minutes in a circle
  static const int kaliEpochJdn = 588466; // JDN of the Kali epoch (18 Feb 3102 BCE Julian)
  static const double timezone = 5.5; // IST, fixed for the app's Indian places
  static const double siderealYearDays = 365.2587565; // Vakya / Surya Siddhanta year

  // Sun: Bhupajna deduction (arc-min) at 10*i days from Mesha sankramana (I.5a).
  static const List<double> bhupa = [
    0, 14, 32, 54, 78, 105, 133, 163, 194, 224, 254, 284, 311, 335, 358, 376, 391, 403, 411,
    415, 416, 412, 406, 398, 386, 374, 361, 347, 334, 322, 311, 303, 297, 295, 296, 301, 309, 322,
  ];

  // Bhujantara vinadis at the end of the rasis Mesha..Meena (I.16a).
  static const List<double> bhujantara = [16, 7, -5, -15, -21, -21, -14, -6, 4, 14, 20, 21];

  static const double moonSodhyaDays = 1600984;
  static const int moonDiv1 = 12372, moonDiv2 = 3031, moonDiv3 = 248;
  static const double moonMult1 = (9 * 30 + 27) * 60 + 48 + 10 / 60.0;
  static const double moonMult2 = (11 * 30 + 7) * 60 + 31 + 1 / 60.0;
  static const double moonMult3 = 27 * 60 + 44 + 6 / 60.0;
  static const double moonDhruva = (7 * 30 + 2) * 60 + 0 + 7 / 60.0;
  static const double moonRefMotionDeg = 13 + 11 / 60.0;

  static const double rahuSodhyaDays = 1600066;
  static const double rahuFractionNum = 9.0;
  static const double rahuFractionDen = 169809.0;
  static const double rahuPeriod = 6792.0;
  static const double rahuRasiDays = 566.0;

  static const List<double> caraPerShadow = [20.0, 16.0, 20.0 / 3.0];
  static const List<double> rasimanaBase = [278.0, 299.0, 323.0];
  static const double gnomon = 12.0;

  static const List<String> starPlanets = ['mars', 'mercury', 'jupiter', 'venus', 'saturn'];

  bool loaded = false;
  double ujjainLongitude = 75.7683;
  List<double> _moon = const [];
  final Map<String, Map<int, List<_PlanetRow>>> _planets = {};

  static const Map<String, _PlanetConst> _consts = {
    'mars': _PlanetConst(
      sodhyaDays: 1552827 + 35 / 60.0,
      sodhyaDhruva: -402,
      cycle: 780,
      ncycle: 15,
      apogee: 118.0,
      mandalas: [
        (634089 + 9 / 60.0, 4.0),
        (132589 + 21 / 60.0, 27.0),
        (28857 + 41 / 60.0, 133.0),
        (17158 + 37 / 60.0, -504.0),
        (11699 + 4 / 60.0, 638.0),
      ],
    ),
    'mercury': _PlanetConst(
      sodhyaDays: 1592740 + 22 / 60.0,
      sodhyaDhruva: -32,
      cycle: 116,
      ncycle: 22,
      apogee: 210.0,
      mandalas: [
        (16801 + 54 / 60.0, -1.0),
        (4750 + 53 / 60.0, 149.0),
        (2549 + 15 / 60.0, -447.0),
      ],
    ),
    'jupiter': _PlanetConst(
      sodhyaDays: 1570425 + 17 / 60.0,
      sodhyaDhruva: -261,
      cycle: 399,
      ncycle: 11,
      apogee: 180.0,
      mandalas: [
        (125648 + 50 / 60.0, -9.0),
        (65018 + 17 / 60.0, 133.0),
        (30315 + 17 / 60.0, -71.0),
        (21539 + 48 / 60.0, -619.0),
        (4387 + 44 / 60.0, 274.0),
      ],
    ),
    'venus': _PlanetConst(
      sodhyaDays: 1561937 + 44 / 60.0,
      sodhyaDhruva: 17,
      cycle: 584,
      ncycle: 5,
      apogee: 90.0,
      mandalas: [
        (437945 + 9 / 60.0, 0.0),
        (174594 + 8 / 60.0, 29.0),
        (88756 + 53 / 60.0, -58.0),
        (44962 + 23 / 60.0, 2103.0),
        (2919 + 38 / 60.0, -144.0),
      ],
    ),
    'saturn': _PlanetConst(
      sodhyaDays: 1589474 + 28 / 60.0,
      sodhyaDhruva: -326,
      cycle: 378,
      ncycle: 29,
      apogee: 236.0,
      mandalas: [
        (570534 + 8 / 60.0, 5.0),
        (182994 + 23 / 60.0, -13.0),
        (21551.0, 43.0),
        (10964 + 32 / 60.0, 401.0),
      ],
    ),
  };

  void loadJson(String raw) {
    final o = jsonDecode(raw) as Map<String, dynamic>;
    ujjainLongitude = (o['ujjainLongitude'] as num).toDouble();
    _moon = (o['moon'] as List<dynamic>).map((e) => (e as num).toDouble()).toList();
    _planets.clear();
    final planets = o['planets'] as Map<String, dynamic>;
    for (final entry in planets.entries) {
      final cycles = entry.value as Map<String, dynamic>;
      final m = <int, List<_PlanetRow>>{};
      for (final c in cycles.entries) {
        final rows = (c.value as List<dynamic>).map((r) {
          final a = r as List<dynamic>;
          return _PlanetRow(
            (a[0] as num).toInt(),
            (a[1] as num).toDouble(),
            (a[2] as num).toDouble(),
            a[3] == null ? null : (a[3] as num).toDouble(),
          );
        }).toList();
        m[int.parse(c.key)] = rows;
      }
      _planets[entry.key] = m;
    }
    loaded = true;
  }

  // ------------------------------------------------------------ helpers
  static double _wrapDiff(double a, double b) => ((b - a + arc360 / 2) % arc360) - arc360 / 2;

  static double _posMod(double x, double m) => ((x % m) + m) % m;

  // ------------------------------------------------------------ Kali days
  static double kaliDaysToYearStart(int kaliYear) =>
      365.25 * kaliYear + (5.0 * kaliYear - 1237.0) / 576.0;

  static int kaliYearOf(double k) {
    var y = ((k - (-1237.0 / 576.0)) / (365.25 + 5.0 / 576.0)).toInt();
    while (kaliDaysToYearStart(y) > k) {
      y--;
    }
    while (kaliDaysToYearStart(y + 1) <= k) {
      y++;
    }
    return y;
  }

  /// Kali days (fractional) of a UT Julian day; 0 is Ujjain mean sunrise of the Kali epoch.
  double kaliDaysFromJdUtc(double jdUtc) => jdUtc + ujjainLongitude / 360.0 + 0.25 - kaliEpochJdn;

  /// Local civil Julian day for Unix-epoch milliseconds (IST).
  static double jdUtcFromMs(int ms) => ms / 86400000.0 + 2440587.5;

  static double localCivilJdFromMs(int ms) => jdUtcFromMs(ms) + timezone / 24.0;

  static int msFromLocalCivilJd(double jdLocal) => ((jdLocal - timezone / 24.0 - 2440587.5) * 86400000.0).round();

  // ------------------------------------------------------------ bodies
  (double, double) sunState(double n) {
    final y = kaliYearOf(n);
    final elapsed = n - kaliDaysToYearStart(y);
    final i = (elapsed / 10.0).floor();
    final frac = (elapsed - 10.0 * i) / 10.0;
    final a = bhupa[i.clamp(0, bhupa.length - 1)];
    final b = bhupa[(i + 1).clamp(0, bhupa.length - 1)];
    final bhupaVal = a + (b - a) * frac;
    final approx = elapsed * 60.0;
    final trueLon = approx - bhupaVal;
    final dm = 60.0 - (b - a) / 10.0;
    return (_posMod(trueLon, arc360), dm);
  }

  (double, double) moonState(double n) {
    final ni = (n + 0.5).floor() - moonSodhyaDays.toInt();
    final a0 = ni - 1;
    final q1 = _floorDiv(a0, moonDiv1);
    final rem1 = a0 - q1 * moonDiv1;
    final q2 = _floorDiv(rem1, moonDiv2);
    final rem2 = rem1 - q2 * moonDiv2;
    final q3 = _floorDiv(rem2, moonDiv3);
    final r0 = rem2 - q3 * moonDiv3;
    final r = r0 + 1;
    final dhruva = q1 * moonMult1 + q2 * moonMult2 + q3 * moonMult3 + moonDhruva;
    final value = _moon[r];
    final uncorrected = dhruva + value;
    final dm = r > 1 ? _wrapDiff(_moon[r - 1], _moon[r]) : _moon[1];
    final vinadis = 32 * q3 - 8 * q2;
    final corrArcsec = (dm / 60.0 - moonRefMotionDeg) * vinadis;
    final trueLon = uncorrected + corrArcsec / 60.0;
    return (_posMod(trueLon, arc360), dm);
  }

  (double, double) _rahuState(double n) {
    var k = n - rahuSodhyaDays;
    k -= k * rahuFractionNum / rahuFractionDen;
    final rem = k % rahuPeriod;
    final elapsedDeg = rem / rahuRasiDays * 30.0;
    final rahu = _posMod(360.0 - elapsedDeg, 360.0);
    final dm = -(1.0 - rahuFractionNum / rahuFractionDen) / rahuRasiDays * 30.0 * 60.0;
    return (rahu * 60.0, dm);
  }

  (double, int, double, List<(double, int)>) planetDhruvaAndCycle(String planet, double n) {
    final c = _consts[planet]!;
    var d = n - c.sodhyaDays;
    var dh = c.sodhyaDhruva;
    final used = <(double, int)>[];
    final mandalas = [...c.mandalas]..sort((a, b) => b.$1.compareTo(a.$1));
    for (final m in mandalas) {
      final q = (d / m.$1).floor();
      if (q != 0) {
        d -= q * m.$1;
        dh += q * m.$2;
        used.add((m.$1, q));
      }
    }
    final cycles = (d / c.cycle).floor();
    final day = d - cycles * c.cycle;
    return (dh, cycles, day, used);
  }

  double _correctedRow(String planet, _PlanetRow row, double dhruva) {
    final s = (planet == 'venus' && dhruva < 0 && row.samNeg != null) ? row.samNeg! : row.sam;
    return row.arcMin + s * dhruva / 60.0;
  }

  (double, double) _planetState(String planet, double n) {
    final rowsByCycle = _planets[planet]!;
    final c = _consts[planet]!;
    final (dh, cycles, day, _) = planetDhruvaAndCycle(planet, n);
    if (cycles >= c.ncycle) {
      final rows = rowsByCycle[c.ncycle]!;
      final base = _correctedRow(planet, rows.last, dh);
      final prev = _correctedRow(planet, rows[rows.length - 2], dh);
      final dm = _wrapDiff(prev, base) / (rows.last.day - rows[rows.length - 2].day);
      final past = day + (cycles - c.ncycle) * c.cycle;
      return (_posMod(base + dm * past + dh, arc360), dm);
    }
    final cyc = cycles + 1;
    final rows = rowsByCycle[cyc]!;
    _PlanetRow? lo;
    var loIdx = -1;
    for (var i = 0; i < rows.length; i++) {
      if (rows[i].day <= day) {
        lo = rows[i];
        loIdx = i;
      } else {
        break;
      }
    }
    double loDay;
    double loVal;
    _PlanetRow hi;
    if (lo == null) {
      loDay = 0.0;
      if (cyc == 1) {
        final last = rowsByCycle[c.ncycle]!.last;
        loVal = c.apogee * 60.0 +
            ((planet == 'venus' && dh < 0 && last.samNeg != null) ? last.samNeg! : last.sam) * dh / 60.0;
      } else {
        loVal = _correctedRow(planet, rowsByCycle[cyc - 1]!.last, dh);
      }
      hi = rows.first;
    } else {
      loDay = lo.day.toDouble();
      loVal = _correctedRow(planet, lo, dh);
      hi = rows[loIdx + 1];
    }
    final hiVal = _correctedRow(planet, hi, dh);
    final dm = _wrapDiff(loVal, hiVal) / (hi.day - loDay);
    final trueLon = loVal + dm * (day - loDay) + dh;
    return (_posMod(trueLon, arc360), dm);
  }

  (double, double) state(int planet, double n) {
    switch (planet) {
      case 0:
        return sunState(n);
      case 1:
        return moonState(n);
      case 7:
        return _rahuState(n);
      case 8:
        final r = _rahuState(n);
        return (_posMod(r.$1 + arc360 / 2, arc360), r.$2);
      default:
        return _planetState(starPlanets[planet - 2], n);
    }
  }

  /// Nirayana longitude in degrees [0, 360) of body [planet] (0 Sun .. 8 Ketu)
  /// at UT Julian day [jdUtc]. Between two Kali day-ends the daily motion is
  /// interpolated linearly (II.19b); the Sun uses its continuous Bhupajna rule.
  double siderealLongitude(int planet, double jdUtc) {
    final k = kaliDaysFromJdUtc(jdUtc);
    if (planet == 0) return sunState(k).$1 / 60.0;
    final n = k.floor();
    final f = k - n;
    final a0 = state(planet, n.toDouble()).$1;
    if (f == 0.0) return a0 / 60.0;
    final a1 = state(planet, (n + 1).toDouble()).$1;
    return _posMod(a0 + _wrapDiff(a0, a1) * f, arc360) / 60.0;
  }

  // ------------------------------------------------------------ ayanamsa / lagna / sunrise
  /// Vakya precession of the equinoxes (III.1).
  static double bookPrecession(double kaliYears) {
    final p = ((kaliYears - 3600.0) - (kaliYears - 3600.0) / 121.0) / 60.0;
    return p > 24.0 ? 48.0 - p : p;
  }

  double risingAyanamsaUtc(double jdUtc) => bookPrecession(kaliYearOf(kaliDaysFromJdUtc(jdUtc)).toDouble());

  double ayanamsaAtJdUtc(double jdUtc) => risingAyanamsaUtc(jdUtc);

  static double equinoctialShadow(double latitudeDeg) => gnomon * math.tan(latitudeDeg * math.pi / 180.0);

  static double caraVinadis(double sayanaSunDeg, double shadow) {
    final lon = _posMod(sayanaSunDeg, 360.0);
    final sign = lon < 180.0 ? -1.0 : 1.0;
    double bhuja;
    if (lon < 90.0) {
      bhuja = lon;
    } else if (lon < 180.0) {
      bhuja = 180.0 - lon;
    } else if (lon < 270.0) {
      bhuja = lon - 180.0;
    } else {
      bhuja = 360.0 - lon;
    }
    var total = 0.0;
    for (var i = 0; i < 3; i++) {
      final part = (bhuja - 30.0 * i).clamp(0.0, 30.0);
      total += caraPerShadow[i] * shadow * part / 30.0;
    }
    return sign * total;
  }

  static List<double> rasimanaFromCaraIntervals(double c1, double c2, double c3) {
    final h1 = 0.5 * c1, h2 = 0.5 * c2, h3 = 0.5 * c3;
    const b = rasimanaBase;
    return [
      b[0] - h1, b[1] - h2, b[2] - h3, b[2] + h3, b[1] + h2, b[0] + h1,
      b[0] + h1, b[1] + h2, b[2] + h3, b[2] - h3, b[1] - h2, b[0] - h1,
    ];
  }

  static List<double> rasimanaVinadis(double shadow) =>
      rasimanaFromCaraIntervals(caraPerShadow[0] * shadow, caraPerShadow[1] * shadow, caraPerShadow[2] * shadow);

  static double lagnaSayana(double sayanaSunDeg, double elapsedVinadis, List<double> rasimana) {
    final sun = _posMod(sayanaSunDeg, 360.0);
    var r = (sun / 30.0).floor();
    final rem = sun - 30.0 * r;
    final tFinish = (30.0 - rem) * rasimana[r] / 30.0;
    if (elapsedVinadis <= tFinish) {
      return _posMod(sun + elapsedVinadis * 30.0 / rasimana[r], 360.0);
    }
    var t = elapsedVinadis - tFinish;
    r = (r + 1) % 12;
    for (var i = 0; i < 24; i++) {
      if (t <= rasimana[r]) break;
      t -= rasimana[r];
      r = (r + 1) % 12;
    }
    return _posMod(30.0 * r + t * 30.0 / rasimana[r], 360.0);
  }

  static double _bhujantaraVinadis(double sunLongitudeDeg) {
    final x = _posMod(sunLongitudeDeg, 360.0) / 30.0;
    final i = x.floor();
    final frac = x - i;
    final prevEnd = bhujantara[(i - 1 + 12) % 12];
    final thisEnd = bhujantara[i % 12];
    return prevEnd + (thisEnd - prevEnd) * frac;
  }

  static double _zoneCorrectionDays(double lon) => (lon - timezone * 15.0) / 15.0 / 24.0;

  (double, double) _meanInstantCaraBhujantara(double jdLmtUtcOffset, double lat, double lon) {
    // jdLmt is local mean time as a Julian day; its UT is jdLmt - lon/360.
    final jdUtc = jdLmtUtcOffset - lon / 360.0;
    final sun = siderealLongitude(0, jdUtc);
    final sayana = _posMod(sun + risingAyanamsaUtc(jdUtc), 360.0);
    final cara = caraVinadis(sayana, equinoctialShadow(lat));
    return (0.5 * cara, _bhujantaraVinadis(sun));
  }

  /// Sunrise as a local civil Julian day (Vakya: 06:00 LMT + half Cara + Bhujantara).
  double sunriseJdLocal(double jdLocalCivil, double lat, double lon) {
    final jdMidnight = (jdLocalCivil - 0.5).floorToDouble() + 0.5;
    final meanRiseLmt = jdMidnight + 0.25;
    final (halfCara, bhuj) = _meanInstantCaraBhujantara(meanRiseLmt, lat, lon);
    final sunriseLmt = meanRiseLmt + (halfCara + bhuj) / 3600.0;
    return sunriseLmt - _zoneCorrectionDays(lon);
  }

  /// Sunset as a local civil Julian day (18:00 LMT − half Cara + Bhujantara).
  double sunsetJdLocal(double jdLocalCivil, double lat, double lon) {
    final jdMidnight = (jdLocalCivil - 0.5).floorToDouble() + 0.5;
    final meanSetLmt = jdMidnight + 0.75;
    final (halfCara, bhuj) = _meanInstantCaraBhujantara(meanSetLmt, lat, lon);
    final sunsetLmt = meanSetLmt + (-halfCara + bhuj) / 3600.0;
    return sunsetLmt - _zoneCorrectionDays(lon);
  }

  /// Nirayana Lagna (degrees) at local civil Julian day [jdLocalCivil] by the
  /// udayamana method (III.10b–16a): Rasimanas walked from the Sayana Sun for
  /// the vinadis elapsed since Vakya sunrise.
  double ascendantLongitude(double jdLocalCivil, double lat, double lon) {
    var sr = sunriseJdLocal(jdLocalCivil, lat, lon);
    if (jdLocalCivil < sr) sr = sunriseJdLocal(jdLocalCivil - 1.0, lat, lon);
    final elapsedVinadis = (jdLocalCivil - sr) * 3600.0;
    final jdUtc = jdLocalCivil - timezone / 24.0;
    final ayan = risingAyanamsaUtc(jdUtc);
    final sun = siderealLongitude(0, jdUtc);
    final rasimana = rasimanaVinadis(equinoctialShadow(lat));
    return _posMod(lagnaSayana(_posMod(sun + ayan, 360.0), elapsedVinadis, rasimana) - ayan, 360.0);
  }
}

int _floorDiv(int a, int b) => (a - (a % b + b) % b) ~/ b;

class _PlanetRow {
  const _PlanetRow(this.day, this.arcMin, this.sam, this.samNeg);
  final int day;
  final double arcMin;
  final double sam;
  final double? samNeg;
}

class _PlanetConst {
  const _PlanetConst({
    required this.sodhyaDays,
    required this.sodhyaDhruva,
    required this.cycle,
    required this.ncycle,
    required this.apogee,
    required this.mandalas,
  });
  final double sodhyaDays;
  final double sodhyaDhruva;
  final int cycle;
  final int ncycle;
  final double apogee;
  final List<(double, double)> mandalas;
}
