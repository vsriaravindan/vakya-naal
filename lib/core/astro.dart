import 'dasha.dart';
import 'formats.dart';
import 'jyotisha.dart';
import 'names.dart';
import 'models.dart';
import 'tithi.dart';

class Guidance {
  const Guidance(this.today, this.period, this.transits);
  final List<String> today;
  final List<String> period;
  final List<String> transits;
}

String _dMonCommaHm(int ms) {
  final c = ist(ms);
  return '${c.day} ${gregMonthsShort[c.month - 1]}, ${two(c.hour)}:${two(c.minute)}';
}

Guidance guidanceNarrative({
  required int natal,
  required int natalNak,
  required int birthMs,
  required int nowMs,
  required double lat,
  required double lon,
  required int basisMomentMs,
}) {
  final t = Tithi.instance;
  final today = <String>[];
  final period = <String>[];
  final transits = <String>[];

  final d = birthMs > 0 ? Dasha.instance.current(birthMs, natalNak, nowMs) : null;
  if (d != null) {
    period.add('You are in ${d.maha} mahadasha with ${d.antar} antardasha underneath it, until ${dateDMonY(d.antarEnd)}. ${dashaGloss(d.maha)}');
  }
  if (birthMs > 0 && natal >= 0) {
    final reading = GocharaReading.forRasi(natal, nowMs);
    today.add('Gochara is ${reading.headline.toLowerCase()} for your rasi today (${reading.stars}/5). ${reading.summary}');
  }

  for (final p in const [('saturn', 'Sani'), ('jupiter', 'Guru')]) {
    final sign = t.grahaSignAt(p.$1, nowMs);
    final house = (((sign - natal) + 12) % 12) + 1;
    final nt = t.nextTransit(p.$1, nowMs);
    if (nt != null && house >= 1 && house < 13) {
      final retro = t.retrogradeNow(p.$1, nowMs)
          ? ', and it is retrograde - that is a reopening, not a beginning'
          : '';
      transits.add('${p.$2} is in ${Tithi.signs[sign]}, the ${ordinal(house)} from your Chandra, until ${dateDMonY(nt.$2)}, the house of ${houseGloss[house - 1]}$retro.');
    }
  }

  if (birthMs > 0 && natal >= 0) {
    final ss = sadeSatiAt(nowMs, natal);
    if (ss.active) {
      transits.add('${ss.label}: Sani is in ${rasiNames[ss.saturnSign]}, the ${ordinal(ss.house)} from your Chandra.');
    }
  }

  final rahu = t.nextTransit('rahu', nowMs);
  if (rahu != null) {
    final daysAway = (rahu.$2 - nowMs) ~/ 86400000;
    if (daysAway >= 0 && daysAway < 151) {
      transits.add('Rahu changes sign on ${dateDMonY(rahu.$2)}, moving into ${Tithi.signs[rahu.$1]} - $daysAway days away.');
    }
  }

  final moon = t.moonSignAt(basisMomentMs);
  final todayNak = t.nakshatraAt(basisMomentMs);
  final taraNum = (((todayNak - natalNak) + 27) % 27) + 1;
  const taraNames = ['Janma', 'Sampat', 'Vipat', 'Kshema', 'Pratyari', 'Sadhaka', 'Vadha', 'Mitra', 'Atimitra'];
  final tara = taraNames[(taraNum - 1) % 9];
  final steady = const {'Sampat', 'Kshema', 'Sadhaka', 'Mitra', 'Atimitra'}.contains(tara);
  today.add('The Moon is in ${Tithi.signs[moon]}, the ${ordinal((((moon - natal) + 12) % 12) + 1)} from your Chandra, and tara bala is $tara - ${steady ? 'a steady day for anything that needs a beginning.' : 'one of the three to keep quiet; postpone what can wait.'}');
  final eighth = (natal + 7) % 12;
  final windows = t.transitWindows(eighth, nowMs, 1);
  if (todayNak == natalNak) {
    today.add('It is your janma star day - ${Tithi.nakshatras[natalNak]}.');
  } else if (windows.isNotEmpty) {
    final w = windows.first;
    final live = nowMs <= w.$2 && w.$1 <= nowMs;
    today.add('${live ? 'You are inside the Chandra Ashtamam now' : 'The next Chandra Ashtamam runs'} ${_dMonCommaHm(w.$1)} to ${_dMonCommaHm(w.$2)} - the Moon through your 8th, worth keeping quiet.');
  }
  return Guidance(today, period, transits);
}

/// Sunrise of the janma nakshatra day in the birth month of [year].
int? starBirthdayDate(int birthMs, int nak, int year, double lat, double lon) {
  final t = Tithi.instance;
  final sign = t.monthAt(birthMs);
  var start = -1;
  var probe = Tithi.utcMs(year, 1, 1, 0, 0);
  final limit = Tithi.utcMs(year + 1, 1, 1, 0, 0);
  var p2 = -1;
  while (probe < limit) {
    if (t.monthAt(probe) == sign) {
      start = probe;
      p2 = probe + 86400000;
      while (p2 < limit && t.monthAt(p2) == sign) {
        p2 += 86400000;
      }
      break;
    }
    probe += 86400000;
  }
  if (start < 0) return null;
  var cur = start;
  while (cur < p2) {
    final sunrise = t.sunriseFor(cur, lat, lon);
    if (t.nakshatraAt(sunrise) == nak) return sunrise;
    cur += 86400000;
  }
  return null;
}

