import 'l10n.dart';
import 'panchangam.dart';
import 'tithi.dart';

/// A purpose for the rule-based muhurta day finder.
class MuhurtaPurpose {
  const MuhurtaPurpose({
    required this.key,
    required this.name,
    required this.rule,
  });

  final String key;
  final String name;
  final MuhurtaRule rule;
}

class MuhurtaRule {
  const MuhurtaRule({
    required this.weekdays,
    required this.nakshatras,
    this.avoidTithis = const {4, 9, 14, 30},
  });

  /// DateTime weekday numbers: 1 Monday .. 7 Sunday.
  final Set<int> weekdays;

  /// Nakshatra indices (0 = Ashwini .. 26 = Revati).
  final Set<int> nakshatras;
  final Set<int> avoidTithis;
}

const List<MuhurtaPurpose> kMuhurtaPurposes = [
  MuhurtaPurpose(
    key: 'wedding',
    name: 'Wedding',
    rule: MuhurtaRule(
      weekdays: {1, 3, 4, 5},
      nakshatras: {3, 4, 9, 11, 12, 16, 18, 20, 21, 26},
    ),
  ),
  MuhurtaPurpose(
    key: 'gruhapravesam',
    name: 'Housewarming',
    rule: MuhurtaRule(
      weekdays: {1, 3, 4, 5, 7},
      nakshatras: {3, 4, 9, 11, 12, 16, 18, 20, 22, 23, 26},
    ),
  ),
  MuhurtaPurpose(
    key: 'vehicle',
    name: 'Vehicle purchase',
    rule: MuhurtaRule(
      weekdays: {1, 3, 4, 5, 7},
      nakshatras: {0, 2, 3, 4, 6, 7, 12, 16, 18, 26},
    ),
  ),
  MuhurtaPurpose(
    key: 'naming',
    name: 'Naming ceremony',
    rule: MuhurtaRule(
      weekdays: {1, 3, 4, 5},
      nakshatras: {3, 4, 6, 7, 11, 12, 16, 18, 26},
    ),
  ),
  MuhurtaPurpose(
    key: 'upanayanam',
    name: 'Upanayanam',
    rule: MuhurtaRule(
      weekdays: {1, 3, 4, 5, 7},
      nakshatras: {3, 6, 7, 11, 12, 16, 18, 20, 22, 26},
    ),
  ),
  MuhurtaPurpose(
    key: 'business',
    name: 'Business opening',
    rule: MuhurtaRule(
      weekdays: {1, 3, 4, 5},
      nakshatras: {0, 6, 7, 11, 12, 16, 18, 20, 26},
    ),
  ),
  MuhurtaPurpose(
    key: 'travel',
    name: 'Travel',
    rule: MuhurtaRule(
      weekdays: {1, 3, 4, 5},
      nakshatras: {0, 4, 6, 7, 11, 12, 16, 18, 20, 26},
      avoidTithis: {4, 9, 14, 23, 29, 30},
    ),
  ),
];

class MuhurtaDay {
  const MuhurtaDay({
    required this.ms,
    required this.weekday,
    required this.tithi,
    required this.nakshatra,
    required this.goodStart,
    required this.goodEnd,
    required this.goodMinutes,
    required this.score,
  });

  final int ms;
  final int weekday;
  final int tithi;
  final int nakshatra;
  final int goodStart;
  final int goodEnd;
  final int goodMinutes;
  final int score;
}

MuhurtaPurpose muhurtaPurpose(String key) =>
    kMuhurtaPurposes.firstWhere((p) => p.key == key, orElse: () => kMuhurtaPurposes.first);

/// Scans [days] civil days from [fromMs] for days matching [purpose].
List<MuhurtaDay> findMuhurtaDays({
  required int fromMs,
  required int days,
  required MuhurtaPurpose purpose,
  required double lat,
  required double lon,
}) {
  final t = Tithi.instance;
  final pn = Panchangam.instance;
  final out = <MuhurtaDay>[];
  final start = Tithi.dayStartOf(fromMs);
  for (var d = 0; d < days; d++) {
    final ms = start + d * 86400000;
    final local = Tithi.local(ms);
    if (!purpose.rule.weekdays.contains(local.weekday)) continue;
    final sunrise = t.sunriseFor(ms, lat, lon);
    final sunset = t.sunsetFor(ms, lat, lon);
    final nextSunrise = t.sunriseFor(sunset + 12 * 3600000, lat, lon);
    final prevSunset = t.sunsetFor(sunrise - 86400000, lat, lon);
    final tithi = t.at(sunrise)[0];
    // Rikta tithis (4, 9, 14 and 19, 24, 29 in both pakshas), Ashtami
    // (8 and 23), Amavasya (30) and any purpose-specific avoid list.
    const rikta = {4, 9, 14, 19, 24, 29};
    if (purpose.rule.avoidTithis.contains(tithi) || rikta.contains(tithi) || tithi == 8 || tithi == 23 || tithi == 30) {
      continue;
    }
    final nak = t.nakshatraAt(sunrise);
    if (!purpose.rule.nakshatras.contains(nak)) continue;
    final good = pn.goodWindows(ms, sunrise, sunset, nextSunrise, prevSunset);
    if (good.isEmpty) continue;
    var total = 0;
    for (final s in good) {
      total += (s.end - s.start) ~/ 60000;
    }
    if (total < 24) continue;
    var score = 3;
    if (total >= 90) score++;
    if (tithi >= 2 && tithi <= 13 && tithi != 8 && tithi != 9 && tithi != 4 && tithi != 14) score++;
    score = score.clamp(1, 5);
    out.add(MuhurtaDay(
      ms: ms,
      weekday: local.weekday,
      tithi: tithi,
      nakshatra: nak,
      goodStart: good.first.start,
      goodEnd: good.first.end,
      goodMinutes: total,
      score: score,
    ));
  }
  return out;
}

String muhurtaPurposeName(MuhurtaPurpose p) => tr(p.name);
