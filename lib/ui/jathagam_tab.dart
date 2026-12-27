import 'package:material_ui/material_ui.dart';

import '../core/astro.dart';
import '../core/dasha.dart';
import '../core/dinam_controller.dart';
import '../core/formats.dart';
import '../core/jyotisha.dart';
import '../core/l10n.dart';
import '../core/name_letters.dart';
import '../core/names.dart';
import '../core/tithi.dart';
import 'dialogs_extra.dart';
import 'display.dart';
import 'kit.dart';
import 'palette.dart';
import 'share_cards.dart';
import 'txt.dart';

const List<String> signShort = [
  'Mes', 'Rish', 'Mith', 'Kad', 'Sim', 'Kan', 'Thu', 'Vri', 'Dha', 'Mak', 'Kum', 'Mee',
];
const List<String> signShortTa = [
  'மேஷ்', 'ரிஷ', 'மிது', 'கட', 'சிம்', 'கன்', 'துலா', 'விரி', 'தனு', 'மக', 'கும்ப', 'மீன',
];

/// South Indian fixed chart layout: sign index per 4x4 cell (-1 = centre).
const List<int> _southLayout = [
  11, 0, 1, 2,
  10, -1, -1, 3,
  9, -1, -1, 4,
  8, 7, 6, 5,
];

class JathagamTab extends StatefulWidget {
  const JathagamTab({super.key, required this.controller});
  final DinamController controller;

  @override
  State<JathagamTab> createState() => _JathagamTabState();
}

class _JathagamTabState extends State<JathagamTab> {
  int _sub = 0;
  bool _navamsa = false;
  int? _expandedMaha;
  int _avIndex = 0;

  DinamController get c => widget.controller;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final chart = c.birthChart;
    if (chart == null) return _EmptyJathagam(controller: c);

