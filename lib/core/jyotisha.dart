import 'ashtakavarga_tables.dart';
import 'dasha.dart';
import 'ephemeris.dart';
import 'names.dart';
import 'tithi.dart';

/// One graha placed at a birth moment.
class PlanetPlacement {
  const PlanetPlacement({
    required this.index,
    required this.key,
    required this.name,
    required this.english,
    required this.script,
    required this.longitude,
    required this.sign,
    required this.degree,
    required this.nakshatra,
    required this.pada,
    required this.retrograde,
    required this.speed,
    required this.dignity,
    required this.house,
  });

  final int index;
  final String key;
  final String name;
  final String english;
  final String script;
  final double longitude;
  final int sign;
  final double degree;
  final int nakshatra;
  final int pada;
  final bool retrograde;
  final double speed;
  final String dignity;
  final int house;

  String get rasi => rasiNames[sign];
  String get rasiScript => rasiTamil[sign];
  String get nakshatraName => nakshatraNames[nakshatra];
  String get degreeText {
    final d = degree.floor();
    var m = ((degree - d) * 60).round();
    var dd = d;
    if (m == 60) {
      dd += 1;
      m = 0;
    }
    return "$dd°${m.toString().padLeft(2, '0')}′";
  }
}

const Map<int, int> _exaltSign = {0: 0, 1: 1, 2: 9, 3: 5, 4: 3, 5: 11, 6: 6};
const Map<int, List<int>> _ownSigns = {
  0: [4],
  1: [3],
  2: [0, 7],
  3: [2, 5],
  4: [8, 11],
  5: [1, 6],
  6: [9, 10],
};

String dignityFor(int planet, int sign) {
  if (planet > 6) return 'Chaya graha';
  if (_exaltSign[planet] == sign) return 'Exalted';
  if (((_exaltSign[planet]! + 6) % 12) == sign) return 'Debilitated';
  if (_ownSigns[planet]!.contains(sign)) return 'Own sign';
  return 'Neutral';
}

/// Navamsa (D9) sign index for a sidereal longitude.
int navamsaSignOf(double longitude) {
  final sign = (longitude / 30.0).floor() % 12;
  final within = longitude - sign * 30.0;
  final n = (within / (30.0 / 9.0)).floor().clamp(0, 8);
  return (sign * 9 + n) % 12;
}

/// Parashari Ashtakavarga: 8 contributor rows (Sun..Saturn, Lagna) x 12 signs
/// and the Sarvashtakavarga sum of the seven planet rows.
class Ashtakavarga {
  const Ashtakavarga(this.bav, this.sav);
  final List<List<int>> bav;
  final List<int> sav;

  factory Ashtakavarga.compute(List<int> contributorSigns) {
    // contributorSigns: [sun, moon, mars, mercury, jupiter, venus, saturn, lagna]
    final bav = List.generate(8, (_) => List<int>.filled(12, 0));
    for (var p = 0; p < 8; p++) {
      final table = kAshtakaBenefic[p]!;
      for (var c = 0; c < 8; c++) {
        final baseSign = contributorSigns[c];
        for (final h in table[c]) {
          final r = (h - 1 + baseSign) % 12;
          bav[p][r] = bav[p][r] + 1;
        }
      }
    }
    final sav = List<int>.filled(12, 0);
    for (var r = 0; r < 12; r++) {
      var sum = 0;
      for (var p = 0; p < 7; p++) {
        sum += bav[p][r];
      }
      sav[r] = sum;
    }
    return Ashtakavarga(bav, sav);
  }
}

/// Full birth chart computed from the birth moment and place.
class BirthChart {
  BirthChart._({
    required this.birthMs,
    required this.lat,
    required this.lon,
    required this.place,
    required this.lagna,
    required this.planets,
    required this.dasha,
    required this.ashtakavarga,
    required this.tithi,
    required this.nakshatra,
    required this.yoga,
    required this.karana,
    required this.tithiName,
    required this.karanaName,
  });

