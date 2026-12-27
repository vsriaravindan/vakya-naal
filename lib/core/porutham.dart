import 'jyotisha.dart';
import 'l10n.dart';
import 'tithi.dart';

/// One person's birth details used for marriage matching.
class MatchPerson {
  const MatchPerson({
    required this.name,
    required this.ms,
    required this.moonSign,
    required this.nakshatra,
    required this.place,
    required this.lat,
    required this.lon,
  });

  final String name;
  final int ms;
  final int moonSign;
  final int nakshatra;
  final String place;
  final double lat;
  final double lon;

  Map<String, dynamic> toJson() => {
        'n': name,
        'ms': ms,
        'm': moonSign,
        'k': nakshatra,
        'p': place,
        'la': lat,
        'lo': lon,
      };

  static MatchPerson? fromJson(Map<String, dynamic>? o) {
    if (o == null) return null;
    return MatchPerson(
      name: o['n'] as String? ?? '',
      ms: (o['ms'] as num?)?.toInt() ?? 0,
      moonSign: (o['m'] as num?)?.toInt() ?? 0,
      nakshatra: (o['k'] as num?)?.toInt() ?? 0,
      place: o['p'] as String? ?? '',
      lat: (o['la'] as num?)?.toDouble() ?? 0,
      lon: (o['lo'] as num?)?.toDouble() ?? 0,
    );
  }

  factory MatchPerson.compute({
    required String name,
    required int ms,
    required String place,
    required double lat,
    required double lon,
    int? moonSign,
    int? nakshatra,
  }) {
    final t = Tithi.instance;
    return MatchPerson(
      name: name.trim().isEmpty ? tr('Unnamed') : name.trim(),
      ms: ms,
      moonSign: moonSign ?? t.moonSignAt(ms),
      nakshatra: nakshatra ?? t.nakshatraAt(ms),
      place: place.trim(),
      lat: lat,
      lon: lon,
    );
  }
}

class PoruthamItem {
  const PoruthamItem({
    required this.key,
    required this.name,
    required this.passed,
    required this.detail,
  });

  final String key;
  final String name;
  final bool passed;
  final String detail;
}

class PoruthamResult {
  const PoruthamResult({
    required this.items,
    required this.score,
    required this.boyKuja,
    required this.girlKuja,
  });

  final List<PoruthamItem> items;
  final int score;
  final bool boyKuja;
  final bool girlKuja;

  int get maxScore => items.length;

  String get verdict {
    if (score >= 8) return tr('Very good match');
    if (score >= 6) return tr('Good match');
    if (score >= 4) return tr('Average match');
    return tr('Weak match');
  }

  String get kujaNote {
    if (!boyKuja && !girlKuja) return tr('No Kuja dosha in either chart');
    if (boyKuja && girlKuja) return tr('Both charts have Kuja dosha — compare the dosha houses');
    return tr('Kuja dosha in one chart — check the exceptions with an astrologer');
  }
}

// ---------------------------------------------------------------- tables

// Gana: 0 Deva, 1 Manushya, 2 Rakshasa.
const List<int> _gana = [
  0, 1, 2, 0, 0, 1, 0, 0, 2, 2, 1, 1, 0, 2, 0, 2, 0, 2, 0, 1, 1, 0, 2, 2, 1, 1, 0,
];
const List<String> _ganaEn = ['Deva', 'Manushya', 'Rakshasa'];
const List<String> _ganaTa = ['தேவ கணம்', 'மனுஷ்ய கணம்', 'ராக்ஷச கணம்'];

// Yonis: 0 Horse, 1 Elephant, 2 Sheep, 3 Serpent, 4 Dog, 5 Cat, 6 Rat,
// 7 Cow, 8 Buffalo, 9 Tiger, 10 Deer, 11 Monkey, 12 Mongoose, 13 Lion.
const List<int> _yoni = [
  0, 1, 2, 3, 3, 4, 5, 2, 5, 6, 6, 7, 8, 9, 8, 9, 10, 10, 4, 11, 11, 11, 13, 0, 13, 7, 1,
];
const List<String> _yoniEn = [
  'Horse', 'Elephant', 'Sheep', 'Serpent', 'Dog', 'Cat', 'Rat',
  'Cow', 'Buffalo', 'Tiger', 'Deer', 'Monkey', 'Mongoose', 'Lion',
];
const List<String> _yoniTa = [
  'குதிரை', 'யானை', 'ஆடு', 'பாம்பு', 'நாய்', 'பூனை', 'எலி',
  'பசு', 'எருமை', 'புலி', 'மான்', 'குரங்கு', 'கீரி', 'சிங்கம்',
];
const Set<String> _yoniEnemies = {
  'Cow-Tiger', 'Tiger-Cow',
  'Elephant-Lion', 'Lion-Elephant',
  'Horse-Buffalo', 'Buffalo-Horse',
  'Dog-Deer', 'Deer-Dog',
  'Serpent-Mongoose', 'Mongoose-Serpent',
  'Monkey-Sheep', 'Sheep-Monkey',
  'Cat-Rat', 'Rat-Cat',
};