    final nowMs = c.nowMs;
    final nowLocal = Tithi.local(nowMs);
    final birthDate = c.prefs.birthDate.trim().isEmpty ? dateDMonY(chart.birthMs) : fmtDateIso(c.prefs.birthDate);
    final birthTime = c.prefs.birthTime.trim().isEmpty ? timeHHmm(chart.birthMs) : fmtTime12(c.prefs.birthTime);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        PageTitle(
          title: 'Jathagam',
          subtitle: '${lDefault(c.prefs.birthName)} · $birthDate, $birthTime · ${lDefault(chart.place)}',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GhostButton('Share', key: const ValueKey('jathagam_share'), icon: Icons.ios_share_rounded, dense: true, onTap: () => showShareCardSheet(context, c, kind: ShareKind.jathagam)),
              const SizedBox(width: 6),
              GhostButton('Edit', key: const ValueKey('jathagam_edit'), icon: Icons.edit_rounded, dense: true, onTap: () => showBirthDialog(context, c)),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (i, label) in const ['Chart', 'Dasha', 'Transits', 'Ashtakavarga'].indexed)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _SegPill(label, selected: _sub == i, key: ValueKey('jtab_$i'), onTap: () => setState(() => _sub = i)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (_sub == 0) ..._chartSub(context, p, chart, nowMs, nowLocal),
        if (_sub == 1) ..._dashaSub(context, p, chart, nowMs),
        if (_sub == 2) ..._transitsSub(context, p, chart, nowMs),
        if (_sub == 3) ..._ashtakavargaSub(context, p, chart),
      ],
    );
  }

  // ------------------------------------------------------------------ chart
  List<Widget> _chartSub(BuildContext context, Palette p, BirthChart chart, int nowMs, DateTime nowLocal) {
    final labels = _navamsa ? chart.navamsaChart() : chart.rasiChart();
    final lagnaSign = _navamsa ? navamsaSignOf(chart.lagna.longitude) : chart.lagna.sign;
    final natalMoon = chart.planets[1];
    final lagnaLord = rasiLords[chart.lagna.sign];
    final janma = nextStarBirthday(chart.birthMs, chart.nakshatra, nowMs, nowLocal.year, c.lat, c.lon);
    return [
      NightPanel(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Txt(_navamsa ? 'Navamsa · D9' : 'Rasi · D1', style: displayStyle(24, color: p.onNight, height: 1.05)),
                      Txt(_navamsa ? 'நவாம்சம்' : 'ராசி', style: tamilStyle(12.5, color: p.nightSoft)),
                    ],
                  ),
                ),
                _NightToggle(
                  left: 'Rasi',
                  right: 'Navamsa',
                  rightSelected: _navamsa,
                  leftKey: const ValueKey('chart_rasi'),
                  rightKey: const ValueKey('chart_navamsa'),
                  onChanged: (v) => setState(() => _navamsa = v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SouthChart(
              labels: labels,
              lagnaSign: lagnaSign,
              title: _navamsa ? 'Navamsa' : 'Rasi',
              subtitle: _navamsa
                  ? trArgs('Lagna in {rasi}', {'rasi': lRasi(lagnaSign)})
                  : trArgs('Lagna {rasi} {deg}', {'rasi': lRasi(lagnaSign), 'deg': chart.lagna.degreeText}),
            ),
            const SizedBox(height: 10),
            Txt(
              'South Indian chart, fixed signs. La is Lagna; Su Ch Se Bu Gu Sk Sa Ra Ke are the nine grahas placed by sign.',
              style: sansStyle(11, color: p.nightSoft, height: 1.35),
            ),
          ],
        ),
      ),
      SurfaceCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Txt('At a glance', style: displayStyle(22, color: p.ink, height: 1.05)),
            const SizedBox(height: 4),
            LedgerRow(
              label: 'Lagna',
              value: '${lRasi(chart.lagna.sign)} ${chart.lagna.degreeText}',
              sub: L10n.isTa
                  ? '${lRasi(chart.lagna.sign)} · ${lNak(chart.lagna.nakshatra)} ${lPada(chart.lagna.pada)} · அதிபதி ${lLord(lagnaLord)}'
                  : '${rasiTamil[chart.lagna.sign]} · ${nakshatraNames[chart.lagna.nakshatra]} pada ${chart.lagna.pada} · lord $lagnaLord',
              dense: true,
            ),
            LedgerRow(
              label: 'Chandra',
              value: '${natalMoon.rasi} ${natalMoon.degreeText}',
              sub: L10n.isTa
                  ? '${natalMoon.rasiScript} · ${natalMoon.nakshatraName} ${lPada(natalMoon.pada)}'
                  : '${natalMoon.rasiScript} · ${natalMoon.nakshatraName} pada ${natalMoon.pada}',
              icon: Icons.brightness_3_rounded,
              dense: true,
            ),
            LedgerRow(
              label: 'Name letters',
              value: nameLetterFor(chart.nakshatra, natalMoon.pada, tamil: L10n.isTa),
              sub: trArgs('{nak} {pada} · all four: {all}', {
                'nak': lNak(chart.nakshatra),
                'pada': lPada(natalMoon.pada),
                'all': [for (var i = 0; i < 4; i++) nameLetterFor(chart.nakshatra, i + 1, tamil: L10n.isTa)].join(' · '),
              }),
              dense: true,
            ),
            LedgerRow(
              label: 'At birth',
              value: chart.tithiName,
              sub: L10n.isTa
                  ? '${tithiScript(chart.tithi)} · ${lYoga(chart.yoga)} யோகம் · ${chart.karanaName} கரணம்'
                  : '${tithiScript(chart.tithi)} · ${yogaNames[chart.yoga]} yoga · ${chart.karanaName} karana',
              dense: true,
            ),
            LedgerRow(
              label: 'Kuja dosha',
              value: chart.manglikFromLagna() || chart.manglikFromMoon() ? 'Mars in a dosha house' : 'None from Lagna or Chandra',
              valueColor: chart.manglikFromLagna() || chart.manglikFromMoon() ? p.bad : p.good,
              sub: trArgs('Mars is {a} from Lagna and {b} from Chandra', {
                'a': '${chart.planets[2].house}',
                'b': '${(((chart.planets[2].sign - natalMoon.sign) + 12) % 12) + 1}',
              }),
              dense: true,
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      SectionHead(
        title: 'Grahas',
        subtitle: 'Sidereal longitude, nakshatra, house from Lagna',
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
      ),
      SurfaceCard(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
        child: Column(
          children: [
            for (var i = 0; i < chart.planets.length; i++) ...[
              _PlanetRow(planet: chart.planets[i], p: p),
              if (i < chart.planets.length - 1) Divider(height: 1, thickness: 1, color: p.line),
            ],
          ],
        ),
      ),
      if (janma != null) ...[
        const SizedBox(height: 14),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: p.goldPale, borderRadius: BorderRadius.circular(15)),
                child: Icon(Icons.star_rounded, color: p.goldDeep),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Txt('Janma nakshatra day', style: labelStyle(12, color: p.inkSoft, strong: true)),
                    const SizedBox(height: 2),
                    Txt(dateEeeeDMMMMY(janma.$1), style: displayStyle(21, color: p.ink, height: 1.1)),
                    Txt(
                      trArgs('{nak} at sunrise in your birth month · {when}', {
                        'nak': lNak(chart.nakshatra),
                        'when': janma.$2 <= 0 ? tr('today') : trArgs('in {n} days', {'n': '${janma.$2}'}),
                      }),
                      style: sansStyle(11.5, color: p.inkSoft, height: 1.3),
                    ),
                  ],
                ),
              ),
              Pill(janma.$2 <= 0 ? 'Today' : (L10n.isTa ? '${janma.$2} நா.' : '${janma.$2}d'), tone: 'gold', dense: true),
            ],
          ),
        ),
      ],
      InfoNote(
        'Lagna, divisional positions and the Vimshottari tree follow the Vakya (Vakyakarana) model: udayamana Lagna, nirayana longitudes and the Vakya year.',
        margin: const EdgeInsets.fromLTRB(4, 10, 4, 8),
      ),
    ];
  }

  // ------------------------------------------------------------------ dasha
  List<Widget> _dashaSub(BuildContext context, Palette p, BirthChart chart, int nowMs) {
    final tree = chart.dasha;
    final active = tree.activeAt(nowMs);
    final activeMahaIdx = tree.mahadashas.indexWhere((m) => m.lord == active[0].lord && m.startMs == active[0].startMs);
    final expanded = _expandedMaha ?? activeMahaIdx;
    final maha = active[0];
    final progress = ((nowMs - maha.startMs) / (maha.endMs - maha.startMs)).clamp(0.0, 1.0);
    final balY = tree.balanceYears.floor();
    final balM = ((tree.balanceYears - balY) * 12).floor();
    final balD = (((tree.balanceYears - balY) * 12 - balM) * 30).round();

    return [
      NightPanel(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Txt('Running now', style: sansStyle(12, color: p.nightSoft, weight: FontWeight.w600)),
            const SizedBox(height: 4),
            Txt(trArgs('{lord} dasha', {'lord': lLord(maha.lord)}), style: displayStyle(38, color: p.onNight, height: 1.0)),
            const SizedBox(height: 4),
            Txt(
              trArgs('{antar} antardasha · {pratyantar} pratyantar', {
                'antar': lLord(active[1].lord),
                'pratyantar': lLord(active[2].lord),
              }),
              style: sansStyle(14, color: p.onNight, weight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Txt(
              trArgs('Ends {a} · maha ends {b}', {'a': dateDMonY(active[1].endMs), 'b': dateDMonY(maha.endMs)}),
              style: sansStyle(12, color: p.nightSoft),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: p.onNight.withValues(alpha: 0.14),
                valueColor: AlwaysStoppedAnimation(p.saffron),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Txt(dateDMonY(maha.startMs), style: sansStyle(11, color: p.nightSoft)),
                Txt('${(progress * 100).round()}%', style: sansStyle(11, color: p.onNight, weight: FontWeight.w700)),
                Txt(dateDMonY(maha.endMs), style: sansStyle(11, color: p.nightSoft)),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(color: p.onNight.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14)),
              child: Txt(
                trArgs('Balance at birth: {y} years, {m} months, {d} days of {lord} dasha. {gloss}', {
                  'y': '$balY',
                  'm': '$balM',
                  'd': '$balD',
                  'lord': lLord(tree.birthLord),
                  'gloss': dashaGloss(tree.birthLord),
                }),
                style: sansStyle(12, color: p.onNight, height: 1.4),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      SectionHead(
        title: 'Vimshottari dasha',
        subtitle: 'Maha → antar → pratyantar · 120 sidereal years',
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      ),
      SurfaceCard(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
        child: Column(
          children: [
            for (var i = 0; i < tree.mahadashas.length; i++) ...[
              _MahaRow(
                key: ValueKey('dasha_maha_$i'),
                maha: tree.mahadashas[i],
                isCurrent: i == activeMahaIdx,
                isExpanded: i == expanded,
                nowMs: nowMs,
                p: p,
                onTap: () => setState(() => _expandedMaha = i == expanded ? -1 : i),
              ),
              if (i == expanded) _AntarList(maha: tree.mahadashas[i], nowMs: nowMs, p: p),
              if (i < tree.mahadashas.length - 1) Divider(height: 1, thickness: 1, color: p.line),
            ],
          ],
        ),
      ),
      InfoNote(
        'Vimshottari starts from the lord of your janma nakshatra in the Vakya Moon and runs a 120-year cycle. Periods use the Vakya / Surya Siddhanta year (365.2587565 days).',
        margin: const EdgeInsets.fromLTRB(4, 10, 4, 8),
      ),
    ];
  }

  // ---------------------------------------------------------------- transits
  List<Widget> _transitsSub(BuildContext context, Palette p, BirthChart chart, int nowMs) {
    final t = Tithi.instance;
    final natal = chart.planets[1].sign;
    final ss = sadeSatiAt(nowMs, natal);
    final reading = GocharaReading.forRasi(natal, nowMs);
    final eighth = (natal + 7) % 12;
    final windows = t.transitWindows(eighth, nowMs, 2);
    final moonSign = t.moonSignAt(nowMs);
    final moonNak = t.nakshatraAt(nowMs);
    final currentMoonHouse = ((moonSign - natal) + 12) % 12 + 1;

    return [
      SurfaceCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Txt('Sade Sati', style: displayStyle(22, color: p.ink, height: 1.05))),
                Pill(ss.active ? ss.label : 'Not in Sade Sati', tone: ss.active ? 'bad' : 'good', dense: true, fontSize: 11),
              ],
            ),
            const SizedBox(height: 6),
            Txt(
              trArgs(
                L10n.isTa
                    ? 'Sani is in {rasi}, the {house} from your Chandra in {natal}. Sade Sati runs through the 12th, 1st and 2nd; Ashtama Sani is the 8th.'
                    : 'Sani is in {rasi} ({script}), the {house} from your Chandra in {natal}. Sade Sati runs through the 12th, 1st and 2nd; Ashtama Sani is the 8th.',
                {
                  'rasi': L10n.isTa ? lRasi(ss.saturnSign) : rasiNames[ss.saturnSign],
                  'script': rasiTamil[ss.saturnSign],
                  'house': ordinal(ss.house),
                  'natal': lRasi(natal),
                },
              ),
              style: sansStyle(12.5, color: p.inkSoft, height: 1.4),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      NightPanel(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Txt(trArgs('Gochara for {rasi}', {'rasi': lRasi(natal)}), style: displayStyle(26, color: p.onNight, height: 1.05)),
                      const SizedBox(height: 2),
                      Txt('Transits from your Chandra rasi · today', style: sansStyle(11.5, color: p.nightSoft)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    StarDots(reading.stars, size: 9, color: p.saffron, inactive: const Color(0xFF3A466F)),
                    const SizedBox(height: 4),
                    Txt('${reading.stars}/5', style: displayStyle(24, color: p.onNight, height: 1.0)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Txt(reading.headline, style: sansStyle(14, color: p.onNight, weight: FontWeight.w700)),
            const SizedBox(height: 3),
            Txt(reading.summary, style: sansStyle(13, color: p.onNight, height: 1.45)),
            const SizedBox(height: 8),
            for (final f in reading.positives.take(2))
              _FactorLine(phrase: f.phrase, good: true),
            for (final f in reading.cautions.take(2))
              _FactorLine(phrase: f.phrase, good: false),
            const SizedBox(height: 10),
            GestureDetector(
              key: const ValueKey('open_full_gochara'),
              behavior: HitTestBehavior.opaque,
              onTap: () => c.openRasi(rasi: natal),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(color: p.onNight, borderRadius: BorderRadius.circular(22)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Txt(
                        'Full gochara for all rasis',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: sansStyle(12.5, color: p.night, weight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded, size: 15, color: p.night),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      SurfaceCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Txt('Moon now', style: displayStyle(22, color: p.ink, height: 1.05)),
            const SizedBox(height: 4),
            LedgerRow(
              label: 'Chandra',
              value: '${lRasi(moonSign)} · ${moonNak > 26 ? '' : lNak(moonNak)}',
              sub: trArgs('{ord} from your Chandra', {'ord': ordinal(currentMoonHouse)}),
              icon: Icons.brightness_3_rounded,
              dense: true,
            ),
            if (windows.isNotEmpty)
              for (var wi = 0; wi < windows.length; wi++)
                LedgerRow(
                  label: 'Ashtamam',
                  value: '${_stamp(windows[wi].$1)} → ${_stamp(windows[wi].$2)}',
                  sub: nowMs >= windows[wi].$1 && nowMs <= windows[wi].$2
                      ? 'In progress · Moon through the 8th'
                      : (wi == 0 ? 'Next window · Moon through the 8th' : 'Following window · Moon through the 8th'),
                  valueColor: p.vermilion,
                  icon: Icons.warning_amber_rounded,
                  dense: true,
                ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      SectionHead(
        title: 'Peyarchi',
        subtitle: 'When each graha next changes rasi',
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      ),
      SurfaceCard(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
        child: Column(
          children: [
            for (final idx in const [0, 2, 3, 4, 5, 6, 7, 8]) ...[
              _TransitRow(index: idx, nowMs: nowMs, p: p),
              if (idx != 8) Divider(height: 1, thickness: 1, color: p.line),
            ],
          ],
        ),
      ),
      InfoNote(
        'Positions are Vakya nirayana longitudes. Next-change dates are searched from today in the Vakya model, so retrograde re-entries are shown honestly.',
        margin: const EdgeInsets.fromLTRB(4, 10, 4, 8),
      ),
    ];
  }

  // ------------------------------------------------------------ ashtakavarga
  List<Widget> _ashtakavargaSub(BuildContext context, Palette p, BirthChart chart) {
    final av = chart.ashtakavarga;
    final lagnaSign = chart.lagna.sign;
    final selected = _avIndex.clamp(0, 7);
    final title = selected < 7 ? (L10n.isTa ? lLord(planetTamilNames[selected]) : planetTamilNames[selected]) : tr('Lagna');
    return [
      SectionHead(
        title: 'Sarvashtakavarga',
        subtitle: 'Total benefic points by sign · all 12 signs sum to 337',
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      ),
      SurfaceCard(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          children: [
            for (var r = 0; r < 12; r++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    SizedBox(
                      width: 76,
                      child: Row(
                        children: [
                          Flexible(child: Txt(lRasi(r), style: sansStyle(12.5, color: p.ink, weight: FontWeight.w600))),
                          if (r == lagnaSign) ...[
                            const SizedBox(width: 4),
                            Container(width: 5, height: 5, decoration: BoxDecoration(color: p.gold, shape: BoxShape.circle)),
                          ],
                        ],
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: Container(
                          height: 9,
                          color: p.paperDeep,
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: (av.sav[r] / 44.0).clamp(0.04, 1.0),
                            child: Container(
                              color: av.sav[r] >= 30
                                  ? p.gold
                                  : (av.sav[r] >= 26 ? p.patina : p.vermilion.withValues(alpha: 0.85)),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 24,
                      child: Txt('${av.sav[r]}', textAlign: TextAlign.right, style: sansStyle(13, color: p.ink, weight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                _AvLegend(color: p.gold, label: '30+ strong'),
                _AvLegend(color: p.patina, label: '26–29 even'),
                _AvLegend(color: p.vermilion, label: '25 or less'),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      SectionHead(
        title: 'Bhinnashtakavarga',
        subtitle: 'One graha at a time · points in each sign',
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < 8; i++)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _SegPill(
                  i < 7 ? planetTamilNames[i] : 'Lagna',
                  selected: selected == i,
                  key: ValueKey('bav_chip_$i'),
                  onTap: () => setState(() => _avIndex = i),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      SurfaceCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Txt(trArgs('{title} in the twelve rasis', {'title': title}), style: displayStyle(21, color: p.ink, height: 1.05)),
            const SizedBox(height: 4),
            Txt(trArgs('Rows in the classical table: seven grahas and Lagna each give a point in specific houses counted from themselves. Summed here for {title}.', {'title': title}), style: sansStyle(12, color: p.inkSoft, height: 1.4)),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, box) {
                const cols = 4;
                final w = (box.maxWidth - (cols - 1) * 8) / cols;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var r = 0; r < 12; r++)
                      Container(
                        width: w,
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                        decoration: BoxDecoration(
                          color: r == lagnaSign ? p.goldPale : p.paperDeep,
                          borderRadius: BorderRadius.circular(14),
                          border: r == lagnaSign ? Border.all(color: p.goldEdge) : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Txt(lRasi(r), style: sansStyle(11, color: p.inkSoft, weight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Txt('${av.bav[selected][r]}', style: displayStyle(25, color: p.ink, height: 1.0)),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 10),
            Txt(
              'Sarvashtakavarga adds the seven planetary rows. Higher totals suggest signs that carry more support for the matters they rule; they are a map, not a verdict.',
              style: sansStyle(11.5, color: p.inkSoft, height: 1.4),
            ),
          ],
        ),
      ),
      InfoNote(
        'Ashtakavarga follows Parashara\'s benefic-place tables as given in Narasimha Rao\'s Vedic Astrology: An Integrated Approach and PyJHora. The three test charts in this project match PyJHora\'s BAV and SAV exactly.',
        margin: const EdgeInsets.fromLTRB(4, 10, 4, 8),
      ),
    ];
  }
}

String _stamp(int ms) {
  final c = Tithi.local(ms);
  return '${c.day} ${lGregMonthShort(c.month - 1)}, ${two(c.hour)}:${two(c.minute)}';
}

// ------------------------------------------------------------- empty state
class _EmptyJathagam extends StatelessWidget {
  const _EmptyJathagam({required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const PageTitle(title: 'Jathagam', subtitle: 'Your birth chart, dasha and transits'),
        NightPanel(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: SizedBox(
                  width: 150,
                  height: 150,
                  child: CustomPaint(painter: _EmptyChartPainter(p)),
                ),
              ),
              const SizedBox(height: 16),
              Txt('Your jathagam, read from the sky at birth', style: displayStyle(28, color: p.onNight, height: 1.05)),
              const SizedBox(height: 8),
              Txt(
                'Add your birth date, time and place. Vakya Naal computes your Lagna, Rasi and Navamsa charts, planetary positions, Vimshottari dasha and a guide to today\'s transits — all offline.',
                style: sansStyle(13, color: p.nightSoft, height: 1.5),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                'Add birth details',
                key: const ValueKey('set_birth_details'),
                icon: Icons.add_rounded,
                tone: p.saffron,
                onTap: () => showBirthDialog(context, c),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        _FeatureCard(
          icon: Icons.grid_view_rounded,
          tone: 'gold',
          title: 'Rasi & Navamsa charts',
          body: 'South Indian charts, nine grahas with degree, nakshatra pada, house and dignity.',
        ),
        _FeatureCard(
          icon: Icons.timelapse_rounded,
          tone: 'teal',
          title: 'Vimshottari dasha in three levels',
          body: 'Maha, antar and pratyantar periods with the running period highlighted and its end dates.',
        ),
        _FeatureCard(
          icon: Icons.auto_awesome_rounded,
          tone: 'indigo',
          title: 'Gochara, Sade Sati & Ashtakavarga',
          body: 'Today\'s transits from your Chandra rasi, the Sade Sati phase and Sarvashtakavarga points by sign.',
        ),
        const SizedBox(height: 4),
        InfoNote(
          'Calculations use the Vakya (Vakyakarana) model: nirayana longitudes from the Kali ahargana tables, Vakya sunrise and udayamana Lagna, as in Vakyakarana with Laghuprakasika by Sundararaja.',
          margin: const EdgeInsets.fromLTRB(4, 4, 4, 8),
        ),
      ],
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.icon, required this.tone, required this.title, required this.body});
  final IconData icon;
  final String tone;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: p.softFor(tone), borderRadius: BorderRadius.circular(13)),
            child: Icon(icon, size: 20, color: p.strongFor(tone)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Txt(title, style: sansStyle(14, color: p.ink, weight: FontWeight.w700)),
                const SizedBox(height: 2),
                Txt(body, style: sansStyle(12, color: p.inkSoft, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChartPainter extends CustomPainter {
  _EmptyChartPainter(this.p);
  final Palette p;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 4;
    final line = Paint()
      ..color = p.onNight.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final rr = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14));
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRRect(rr, line);
    for (var i = 1; i < 4; i++) {
      final x = cell * i;
      final y = cell * i;
      // Outer cells only: centre 2x2 stays open.
      canvas.drawLine(Offset(x, 0), Offset(x, cell), line);
      canvas.drawLine(Offset(x, size.height - cell), Offset(x, size.height), line);
      canvas.drawLine(Offset(0, y), Offset(cell, y), line);
      canvas.drawLine(Offset(size.width - cell, y), Offset(size.width, y), line);
    }
    canvas.restore();
    // A few planets in their houses, and the Lagna in gold.
    void dot(int sign, Color c, double r) {
      const layout = _southLayout;
      final idx = layout.indexOf(sign);
      final row = idx ~/ 4, col = idx % 4;
      canvas.drawCircle(Offset(col * cell + cell / 2, row * cell + cell / 2), r, Paint()..color = c);
    }

    dot(0, p.onNight.withValues(alpha: 0.8), 5);
    dot(1, p.saffron, 6);
    dot(2, p.onNight.withValues(alpha: 0.6), 4);
    dot(5, p.onNight.withValues(alpha: 0.8), 5);
    dot(6, p.saffron, 5);
    dot(8, p.onNight.withValues(alpha: 0.6), 4);
    dot(9, p.onNight.withValues(alpha: 0.8), 5);
    dot(11, p.onNight.withValues(alpha: 0.6), 4);
    // Lagna ring.
    final la = 6;
    final li = _southLayout.indexOf(la);
    final lr = li ~/ 4, lc = li % 4;
    canvas.drawCircle(
      Offset(lc * cell + cell / 2, lr * cell + cell / 2),
      cell * 0.34,
      Paint()
        ..color = p.saffron
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 10, Paint()..color = p.saffron.withValues(alpha: 0.25));
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 5, Paint()..color = p.saffron);
  }

  @override
  bool shouldRepaint(_EmptyChartPainter old) => old.p != p;
}

// ---------------------------------------------------------------- components
class _SegPill extends StatelessWidget {
  const _SegPill(this.label, {super.key, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? p.ink : p.cardBg,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? p.ink : p.line),
        ),
        child: Txt(
          label,
          style: sansStyle(13, weight: FontWeight.w600, color: selected ? p.paper : p.inkSoft),
        ),
      ),
    );
  }
}

class _NightToggle extends StatelessWidget {
  const _NightToggle({
    required this.left,
    required this.right,
    required this.rightSelected,
    required this.onChanged,
    required this.leftKey,
    required this.rightKey,
  });
  final String left;
  final String right;
  final bool rightSelected;
  final ValueChanged<bool> onChanged;
  final Key leftKey;
  final Key rightKey;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget item(String label, bool selected, VoidCallback onTap, Key key) => GestureDetector(
          key: key,
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? p.onNight : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Txt(
              label,
              style: sansStyle(11.5, weight: FontWeight.w700, color: selected ? p.night : p.nightSoft),
            ),
          ),
        );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: p.onNight.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: p.onNight.withValues(alpha: 0.18)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            item(left, !rightSelected, () => onChanged(false), leftKey),
            item(right, rightSelected, () => onChanged(true), rightKey),
          ],
        ),
      ),
    );
  }
}

class _SouthChart extends StatelessWidget {
  const _SouthChart({required this.labels, required this.lagnaSign, required this.title, required this.subtitle});
  final List<List<String>> labels;
  final int lagnaSign;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final grid = Column(
      children: [
        for (var row = 0; row < 4; row++)
          Expanded(
            child: Row(
              children: [
                for (var col = 0; col < 4; col++)
                  Expanded(
                    child: _cell(p, _southLayout[row * 4 + col]),
                  ),
              ],
            ),
          ),
      ],
    );
    return AspectRatio(
      aspectRatio: 1.0,
      child: Stack(
        children: [
          Positioned.fill(child: grid),
          Center(
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 0.5,
              child: Container(
                margin: const EdgeInsets.all(2),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF121831),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.onNight.withValues(alpha: 0.2)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Txt(title, style: displayStyle(26, color: p.onNight, height: 1.0)),
                    const SizedBox(height: 3),
                    Txt(
                      subtitle,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: sansStyle(10.5, color: p.nightSoft, weight: FontWeight.w600, height: 1.25),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cell(Palette p, int sign) {
    if (sign < 0) return const SizedBox.shrink();
    final names = labels[sign];
    return Container(
      key: ValueKey('chart_cell_$sign'),
      margin: const EdgeInsets.all(2),
      padding: const EdgeInsets.fromLTRB(5, 3, 4, 3),
      decoration: BoxDecoration(
        color: sign == lagnaSign ? p.onNight.withValues(alpha: 0.06) : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: sign == lagnaSign ? p.saffron.withValues(alpha: 0.75) : p.onNight.withValues(alpha: 0.14),
          width: sign == lagnaSign ? 1.2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Txt(L10n.isTa ? signShortTa[sign] : signShort[sign], style: sansStyle(8.5, color: sign == lagnaSign ? p.saffron : p.nightSoft, weight: FontWeight.w600)),
          const SizedBox(height: 1),
          Expanded(
            child: Wrap(
              spacing: 4,
              runSpacing: 0,
              children: [
                for (final n in names)
                  Txt(
                    grahaLetter(n),
                    style: sansStyle(11.5, color: n == 'Lagna' ? p.saffron : p.onNight, weight: FontWeight.w700, height: 1.2),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanetRow extends StatelessWidget {
  const _PlanetRow({required this.planet, required this.p});
  final PlanetPlacement planet;
  final Palette p;

  @override
  Widget build(BuildContext context) {
    final tone = planet.index == 1
        ? 'teal'
        : (planet.index == 4
            ? 'gold'
            : (planet.index == 6
                ? 'indigo'
                : (planet.index >= 7 ? 'bad' : 'gold')));
    return Padding(
      key: ValueKey('planet_${planet.key}'),
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GrahaBadge(letter: grahaLetter(planet.name), tone: tone, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Txt(lLord(planet.name), maxLines: 1, overflow: TextOverflow.ellipsis, style: sansStyle(14, color: p.ink, weight: FontWeight.w700)),
                    ),
                    if (!L10n.isTa) ...[
                      const SizedBox(width: 5),
                      Flexible(
                        child: Txt(planet.english, maxLines: 1, overflow: TextOverflow.ellipsis, style: sansStyle(11, color: p.inkSoft)),
                      ),
                    ],
                    if (planet.retrograde) ...[
                      const SizedBox(width: 6),
                      Pill('Retro', tone: 'bad', dense: true, fontSize: 9.5),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Txt(
                  '${planet.rasi} ${planet.degreeText} · ${lDignity(planet.dignity == 'Chaya graha' ? 'Shadow graha' : planet.dignity)}',
                  style: sansStyle(12.5, color: p.ink, weight: FontWeight.w500),
                ),
                Txt(
                  L10n.isTa
                      ? '${planet.nakshatraName} · ${lPada(planet.pada)}'
                      : '${planet.nakshatraName} · ${nakshatraScript(planet.nakshatra)} · pada ${planet.pada}',
                  style: sansStyle(11, color: p.inkSoft, height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Pill(L10n.isTa ? '${planet.house}-ம் வீடு' : 'H${planet.house}', tone: 'neutral', dense: true, fontSize: 11),
              if (!L10n.isTa) ...[
                const SizedBox(height: 4),
                Txt(planet.script, style: tamilStyle(10.5, color: p.inkSoft)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _MahaRow extends StatelessWidget {
  const _MahaRow({
    super.key,
    required this.maha,
    required this.isCurrent,
    required this.isExpanded,
    required this.nowMs,
    required this.p,
    required this.onTap,
  });

  final DashaNode maha;
  final bool isCurrent;
  final bool isExpanded;
  final int nowMs;
  final Palette p;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final years = ((maha.endMs - maha.startMs) / (Vimshottari.siderealYearDays * 86400000.0)).round();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
        decoration: BoxDecoration(
          color: isCurrent ? p.paperDeep : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            GrahaBadge(letter: grahaLetter(maha.lord), tone: isCurrent ? 'gold' : 'neutral', size: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Txt(maha.lord, style: sansStyle(14.5, color: p.ink, weight: FontWeight.w700)),
                      const SizedBox(width: 6),
                      Txt(L10n.isTa ? '$years ஆ.' : '$years y', style: sansStyle(11, color: p.inkSoft, weight: FontWeight.w500)),
                      if (isCurrent) ...[
                        const SizedBox(width: 6),
                        Pill('Now', tone: 'good', dense: true, fontSize: 9.5),
                      ],
                    ],
                  ),
                  const SizedBox(height: 1),
                  Txt(
                    '${dateDMonY(maha.startMs)} → ${dateDMonY(maha.endMs)}',
                    style: sansStyle(11.5, color: p.inkSoft),
                  ),
                ],
              ),
            ),
            Icon(isExpanded ? Icons.expand_less_rounded : Icons.expand_more_rounded, size: 20, color: p.inkSoft),
          ],
        ),
      ),
    );
  }
}

class _AntarList extends StatelessWidget {
  const _AntarList({required this.maha, required this.nowMs, required this.p});
  final DashaNode maha;
  final int nowMs;
  final Palette p;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 6, 10),
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: p.gold.withValues(alpha: 0.4), width: 2)),
        ),
        padding: const EdgeInsets.only(left: 12),
        child: Column(
          children: [
            for (final a in maha.children)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: a.contains(nowMs) ? p.gold : p.lineStrong,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Txt(
                            trArgs('{lord} antardasha', {'lord': lLord(a.lord)}),
                            style: sansStyle(12.5, color: a.contains(nowMs) ? p.ink : p.inkSoft, weight: a.contains(nowMs) ? FontWeight.w700 : FontWeight.w500),
                          ),
                          Txt(
                            '${dateDMonY(a.startMs)} → ${dateDMonY(a.endMs)}',
                            style: sansStyle(10.5, color: p.inkSoft),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FactorLine extends StatelessWidget {
  const _FactorLine({required this.phrase, required this.good});
  final String phrase;
  final bool good;

  @override
  Widget build(BuildContext context) {
    const goodColor = Color(0xFF8BE0B4);
    const badColor = Color(0xFFFFA28F);
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(good ? Icons.check_circle_rounded : Icons.error_outline_rounded, size: 15, color: good ? goodColor : badColor),
          const SizedBox(width: 7),
          Expanded(child: Txt(phrase, style: sansStyle(12.5, color: const Color(0xFFF3EDE0), height: 1.35))),
        ],
      ),
    );
  }
}

class _TransitRow extends StatelessWidget {
  const _TransitRow({required this.index, required this.nowMs, required this.p});
  final int index;
  final int nowMs;
  final Palette p;

  @override
  Widget build(BuildContext context) {
    final t = Tithi.instance;
    final key = planetKeys[index];
    final sign = t.grahaSignAt(key, nowMs);
    final next = t.nextTransit(key, nowMs);
    final retro = t.retrogradeNow(key, nowMs);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          GrahaBadge(letter: grahaLetter(planetTamilNames[index]), tone: 'gold', size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 5,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Txt(lLord(planetTamilNames[index]), style: sansStyle(13.5, color: p.ink, weight: FontWeight.w700)),
                    Txt(trArgs('in {rasi}', {'rasi': lRasi(sign)}), style: sansStyle(12, color: p.inkSoft)),
                    if (retro) Pill('Retro', tone: 'bad', dense: true, fontSize: 9.5),
                  ],
                ),
                if (next != null)
                  Txt(
                    trArgs('next → {rasi} · {date}', {'rasi': lRasi(next.$1), 'date': dateDMonY(next.$2)}),
                    style: sansStyle(11.5, color: p.inkSoft),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          if (!L10n.isTa) Txt(rasiTamil[sign], style: tamilStyle(11, color: p.inkSoft)),
        ],
      ),
    );
  }
}

class _AvLegend extends StatelessWidget {
  const _AvLegend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Txt(label, style: sansStyle(10.5, color: p.inkSoft, weight: FontWeight.w500)),
      ],
    );
  }
}