  final int birthMs;
  final double lat;
  final double lon;
  final String place;

  /// Lagna placement (index -1, key 'lagna').
  final PlanetPlacement lagna;
  final List<PlanetPlacement> planets;
  final Vimshottari dasha;
  final Ashtakavarga ashtakavarga;
  final int tithi;
  final int nakshatra;
  final int yoga;
  final int karana;
  final String tithiName;
  final String karanaName;

  factory BirthChart.compute({
    required int birthMs,
    required double lat,
    required double lon,
    String place = '',
  }) {
    final t = Tithi.instance;
    final jd = Ephemeris.jdFromMs(birthMs);
    final ascLon = Ephemeris.instance.ascendant(jd, lat, lon);
    final ascSign = (ascLon / 30.0).floor() % 12;
    final lagna = PlanetPlacement(
      index: -1,
      key: 'lagna',
      name: 'Lagna',
      english: 'Ascendant',
      script: 'லக்னம்',
      longitude: ascLon,
      sign: ascSign,
      degree: ascLon - ascSign * 30.0,
      nakshatra: t.nakshatraOf(ascLon),
      pada: t.padaOf(ascLon),
      retrograde: false,
      speed: 0,
      dignity: '—',
      house: 1,
    );
    final planets = <PlanetPlacement>[];
    for (var i = 0; i < 9; i++) {
      final lonp = t.longitudeAt(i, birthMs);
      final sign = (lonp / 30.0).floor() % 12;
      final before = t.longitudeAt(i, birthMs - 3600000);
      final after = t.longitudeAt(i, birthMs + 3600000);
      var speed = (after - before) % 360.0;
      if (speed > 180) speed -= 360;
      if (speed < -180) speed += 360;
      speed *= 12.0; // per hour to per day
      final retro = (i == 0 || i == 1) ? false : speed < 0;
      planets.add(PlanetPlacement(
        index: i,
        key: planetKeys[i],
        name: planetTamilNames[i],
        english: planetEnglishNames[i],
        script: planetTamilScript[i],
        longitude: lonp,
        sign: sign,
        degree: lonp - sign * 30.0,
        nakshatra: t.nakshatraOf(lonp),
        pada: t.padaOf(lonp),
        retrograde: retro,
        speed: speed,
        dignity: dignityFor(i, sign),
        house: ((sign - ascSign) + 12) % 12 + 1,
      ));
    }
    final moonLon = planets[1].longitude;
    final tree = Vimshottari.fromBirth(birthMs, moonLon);
    final contributors = <int>[
      for (var i = 0; i < 7; i++) planets[i].sign,
      ascSign,
    ];
    final a = Ashtakavarga.compute(contributors);
    final karana = t.karanaAt(birthMs);
    return BirthChart._(
      birthMs: birthMs,
      lat: lat,
      lon: lon,
      place: place,
      lagna: lagna,
      planets: planets,
      dasha: tree,
      ashtakavarga: a,
      tithi: t.tithiAt(birthMs),
      nakshatra: t.nakshatraAt(birthMs),
      yoga: t.yogaAt(birthMs),
      karana: karana,
      tithiName: t.label(t.tithiAt(birthMs)),
      karanaName: karanaNameOf(karana),
    );
  }

  PlanetPlacement? planet(int index) {
    for (final p in planets) {
      if (p.index == index) return p;
    }
    return null;
  }

  int navamsaSignOfPlanet(int index) =>
      index < 0 ? navamsaSignOf(lagna.longitude) : navamsaSignOf(planets[index].longitude);

  /// Whole-sign chart: sign index -> labels placed there (South Indian grid).
  List<List<String>> rasiChart() => _chartLabels((p) => p.sign);
  List<List<String>> navamsaChart() => _chartLabels((p) => navamsaSignOf(p.longitude));

  List<List<String>> _chartLabels(int Function(PlanetPlacement) signOf) {
    final out = List.generate(12, (_) => <String>[]);
    out[signOf(lagna)].add('Lagna');
    for (final p in planets) {
      out[signOf(p)].add(p.name);
    }
    return out;
  }

