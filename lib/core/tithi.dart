import 'dart:math' as math;

import 'package:flutter/services.dart' show AssetBundle;

import 'ephemeris.dart';
import 'names.dart';
import 'vakya.dart';

/// Offset of IST from UTC in milliseconds.
const int istOffsetMs = 19800000;

/// A span of a day given in absolute epoch milliseconds.
class Span {
  const Span(this.name, this.start, this.end);
  final String name;
  final int start;
  final int end;
}

/// Panchanga lookups computed live from the Vakya (Vakyakarana) longitudes,
/// Vakya sunrise/sunset and the Vakya udayamana Lagna.
///
/// Every value is a pure function of the sidereal longitudes in
/// [Ephemeris], so there are no pre-baked tithi/nakshatra rows to go stale:
/// the whole 1900–2150 range works the same way, and the background Kotlin
/// receivers read matching event tables generated from the same longitudes.
class Tithi {
  Tithi._();
  static final Tithi instance = Tithi._();

  static const double tz = 5.5;
  static const int _istOffset = istOffsetMs;
  static const int _minute = 60000;
  static const int _day = 86400000;

  bool loaded = false;

  static const List<String> names = tithiNames;
  static const List<String> signs = rasiNames;
  static const List<String> nakshatras = nakshatraNames;
  static const List<String> months = tamilMonths;

  static const int baseMs = -631152000000; // 1950-01-01T00:00:00Z

  Future<void> load([AssetBundle? bundle]) async {
    if (loaded) return;
    await Ephemeris.instance.load(bundle);
    loaded = true;
  }

  Ephemeris get _eph => Ephemeris.instance;

  double _jd(int ms) => Ephemeris.jdFromMs(ms);

  // ------------------------------------------------------------ longitudes

  /// Nirayana (Vakya) longitude of [planet] at [ms], degrees [0, 360).
  double longitude(String planet, int ms) {
    final i = planetKeys.indexOf(planet);
    if (i < 0) return 0;
    return _eph.longitude(i, _jd(ms));
  }

  double longitudeAt(int planetIndex, int ms) =>
      _eph.longitude(planetIndex, _jd(ms));

  double get sun => 0;
  double get moon => 1;

  int signOf(double longitude) => (longitude / 30.0).floor() % 12;

  int nakshatraOf(double longitude) => (longitude / (360.0 / 27.0)).floor() % 27;

  int padaOf(double longitude) {
    final within = longitude % (360.0 / 27.0);
    return ((within / (360.0 / 108.0)).floor() + 1).clamp(1, 4);
  }

  // -------------------------------------------------------------- panchanga

  /// Elongation of the Moon from the Sun, degrees [0, 360).
  double elongationAt(int ms) {
    final e = (longitudeAt(1, ms) - longitudeAt(0, ms)) % 360.0;
    return (e + 360.0) % 360.0;
  }

  /// Tithi number 1..30 (Sukla 1..15, Krsna 16..30).
  int tithiAt(int ms) {
    final t = (elongationAt(ms) / 12.0).floor() + 1;
    return t > 30 ? 30 : (t < 1 ? 1 : t);
  }

  /// Nakshatra index 0..26.
  int nakshatraAt(int ms) => nakshatraOf(longitudeAt(1, ms));

  int nakshatraPadaAt(int ms) => padaOf(longitudeAt(1, ms));

  /// Yoga index 0..26 (Vishkambha first).
  int yogaAt(int ms) {
    final sum = (longitudeAt(0, ms) + longitudeAt(1, ms)) % 360.0;
    return ((sum + 360.0) % 360.0 / (360.0 / 27.0)).floor() % 27;
  }

  /// Karana number 1..60 (1 = Kimstughna, 2..57 movable cycle, 58..60 fixed).
  int karanaAt(int ms) => (elongationAt(ms) / 6.0).floor() + 1;

  /// Moon sign index 0..11.
  int moonSignAt(int ms) => signOf(longitudeAt(1, ms));

