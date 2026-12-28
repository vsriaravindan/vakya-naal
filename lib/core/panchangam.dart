import 'tithi.dart';

/// Kalam, Gowri panchangam and daily muhurta arithmetic.
class Panchangam {
  Panchangam._();
  static final Panchangam instance = Panchangam._();

  static const List<int> rahu = [8, 2, 7, 5, 6, 4, 3];
  static const List<int> yama = [5, 4, 3, 2, 1, 7, 6];
  static const List<int> kuli = [7, 6, 5, 4, 3, 2, 1];

  static const List<List<String>> gowriRows = [
    ['Uthi', 'Amirtham', 'Rogam', 'Labam', 'Dhanam', 'Sugam', 'Soram', 'Visham', 'Dhanam', 'Sugam', 'Soram', 'Visham', 'Uthi', 'Amirtham', 'Rogam', 'Labam'],
    ['Amirtham', 'Visham', 'Rogam', 'Labam', 'Dhanam', 'Sugam', 'Soram', 'Uthi', 'Sugam', 'Soram', 'Uthi', 'Amirtham', 'Visham', 'Rogam', 'Labam', 'Dhanam'],
    ['Rogam', 'Labam', 'Dhanam', 'Sugam', 'Soram', 'Uthi', 'Visham', 'Amirtham', 'Soram', 'Uthi', 'Visham', 'Amirtham', 'Rogam', 'Labam', 'Dhanam', 'Sugam'],
    ['Labam', 'Dhanam', 'Sugam', 'Soram', 'Visham', 'Uthi', 'Amirtham', 'Rogam', 'Uthi', 'Amirtham', 'Rogam', 'Labam', 'Dhanam', 'Sugam', 'Soram', 'Visham'],
    ['Dhanam', 'Sugam', 'Soram', 'Uthi', 'Amirtham', 'Visham', 'Rogam', 'Labam', 'Amirtham', 'Visham', 'Rogam', 'Labam', 'Dhanam', 'Sugam', 'Soram', 'Uthi'],
    ['Sugam', 'Soram', 'Uthi', 'Visham', 'Amirtham', 'Rogam', 'Labam', 'Dhanam', 'Rogam', 'Labam', 'Dhanam', 'Sugam', 'Soram', 'Uthi', 'Visham', 'Amirtham'],
    ['Soram', 'Uthi', 'Visham', 'Amirtham', 'Rogam', 'Labam', 'Dhanam', 'Sugam', 'Labam', 'Dhanam', 'Sugam', 'Soram', 'Uthi', 'Visham', 'Amirtham', 'Rogam'],
  ];

  static const Set<String> auspicious = {'Amirtham', 'Uthi', 'Labam', 'Dhanam', 'Sugam'};

  /// Sunday = 0 … Saturday = 6.
  int weekdayIndex(int ms) => Tithi.local(ms).weekday % 7;

  Span _octant(int sunrise, int sunset, int oneBased) {
    final len = (sunset - sunrise) / 8.0;
    final start = sunrise + ((oneBased - 1) * len).truncate();
    return Span('', start, start + len.truncate());
  }

  (Span, Span, Span) kalam(int ms, int sunrise, int sunset) {
    final d = weekdayIndex(ms);
    final r = _octant(sunrise, sunset, rahu[d]);
    final y = _octant(sunrise, sunset, yama[d]);
    final k = _octant(sunrise, sunset, kuli[d]);
    return (
      Span('Rahu kalam', r.start, r.end),
      Span('Yamagandam', y.start, y.end),
      Span('Kuligai', k.start, k.end),
    );
  }

  /// Abhijit muhurta: the 8th of the 15 equal daytime muhurtas — local solar
  /// noon ± dayLength/30 (24 minutes either side at a 12-hour day, less when
  /// the day is shorter). Traditional rule: not observed on Wednesdays.
  Span abhijit(int sunrise, int sunset) {
    final noon = (sunrise + sunset) ~/ 2;
    final half = (sunset - sunrise) ~/ 30;
    return Span('Abhijit', noon - half, noon + half);
  }

  /// Brahma muhurta: the last two of the 15 equal night muhurtas before
  /// sunrise, where the night runs from the previous sunset to sunrise.
  Span brahmaMuhurta(int sunrise, int prevSunset) {
    var night = sunrise - prevSunset;
    if (night <= 0) night = 12 * 3600000;
    final muhurta = night ~/ 15;
    return Span('Brahma muhurta', sunrise - 2 * muhurta, sunrise - muhurta);
  }

  bool isAuspicious(String name) => auspicious.contains(name);

  List<Span> gowri(int ms, int sunrise, int sunset, int nextSunrise) {
    final row = gowriRows[weekdayIndex(ms)];
    final out = <Span>[];
    final dayLen = (sunset - sunrise) / 8.0;
    for (var i = 0; i < 8; i++) {
      final s = sunrise + (i * dayLen).truncate();
      out.add(Span(row[i], s, s + dayLen.truncate()));
    }
    final nightLen = (nextSunrise - sunset) / 8.0;
    for (var i = 0; i < 8; i++) {
      final s = sunset + (i * nightLen).truncate();
      out.add(Span(row[i + 8], s, s + nightLen.truncate()));
    }
    return out;
  }

  /// Auspicious day windows: good Gowri periods, Abhijit and Brahma muhurta,
  /// with Rahu kalam, Yamagandam and Kuligai cut out and overlaps merged.
  List<Span> goodWindows(int ms, int sunrise, int sunset, int nextSunrise, int prevSunset) {
    final good = <Span>[];
    final bad = <Span>[];
    final g = gowri(ms, sunrise, sunset, nextSunrise);
    for (var i = 0; i < 8; i++) {
      if (isAuspicious(g[i].name)) good.add(g[i]);
    }
    // Abhijit is not observed on Wednesdays.
    if (weekdayIndex(ms) != 3) good.add(abhijit(sunrise, sunset));
    good.add(brahmaMuhurta(sunrise, prevSunset));
    final (r, y, k) = kalam(ms, sunrise, sunset);
    bad.addAll([r, y, k]);

    var pieces = <Span>[...good];
    for (final b in bad) {
      final next = <Span>[];
      for (final p in pieces) {
        if (b.end <= p.start || b.start >= p.end) {
          next.add(p);
          continue;
        }
        if (b.start > p.start) {
          next.add(Span(p.name, p.start, b.start));
        }
        if (b.end < p.end) {
          next.add(Span(p.name, b.end, p.end));
        }
      }
      pieces = next;
    }
    pieces = pieces.where((s) => s.end - s.start >= 5 * 60000).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    // Merge overlapping / touching pieces.
    final merged = <Span>[];
    for (final s in pieces) {
      if (merged.isNotEmpty && s.start <= merged.last.end) {
        final last = merged.removeLast();
        final name = last.name == s.name ? last.name : '${last.name} · ${s.name}';
        merged.add(Span(name, last.start, s.end > last.end ? s.end : last.end));
      } else {
        merged.add(s);
      }
    }
    return merged;
  }
}