  /// Kuja (Manglik) placement: Mars in 1, 2, 4, 7, 8 or 12.
  bool manglikFromLagna() => const {1, 2, 4, 7, 8, 12}.contains(planets[2].house);

  bool manglikFromMoon() {
    final h = ((planets[2].sign - planets[1].sign) + 12) % 12 + 1;
    return const {1, 2, 4, 7, 8, 12}.contains(h);
  }

  /// Houses 1..12: which planets sit in each, by sign relative to Lagna.
  List<String> houseOccupants(int house) {
    final sign = ((lagna.sign + house - 1) % 12);
    return [
      for (final p in planets)
        if (p.sign == sign) p.name,
    ];
  }
}

/// Karana name for the 60-fold cycle (1..60).
String karanaNameOf(int k) {
  const movable = ['Bava', 'Balava', 'Kaulava', 'Taitila', 'Gara', 'Vanija', 'Vishti'];
  if (k <= 1) return 'Kimstughna';
  if (k >= 60) return 'Naga';
  if (k >= 58) return const ['Shakuni', 'Chatushpada', 'Naga'][k - 58];
  return movable[(k - 2) % 7];
}

// ------------------------------------------------------------------ gochara

/// Classical gochara: houses from the janma rasi in which each graha's
/// transit is considered favourable (BPHS / Phaladeepika rules, as given in
/// Narasimha Rao's "Vedic Astrology: An Integrated Approach").
const Map<int, List<int>> kGocharaGoodHouses = {
  0: [3, 6, 10, 11], // Sun
  1: [1, 3, 6, 7, 10, 11], // Moon
  2: [3, 6, 11], // Mars
  3: [2, 4, 6, 8, 10, 11], // Mercury
  4: [2, 5, 7, 9, 11], // Jupiter
  5: [1, 2, 3, 4, 5, 8, 9, 11, 12], // Venus
  6: [3, 6, 11], // Saturn
  7: [3, 6, 10, 11], // Rahu
  8: [3, 6, 11], // Ketu
};

/// Weight of each graha in the daily reading. Slow grahas carry the day;
/// the fast Moon and Venus only nudge it.
const List<double> kGocharaWeights = [1.2, 0.6, 1.2, 1.0, 2.8, 0.8, 3.0, 1.5, 1.5];

const List<String> _houseSupport = [
  'self and health', 'family and savings', 'effort and courage', 'home and comfort',
  'learning and children', 'health and service', 'partnership and travel',
  'longevity and inheritance', 'fortune and dharma', 'career and standing',
  'gains and fulfilment', 'expenses and rest',
];

const List<String> _houseStrain = [
  'health and temper', 'family and savings', 'fatigue and conflict', 'peace at home',
  'children and study', 'health and debts', 'partnership and travel',
  'sleep and sudden costs', 'fortune and patience', 'work and reputation',
  'expenses and friction', 'rest and expenses',
];

class GocharaFactor {
  const GocharaFactor({
    required this.planet,
    required this.sign,
    required this.house,
    required this.favourable,
    required this.weight,
    required this.phrase,
  });

  final int planet;
  final int sign;
  final int house;
  final bool favourable;
  final double weight;
  final String phrase;

  String get planetName => planetTamilNames[planet];
  String get signName => rasiNames[sign];
}

class GocharaReading {
  const GocharaReading({
    required this.rasi,
    required this.ms,
    required this.ratio,
    required this.stars,
    required this.headline,
    required this.summary,
    required this.factors,
  });

  final int rasi;
  final int ms;
  final double ratio;
  final int stars;
  final String headline;
  final String summary;
  final List<GocharaFactor> factors;

  List<GocharaFactor> get positives =>
      factors.where((f) => f.favourable).toList()..sort((a, b) => b.weight.compareTo(a.weight));

  List<GocharaFactor> get cautions =>
      factors.where((f) => !f.favourable).toList()..sort((a, b) => b.weight.compareTo(a.weight));