// Vashya groups: 0 Chatushpada, 1 Manava, 2 Jalachara, 3 Vanachara, 4 Keeta.
const List<int> _vashya = [0, 0, 1, 2, 3, 1, 1, 4, 0, 0, 1, 2];
const List<String> _vashyaEn = ['Chatushpada', 'Manava', 'Jalachara', 'Vanachara', 'Keeta'];
const List<String> _vashyaTa = ['சதுஷ்பாதம்', 'மானவம்', 'ஜலசரம்', 'வனசரம்', 'கீடம்'];
bool _vashyaGood(int a, int b) {
  if (a == b) return true;
  const ok = {
    '0-1', '1-0', '0-2', '2-0', '1-2', '2-1',
  };
  return ok.contains('$a-$b');
}

// Varna: 3 Brahmin, 2 Kshatriya, 1 Vaisya, 0 Sudra.
const List<int> _varna = [2, 1, 0, 3, 2, 1, 0, 3, 2, 1, 0, 3];
const List<String> _varnaEn = ['Sudra', 'Vaisya', 'Kshatriya', 'Brahmin'];
const List<String> _varnaTa = ['சூத்திர வர்ணம்', 'வைசிய வர்ணம்', 'க்ஷத்திரிய வர்ணம்', 'பிராமண வர்ணம்'];

// Nadi: 0 Adi, 1 Madhya, 2 Antya.
const List<int> _nadi = [
  0, 1, 2, 0, 1, 0, 0, 1, 2, 2, 1, 0, 0, 1, 2, 2, 1, 2, 0, 1, 2, 0, 1, 2, 0, 1, 2,
];
const List<String> _nadiEn = ['Adi', 'Madhya', 'Antya'];
const List<String> _nadiTa = ['ஆதி நாடி', 'மத்திய நாடி', 'அந்திய நாடி'];

// Rasi lords by rasi index (0 Mesham .. 11 Meenam).
const List<int> _rasiLord = [2, 5, 3, 1, 0, 3, 5, 2, 4, 6, 6, 4];
const List<String> _lordName = ['Suryan', 'Chandran', 'Sevvai', 'Budhan', 'Guru', 'Sukran', 'Sani'];
// Friendly relations between the seven planetary lords (indices above).
const Map<int, Set<int>> _friends = {
  0: {1, 2, 4},
  1: {0, 3},
  2: {0, 1, 4},
  3: {0, 5},
  4: {0, 1, 2},
  5: {3, 6},
  6: {3, 5},
};

String _rasiName(int i) => lRasi(i);

