import 'tithi.dart';

/// One period of the Vimshottari cycle: a mahadasha (level 1), antardasha
/// (level 2) or pratyantardasha (level 3). Times are absolute epoch ms.
class DashaNode {
  const DashaNode({
    required this.lord,
    required this.level,
    required this.startMs,
    required this.endMs,
    this.children = const [],
  });

  final String lord;
  final int level;
  final int startMs;
  final int endMs;
  final List<DashaNode> children;

  bool contains(int ms) => ms >= startMs && ms < endMs;

  /// The child period running at [ms], if any.
  DashaNode? childAt(int ms) {
    for (final c in children) {
      if (c.contains(ms)) return c;
    }
    return null;
  }
}

/// Vimshottari dasha tree from the natal Moon longitude, following the
/// sequence and the Vakya (Surya Siddhanta) year length.
class Vimshottari {
  Vimshottari._({
    required this.birthMs,
    required this.birthLord,
    required this.balanceYears,
    required this.mahadashas,
  });

  static const List<String> cycle = [
    'Ketu', 'Sukran', 'Suryan', 'Chandran', 'Sevvai', 'Rahu', 'Guru', 'Sani', 'Budhan',
  ];
  static const List<double> years = [7.0, 20.0, 6.0, 10.0, 7.0, 18.0, 16.0, 19.0, 17.0];
  /// Vakya / Surya Siddhanta sidereal year (365d 6h 12m 36.56s).
  static const double siderealYearDays = 365.2587565;

  static double _yearMs() => siderealYearDays * 86400000.0;

  final int birthMs;
  final String birthLord;
  final double balanceYears;
  final List<DashaNode> mahadashas;

  /// Builds the complete three-level tree for a birth moment and Moon
  /// longitude (sidereal degrees).
  factory Vimshottari.fromBirth(int birthMs, double moonLongitude) {
    const nakSpan = 360.0 / 27.0;
    final nak = (moonLongitude / nakSpan).floor() % 27;
    final within = moonLongitude - nak * nakSpan;
    final elapsed = (within / nakSpan).clamp(0.0, 1.0);
    final startIdx = nak % 9;
    final yms = _yearMs();
    final firstLordMs = years[startIdx] * yms;
    var start = birthMs - (elapsed * firstLordMs).round();
    final mahas = <DashaNode>[];
    var idx = startIdx;
    for (var m = 0; m < 9; m++) {
      final durMs = (years[idx] * yms).round();
      final end = start + durMs;
      final antars = <DashaNode>[];
      var aStart = start;
      for (var a = 0; a < 9; a++) {
        final aIdx = (idx + a) % 9;
        final aEnd = a == 8 ? end : aStart + (durMs * years[aIdx] / 120.0).round();
        final pratyantars = <DashaNode>[];
        var pStart = aStart;
        for (var p = 0; p < 9; p++) {
          final pIdx = (aIdx + p) % 9;
          final pEnd = p == 8 ? aEnd : pStart + ((aEnd - aStart) * years[pIdx] / 120.0).round();
          pratyantars.add(DashaNode(
            lord: cycle[pIdx],
            level: 3,
            startMs: pStart,
            endMs: pEnd,
          ));
          pStart = pEnd;
        }
        antars.add(DashaNode(
          lord: cycle[aIdx],
          level: 2,
          startMs: aStart,
          endMs: aEnd,
          children: pratyantars,
        ));
        aStart = aEnd;
      }
      mahas.add(DashaNode(
        lord: cycle[idx],
        level: 1,
        startMs: start,
        endMs: end,
        children: antars,
      ));
      start = end;
      idx = (idx + 1) % 9;
    }
    return Vimshottari._(
      birthMs: birthMs,
      birthLord: cycle[startIdx],
      balanceYears: years[startIdx] * (1.0 - elapsed),
      mahadashas: mahas,
    );
  }

  factory Vimshottari.forBirthMoment(int birthMs) =>
      Vimshottari.fromBirth(birthMs, Tithi.instance.longitudeAt(1, birthMs));

  /// Running `[maha, antar, pratyantar]` at [ms].
  List<DashaNode> activeAt(int ms) {
    DashaNode? maha;
    for (final m in mahadashas) {
      if (ms >= m.startMs && ms < m.endMs) {
        maha = m;
        break;
      }
    }
    maha ??= ms < mahadashas.first.startMs ? mahadashas.first : mahadashas.last;
    final antar = maha.childAt(ms) ?? maha.children.last;
    final pratyantar = antar.childAt(ms) ?? antar.children.last;
    return [maha, antar, pratyantar];
  }
}

class DashaCurrent {
  const DashaCurrent(this.maha, this.antar, this.antarEnd, this.mahaEnd, {this.pratyantar = '', this.pratyantarEnd = 0});
  final String maha;
  final String antar;
  final int antarEnd;
  final int mahaEnd;
  final String pratyantar;
  final int pratyantarEnd;
}

/// Compatibility facade kept for the guidance narrative and older callers.
class Dasha {
  Dasha._();
  static final Dasha instance = Dasha._();

  static const double day = 8.64e7;
  static const double yearDays = Vimshottari.siderealYearDays;
  static const List<String> lords = Vimshottari.cycle;
  static const List<double> years = Vimshottari.years;

  DashaCurrent? current(int birthMs, int nakIndex, int nowMs) {
    if (birthMs <= 0) return null;
    final tree = Vimshottari.forBirthMoment(birthMs);
    final active = tree.activeAt(nowMs);
    return DashaCurrent(
      active[0].lord,
      active[1].lord,
      active[1].endMs,
      active[0].endMs,
      pratyantar: active[2].lord,
      pratyantarEnd: active[2].endMs,
    );
  }

  int? mahaEnd(int birthMs, int nakIndex, int nowMs) => current(birthMs, nakIndex, nowMs)?.mahaEnd;
}