  /// Transits of the day, as computed by the engine.
  factory GocharaReading.forRasi(int rasi, int ms) {
    final t = Tithi.instance;
    final factors = <GocharaFactor>[];
    var goodWeight = 0.0;
    var totalWeight = 0.0;
    for (var p = 0; p < 9; p++) {
      final sign = t.signOf(t.longitudeAt(p, ms));
      final house = ((sign - rasi) + 12) % 12 + 1;
      final favourable = kGocharaGoodHouses[p]!.contains(house);
      final w = kGocharaWeights[p];
      totalWeight += w;
      if (favourable) goodWeight += w;
      final phrase = favourable
          ? '${planetTamilNames[p]} in the ${_ordinal(house)} supports ${_houseSupport[house - 1]}.'
          : '${planetTamilNames[p]} in the ${_ordinal(house)} strains ${_houseStrain[house - 1]}.';
      factors.add(GocharaFactor(
        planet: p,
        sign: sign,
        house: house,
        favourable: favourable,
        weight: w,
        phrase: phrase,
      ));
    }
    final ratio = totalWeight == 0 ? 0.0 : goodWeight / totalWeight;
    final stars = ratio >= 0.70
        ? 5
        : ratio >= 0.58
            ? 4
            : ratio >= 0.45
                ? 3
                : ratio >= 0.32
                    ? 2
                    : 1;
    const headlines = ['Hold back', 'Go slow', 'Mixed, steady', 'Favourable', 'A strong day'];
    final headline = headlines[stars - 1];
    final pos = factors.where((f) => f.favourable).toList()
      ..sort((a, b) => b.weight.compareTo(a.weight));
    final neg = factors.where((f) => !f.favourable).toList()
      ..sort((a, b) => b.weight.compareTo(a.weight));
    final parts = <String>[];
    if (pos.isNotEmpty) parts.add(pos.first.phrase);
    if (pos.length > 1 && pos[1].weight >= 1.5) parts.add(pos[1].phrase);
    if (neg.isNotEmpty) parts.add(neg.first.phrase);
    return GocharaReading(
      rasi: rasi,
      ms: ms,
      ratio: ratio,
      stars: stars,
      headline: headline,
      summary: parts.join(' '),
      factors: factors,
    );
  }
}

String _ordinal(int n) {
  switch (n) {
    case 1:
      return '1st';
    case 2:
      return '2nd';
    case 3:
      return '3rd';
    case 12:
      return '12th';
    default:
      return '${n}th';
  }
}

/// Sade Sati status from natal Moon and the current Saturn transit.
class SadeSatiStatus {
  const SadeSatiStatus({required this.active, required this.label, required this.saturnSign, required this.house, required this.labelTamil});
  final bool active;
  final String label;
  final int saturnSign;
  final int house;
  final String labelTamil;
}

SadeSatiStatus sadeSatiAt(int nowMs, int natalMoonSign) {
  final t = Tithi.instance;
  final sat = t.signOf(t.longitudeAt(6, nowMs));
  final house = ((sat - natalMoonSign) + 12) % 12 + 1;
  String label = 'Not in Sade Sati';
  String tamil = '';
  var active = false;
  if (house == 12) {
    active = true;
    label = 'Sade Sati — first phase';
    tamil = 'சாடே சாதி';
  } else if (house == 1) {
    active = true;
    label = 'Sade Sati — peak phase';
    tamil = 'சாடே சாதி';
  } else if (house == 2) {
    active = true;
    label = 'Sade Sati — final phase';
    tamil = 'சாடே சாதி';
  } else if (house == 8) {
    active = true;
    label = 'Ashtama Sani';
    tamil = 'அஷ்டம சனி';
  } else if (house == 4) {
    active = true;
    label = 'Ardha Ashtama Sani';
    tamil = 'அர்த்த அஷ்டம சனி';
  }
  return SadeSatiStatus(
    active: active,
    label: label,
    saturnSign: sat,
    house: house,
    labelTamil: tamil,
  );
}