PoruthamResult computePorutham(
  MatchPerson girl,
  MatchPerson boy, {
  required double fallbackLat,
  required double fallbackLon,
}) {
  final items = <PoruthamItem>[];
  final gNak = girl.nakshatra % 27;
  final bNak = boy.nakshatra % 27;
  final count = ((bNak - gNak) + 27) % 27 + 1;
  final rem = count % 9;

  // 1. Dina
  final dinaGood = !const {0, 6}.contains(rem);
  items.add(PoruthamItem(
    key: 'dina',
    name: tr('Dina porutham'),
    passed: dinaGood,
    detail: trArgs('Star count {n}, remainder {r}', {'n': '$count', 'r': '$rem'}),
  ));

  // 2. Gana
  final gg = _gana[gNak];
  final bg = _gana[bNak];
  final ganaGood = gg == bg || (gg != 2 && bg != 2);
  items.add(PoruthamItem(
    key: 'gana',
    name: tr('Gana porutham'),
    passed: ganaGood,
    detail: trArgs('Girl {g}, boy {b}', {
      'g': L10n.isTa ? _ganaTa[gg] : _ganaEn[gg],
      'b': L10n.isTa ? _ganaTa[bg] : _ganaEn[bg],
    }),
  ));

  // 3. Mahendra
  final mahendraGood = const {4, 7, 10, 13, 16, 19, 22, 25}.contains(count);
  items.add(PoruthamItem(
    key: 'mahendra',
    name: tr('Mahendra porutham'),
    passed: mahendraGood,
    detail: trArgs('Star count {n}', {'n': '$count'}),
  ));

  // 4. Stree Deerga
  final deergaGood = count >= 13;
  items.add(PoruthamItem(
    key: 'deerga',
    name: tr('Stree Deerga porutham'),
    passed: deergaGood,
    detail: trArgs('Star count from girl {n}', {'n': '$count'}),
  ));

  // 5. Yoni
  final gy = _yoni[gNak];
  final by = _yoni[bNak];
  final yoniGood = !_yoniEnemies.contains('${_yoniEn[gy]}-${_yoniEn[by]}');
  items.add(PoruthamItem(
    key: 'yoni',
    name: tr('Yoni porutham'),
    passed: yoniGood,
    detail: trArgs('Girl {g}, boy {b}', {
      'g': L10n.isTa ? _yoniTa[gy] : _yoniEn[gy],
      'b': L10n.isTa ? _yoniTa[by] : _yoniEn[by],
    }),
  ));

  // 6. Rasi
  final gRasi = girl.moonSign % 12;
  final bRasi = boy.moonSign % 12;
  final diff = (bRasi - gRasi + 12) % 12;
  final rasiGood = !const {5, 7}.contains(diff);
  items.add(PoruthamItem(
    key: 'rasi',
    name: tr('Rasi porutham'),
    passed: rasiGood,
    detail: '${_rasiName(gRasi)} – ${_rasiName(bRasi)}',
  ));

  // 7. Rasiyathipati
  final gl = _rasiLord[gRasi];
  final bl = _rasiLord[bRasi];
  final rasiLordGood = gl == bl || (_friends[gl]?.contains(bl) ?? false) || (_friends[bl]?.contains(gl) ?? false);
  items.add(PoruthamItem(
    key: 'rasiyathipati',
    name: tr('Rasiyathipati porutham'),
    passed: rasiLordGood,
    detail: trArgs('Girl {g}, boy {b}', {
      'g': lLord(_lordName[gl]),
      'b': lLord(_lordName[bl]),
    }),
  ));

  // 8. Vashya
  final gv = _vashya[gRasi];
  final bv = _vashya[bRasi];
  final vashyaGood = _vashyaGood(gv, bv);
  items.add(PoruthamItem(
    key: 'vashya',
    name: tr('Vashya porutham'),
    passed: vashyaGood,
    detail: trArgs('Girl {g}, boy {b}', {
      'g': L10n.isTa ? _vashyaTa[gv] : _vashyaEn[gv],
      'b': L10n.isTa ? _vashyaTa[bv] : _vashyaEn[bv],
    }),
  ));

  // 9. Varna
  final gvar = _varna[gRasi];
  final bvar = _varna[bRasi];
  final varnaGood = bvar >= gvar;
  items.add(PoruthamItem(
    key: 'varna',
    name: tr('Varna porutham'),
    passed: varnaGood,
    detail: trArgs('Girl {g}, boy {b}', {
      'g': L10n.isTa ? _varnaTa[gvar] : _varnaEn[gvar],
      'b': L10n.isTa ? _varnaTa[bvar] : _varnaEn[bvar],
    }),
  ));

  // 10. Nadi
  final gn = _nadi[gNak];
  final bn = _nadi[bNak];
  final nadiGood = gn != bn;
  items.add(PoruthamItem(
    key: 'nadi',
    name: tr('Nadi porutham'),
    passed: nadiGood,
    detail: trArgs('Girl {g}, boy {b}', {
      'g': L10n.isTa ? _nadiTa[gn] : _nadiEn[gn],
      'b': L10n.isTa ? _nadiTa[bn] : _nadiEn[bn],
    }),
  ));

  // Kuja dosha from full charts when birth data is present.
  bool kujaFor(MatchPerson p) {
    if (p.ms <= 0) return false;
    try {
      final lat = p.lat != 0 || p.lon != 0 ? p.lat : fallbackLat;
      final lon = p.lat != 0 || p.lon != 0 ? p.lon : fallbackLon;
      final chart = BirthChart.compute(birthMs: p.ms, lat: lat, lon: lon, place: p.place);
      return chart.manglikFromLagna() || chart.manglikFromMoon();
    } catch (_) {
      return false;
    }
  }

  final score = items.where((e) => e.passed).length;
  return PoruthamResult(
    items: items,
    score: score,
    boyKuja: kujaFor(boy),
    girlKuja: kujaFor(girl),
  );
}