  /// Tamil solar month index 0..11 (Chithirai = 0: Sun in Mesham).
  int monthAt(int ms) => signOf(longitudeAt(0, ms));

  /// Sign index of [planet] ('sun', 'moon', ... 'ketu').
  int grahaSignAt(String planet, int ms) => signOf(longitude(planet, ms));

  /// True when the planet is moving retrograde (negative sidereal speed).
  bool retrogradeNow(String planet, int ms) {
    final i = planetKeys.indexOf(planet);
    if (i < 0 || i == 0 || i == 1) return false;
    final before = longitudeAt(i, ms - 3600000);
    final after = longitudeAt(i, ms + 3600000);
    var d = (after - before) % 360.0;
    if (d > 180) d -= 360;
    if (d < -180) d += 360;
    return d < 0;
  }

  // ------------------------------------------------------------- boundary search

  int _firstTrue(int lo, int hi, bool Function(int) pred) {
    // pred(lo) == false, pred(hi) == true; returns first ms where pred is true.
    while (hi - lo > 500) {
      final mid = (lo + hi) >> 1;
      if (pred(mid)) {
        hi = mid;
      } else {
        lo = mid;
      }
    }
    return hi;
  }

  int _forwardBoundary(int from, int maxSpanMs, int stepMs, bool Function(int) same) {
    var lo = from;
    var hi = from + stepMs;
    while (same(hi)) {
      lo = hi;
      hi += stepMs;
      if (hi - from > maxSpanMs) return hi;
    }
    return _firstTrue(lo, hi, (t) => !same(t));
  }

  int _backwardBoundary(int from, int maxSpanMs, int stepMs, bool Function(int) same) {
    var hi = from;
    var lo = from - stepMs;
    while (same(lo)) {
      hi = lo;
      lo -= stepMs;
      if (from - lo > maxSpanMs) return lo;
    }
    return _firstTrue(lo, hi, same);
  }

  /// `[tithiNumber, startMs, endMs]`.
  List<int> at(int ms) {
    final n = tithiAt(ms);
    bool same(int t) => tithiAt(t) == n;
    final end = _forwardBoundary(ms, 3 * _day, 30 * _minute, same);
    final start = _backwardBoundary(ms, 3 * _day, 30 * _minute, same);
    return [n, start, end];
  }

  /// `[startMs, endMs]` of the nakshatra running at [ms].
  List<int> nakshatraSpanFor(int ms) {
    final n = nakshatraAt(ms);
    bool same(int t) => nakshatraAt(t) == n;
    final end = _forwardBoundary(ms, 3 * _day, 30 * _minute, same);
    final start = _backwardBoundary(ms, 3 * _day, 30 * _minute, same);
    return [start, end];
  }

  /// `[startMs, endMs]` of the tithi running at [ms].
  List<int> tithiSpanFor(int ms) => [at(ms)[1], at(ms)[2]];

  /// `[startMs, endMs]` of the solar month running at [ms].
  List<int> monthSpanFor(int ms) {
    final m = monthAt(ms);
    bool same(int t) => monthAt(t) == m;
    final end = _forwardBoundary(ms, 33 * _day, 6 * 3600000, same);
    final start = _backwardBoundary(ms, 33 * _day, 6 * 3600000, same);
    return [start, end];
  }

  /// Start (epoch ms) of the solar month that contains [ms].
  int monthStartFor(int ms) => monthSpanFor(ms)[0];

  /// Next sign change of [planet] at or after [fromMs]: `(newSign, ms)`.
  (int, int)? nextTransit(String planet, int fromMs) {
    final i = planetKeys.indexOf(planet);
    if (i < 0) return null;
    final cur = signOf(longitudeAt(i, fromMs));
    final step = i == 1 ? 30 * _minute : 6 * 3600000;
    var lo = fromMs;
    var hi = fromMs + step;
    var guard = 0;
    while (signOf(longitudeAt(i, hi)) == cur && guard < 8000) {
      lo = hi;
      hi += step;
      guard++;
    }
    if (guard >= 8000) return null;
    final idx = _firstTrue(lo, hi, (t) => signOf(longitudeAt(i, t)) != cur);
    return (signOf(longitudeAt(i, idx)), idx);
  }