/// `(sunrise of the day, days away)` for the next janma nakshatra day.
(int, int)? nextStarBirthday(int birthMs, int nak, int nowMs, int currentYear, double lat, double lon) {
  final last = currentYear + 1;
  for (var y = currentYear; y <= last; y++) {
    final d = starBirthdayDate(birthMs, nak, y, lat, lon);
    if (d != null && d >= nowMs - 86400000) {
      return (d, ((d - nowMs) / 8.64e7).toInt());
    }
  }
  return null;
}

/// `(day, days away)` for the next monthly star day when there is no birth date.
(int, int)? nextMonthlyStarDay(int nak, int nowMs, double lat, double lon) {
  final t = Tithi.instance;
  for (var d = 0; d < 36; d++) {
    final ms = nowMs + d * 86400000;
    if (t.nakshatraAt(t.sunriseFor(ms, lat, lon)) == nak) return (ms, d);
  }
  return null;
}

class _ShraddhaDay {
  _ShraddhaDay(this.sunrise, this.tithiSunrise, this.tithiAparahna);
  final int sunrise;
  final int tithiSunrise;
  final int tithiAparahna;
}

/// Shraddha date in [year] for a passing at [deathMs]: `(ms, explanation)`.
(int, String)? shraddhaDate(int deathMs, int year, double lat, double lon) {
  final t = Tithi.instance;
  final dn = t.at(deathMs)[0];
  final sign = t.monthAt(deathMs);
  var startMs = -1;
  var probe = Tithi.utcMs(year, 1, 1, 0, 0);
  final stop = Tithi.utcMs(year + 1, 1, 1, 0, 0);
  while (probe < stop) {
    if (t.monthAt(probe) == sign) {
      startMs = probe;
      probe = probe + 86400000;
      while (probe < stop && t.monthAt(probe) == sign) {
        probe += 86400000;
      }
      break;
    }
    probe += 86400000;
  }
  if (startMs < 0) return null;

  final days = <_ShraddhaDay>[];
  var cur = startMs;
  while (cur < probe) {
    final sunrise = t.sunriseFor(cur, lat, lon);
    final sunset = t.sunsetFor(cur, lat, lon);
    final aparahna = sunrise + ((sunset - sunrise) * 0.6).truncate();
    days.add(_ShraddhaDay(sunrise, t.at(sunrise)[0], t.at(aparahna)[0]));
    cur += 86400000;
  }

  final matches = days.where((d) => d.tithiSunrise == dn).toList();
  if (matches.length == 1) {
    return (matches[0].sunrise, 'The tithi prevails at sunrise on exactly one day.');
  }
  if (matches.length > 1) {
    final ap = matches.where((d) => d.tithiAparahna == dn).toList();
    final pick = ap.isNotEmpty ? ap[0] : matches[0];
    return (
      pick.sunrise,
      'The tithi spans two sunrises (vriddhi); ${ap.isNotEmpty ? 'it prevails at aparahna on the first, so that day is taken.' : 'it does not prevail at aparahna on either, so the first is taken.'}',
    );
  }
  final ap = days.where((d) => d.tithiAparahna == dn).toList();
  if (ap.isNotEmpty) {
    return (
      ap[0].sunrise,
      'Kshaya: the tithi does not survive sunrise, but prevails at aparahna, so that day is taken.',
    );
  }
  var idx = -1;
  final next = (dn % 30) + 1;
  for (var i = 0; i < days.length; i++) {
    if (days[i].tithiSunrise == next) {
      idx = i;
      break;
    }
  }
  final pick = idx > 0 ? days[idx - 1] : days[0];
  return (
    pick.sunrise,
    "Kshaya tithi: it is lost this month. The classical fallback takes the day before the following tithi - check against your family's practice.",
  );
}

/// `(shraddha ms, days away)` for the next occurrence on or after today.
(int, int)? nextOccurrence(int deathMs, int nowMs, int currentYear, double lat, double lon) {
  final last = currentYear + 1;
  for (var y = currentYear; y <= last; y++) {
    final d = shraddhaDate(deathMs, y, lat, lon);
    if (d == null || d.$1 < nowMs - 86400000) continue;
    return (d.$1, ((d.$1 - nowMs) / 8.64e7).toInt());
  }
  return null;
}

/// The full text shown by "Shraddha date" for a chosen year.
String shraddhaText(int deathMs, int year, double lat, double lon) {
  final t = Tithi.instance;
  final dn = t.at(deathMs)[0];
  final d = shraddhaDate(deathMs, year, lat, lon);
  if (d == null) return 'Month not found for $year.';
  return '${Tithi.months[t.monthAt(deathMs)]}  -  ${t.label(dn)}\n\nShraddha: ${dateEeeeDMMMMY(d.$1)}\n\n${d.$2}';
}

/// Next enabled observance (by sunset tithi) within the next 46 days.
(String, int, int)? nextObservance(List<Observance> observances, int nowMs, double lat, double lon) {
  final obs = observances.where((o) => o.enabled && o.tithis.isNotEmpty).toList();
  if (obs.isEmpty) return null;
  final t = Tithi.instance;
  for (var d = 0; d < 46; d++) {
    final ms = nowMs + d * 86400000;
    final th = t.tithiAtSunsetFor(ms, lat, lon);
    for (final o in obs) {
      if (o.matches(th)) return (o.name, ms, d);
    }
  }
  return null;
}