  /// Moon-sign windows for [sign] at or after [fromMs], up to [count].
  List<(int, int)> transitWindows(int sign, int fromMs, int count) {
    final out = <(int, int)>[];
    var t = fromMs;
    var guard = 0;
    while (out.length < count && guard < 30) {
      guard++;
      final s = moonSignAt(t);
      if (s == sign) {
        bool same(int x) => moonSignAt(x) == sign;
        final end = _forwardBoundary(t, 4 * _day, 30 * _minute, same);
        final start = _backwardBoundary(t, 4 * _day, 30 * _minute, same);
        out.add((start, end));
        t = end + _minute;
      } else {
        bool same(int x) => moonSignAt(x) == s;
        t = _forwardBoundary(t, 4 * _day, 30 * _minute, same) + _minute;
      }
    }
    return out;
  }

  // ---------------------------------------------------------------- labels

  String bareName(int n) => tithiName(n);

  String label(int n) =>
      (n <= 15 ? 'Sukla (valarpirai) ' : 'Krsna (theipirai) ') + bareName(n);

  String scriptName(int n) => tithiScript(n);

  /// Moon illumination 0..1 and whether it is waning, from the elongation.
  (double, bool) moonPhaseAt(int ms) {
    final e = elongationAt(ms) * math.pi / 180.0;
    return ((1.0 - math.cos(e)) / 2.0, elongationAt(ms) > 180.0);
  }

  /// Fraction of the current tithi already elapsed (0..1).
  double tithiProgressAt(int ms) {
    final sp = at(ms);
    final len = sp[2] - sp[1];
    if (len <= 0) return 0;
    return ((ms - sp[1]) / len).clamp(0.0, 1.0);
  }

  // ---------------------------------------------------------------- sun
  // Vakya sunrise/sunset: 06:00 / 18:00 local mean time ± half Cara + Bhujantara
  // (Vakyakarana III.6-9, I.14b-16a), fixed to IST civil time.

  int sunriseFor(int ms, double lat, double lon) {
    final jdLocal = VakyaModel.localCivilJdFromMs(ms);
    final rise = VakyaModel.instance.sunriseJdLocal(jdLocal, lat, lon);
    return VakyaModel.msFromLocalCivilJd(rise);
  }

  int sunsetFor(int ms, double lat, double lon) {
    final jdLocal = VakyaModel.localCivilJdFromMs(ms);
    final set = VakyaModel.instance.sunsetJdLocal(jdLocal, lat, lon);
    return VakyaModel.msFromLocalCivilJd(set);
  }

  static int utcMs(int y, int m, int d, int hh, int mm) =>
      DateTime.utc(y, m, d, hh, mm).millisecondsSinceEpoch;

  /// Wall-clock time in IST as a UTC [DateTime] (fields read as Indian time).
  static DateTime local(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms + _istOffset, isUtc: true);

  static DateTime localDt(int ms) => local(ms);

  static int dayStartOf(int ms) {
    final c = local(ms);
    return utcMs(c.year, c.month, c.day, 0, 0) - _istOffset;
  }

  static int noonFor(int ms) {
    final c = local(ms);
    return utcMs(c.year, c.month, c.day, 12, 0) - _istOffset;
  }

  int tithiAtSunsetFor(int ms, double lat, double lon) => at(sunsetFor(ms, lat, lon))[0];

  int tithiAtSunriseToday(double lat, double lon, int nowMs) =>
      at(sunriseFor(nowMs, lat, lon))[0];

  int tithiAtSunsetToday(double lat, double lon, int nowMs) =>
      at(sunsetFor(nowMs, lat, lon))[0];
}
