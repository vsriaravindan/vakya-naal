import 'package:material_ui/material_ui.dart';

import '../core/dinam_controller.dart';
import '../core/formats.dart';
import '../core/jyotisha.dart';
import '../core/l10n.dart';
import '../core/names.dart';
import '../core/tithi.dart';
import 'kit.dart';
import 'palette.dart';
import 'txt.dart';

/// Gochara (transit reading) for all twelve rasis, computed live from the
/// sidereal positions of the nine grahas for any day.
class RasiPhalaScreen extends StatefulWidget {
  const RasiPhalaScreen({super.key, required this.controller});
  final DinamController controller;

  @override
  State<RasiPhalaScreen> createState() => _RasiPhalaScreenState();
}

class _RasiPhalaScreenState extends State<RasiPhalaScreen> {
  int _offset = 0;
  int? _selected;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    _selected = c.focusRasi ?? (c.prefs.natalMoon >= 0 ? c.prefs.natalMoon : Tithi.instance.moonSignAt(c.nowMs));
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = widget.controller;
    final base = c.nowMs;
    final ms = _offset == 0 ? base : Tithi.dayStartOf(base) + _offset * 86400000 + 12 * 3600000;
    final natal = c.prefs.natalMoon;
    final selected = (_selected ?? 0).clamp(0, 11);
    final readings = [for (var r = 0; r < 12; r++) GocharaReading.forRasi(r, ms)];
    final featured = natal >= 0 ? GocharaReading.forRasi(natal, ms) : readings[selected];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        BackHeader(
          title: 'Gochara',
          subtitle: trArgs('{rel} · {date}', {
            'rel': _offset == 0
                ? tr('Today')
                : (_offset == -1
                    ? tr('Yesterday')
                    : (_offset == 1 ? tr('Tomorrow') : dateDMonY(ms))),
            'date': dateDMonY(ms),
          }),
          onBack: c.closeOverlay,
          trailing: Row(
            children: [
              _DayArrow(icon: Icons.chevron_left_rounded, key: const ValueKey('gochara_prev'), onTap: () => setState(() => _offset -= 1)),
              const SizedBox(width: 6),
              _DayArrow(icon: Icons.chevron_right_rounded, key: const ValueKey('gochara_next'), onTap: () => setState(() => _offset += 1)),
            ],
          ),
        ),
        if (natal >= 0) ...[
          NightPanel(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            margin: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Txt('Your rasi · Chandra in', style: sansStyle(11.5, color: p.nightSoft, weight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Txt(lRasi(natal), style: displayStyle(42, color: p.onNight, height: 1.0)),
                          if (!L10n.isTa)
                            Txt(rasiTamil[natal], style: tamilStyle(16, color: p.saffron, weight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        StarDots(featured.stars, size: 11, color: p.saffron, inactive: const Color(0xFF3A466F)),
                        const SizedBox(height: 6),
                        Txt('${featured.stars}/5', style: displayStyle(28, color: p.onNight, height: 1.0)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Txt(featured.headline, style: displayStyle(26, color: p.onNight, height: 1.05)),
                const SizedBox(height: 5),
                Txt(featured.summary, style: sansStyle(13.5, color: p.onNight, height: 1.45)),
                const SizedBox(height: 12),
                for (final f in featured.positives.take(2))
                  _NightFactor(phrase: f.phrase, good: true),
                for (final f in featured.cautions.take(2))
                  _NightFactor(phrase: f.phrase, good: false),
              ],
            ),
          ),
        ] else ...[
          SurfaceCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 18, color: p.goldDeep),
                const SizedBox(width: 8),
                Expanded(
                  child: Txt(
                    'Add your birth details and the reading for your own Chandra rasi appears here first. Until then, every rasi is shown below.',
                    style: sansStyle(12.5, color: p.inkSoft, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
        SectionHead(
          title: 'All twelve rasis',
          subtitle: 'Tap a rasi to see the full transit working',
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
        ),
        for (var r = 0; r < 12; r++)
          _RasiCard(
            rasi: r,
            reading: readings[r],
            expanded: r == selected,
            isNatal: r == natal,
            onTap: () => setState(() => _selected = _selected == r ? null : r),
          ),
        const SizedBox(height: 6),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Txt('How this reading is built', style: displayStyle(21, color: p.ink, height: 1.05)),
              const SizedBox(height: 4),
              Txt(
                'Each graha is favourable in specific houses counted from your rasi (classical gochara, as given in Narasimha Rao\'s Vedic Astrology: An Integrated Approach). Sani, Guru and the nodes weigh most; the fast Moon and Venus only nudge the score. Positions are Vakya nirayana longitudes from the Vakyakarana model.',
                style: sansStyle(12.5, color: p.inkSoft, height: 1.45),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < 9; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(width: 76, child: Txt(lLord(planetTamilNames[i]), style: sansStyle(12.5, color: p.ink, weight: FontWeight.w700))),
                      Expanded(
                        child: Txt(
                          trArgs('favourable in houses {houses}', {'houses': kGocharaGoodHouses[i]!.join(', ')}),
                          style: sansStyle(12, color: p.inkSoft),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(color: p.paperDeep, borderRadius: BorderRadius.circular(10)),
                        child: Txt(trArgs('weight {w}', {'w': kGocharaWeights[i].toStringAsFixed(1)}), style: sansStyle(10, color: p.inkSoft, weight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        InfoNote(
          'Old printed rasi palan ran out after 2027; this reading is calculated from the sky for any date. Move the arrows above to check another day.',
          margin: const EdgeInsets.fromLTRB(4, 4, 4, 8),
        ),
      ],
    );
  }
}

class _NightFactor extends StatelessWidget {
  const _NightFactor({required this.phrase, required this.good});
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

class _DayArrow extends StatelessWidget {
  const _DayArrow({super.key, required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(color: p.cardBg, shape: BoxShape.circle, border: Border.all(color: p.line)),
        child: Icon(icon, size: 20, color: p.ink),
      ),
    );
  }
}

class _RasiCard extends StatelessWidget {
  const _RasiCard({
    required this.rasi,
    required this.reading,
    required this.expanded,
    required this.isNatal,
    required this.onTap,
  });

  final int rasi;
  final GocharaReading reading;
  final bool expanded;
  final bool isNatal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final tone = reading.stars >= 4 ? 'good' : (reading.stars <= 2 ? 'bad' : 'gold');
    return GestureDetector(
      key: ValueKey('rasi_card_$rasi'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: expanded ? p.gold : p.line, width: expanded ? 1.5 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Txt(lRasi(rasi), style: displayStyle(23, color: p.ink, height: 1.05)),
                            ),
                          ),
                          const SizedBox(width: 7),
                          if (!L10n.isTa)
                            Flexible(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 2),
                                child: Txt(rasiTamil[rasi], maxLines: 1, overflow: TextOverflow.ellipsis, style: tamilStyle(12.5, color: p.inkSoft)),
                              ),
                            ),
                        ],
                      ),
                      if (isNatal)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Pill('Your rasi', tone: 'teal', dense: true, fontSize: 10),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                StarDots(reading.stars, size: 7, color: p.strongFor(tone), inactive: p.line),
                const SizedBox(width: 6),
                Icon(expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded, size: 20, color: p.inkSoft),
              ],
            ),
            const SizedBox(height: 3),
            Row(
              children: [
                Expanded(
                  child: Txt(
                    '${reading.headline} — ${reading.summary}',
                    maxLines: expanded ? 4 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: sansStyle(12.5, color: p.inkSoft, height: 1.4),
                  ),
                ),
              ],
            ),
            if (expanded) ...[
              const SizedBox(height: 10),
              Divider(height: 1, thickness: 1, color: p.line),
              const SizedBox(height: 6),
              for (final f in reading.factors)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        f.favourable ? Icons.check_circle_rounded : Icons.remove_circle_outline_rounded,
                        size: 15,
                        color: f.favourable ? p.good : p.bad,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: sansStyle(12.5, color: p.ink, height: 1.35),
                            children: [
                              TextSpan(
                                text: '${f.planetName} · ${lRasi(f.sign)} · ${L10n.isTa ? '${f.house}-ம் வீடு' : 'H${f.house}'}  ',
                                style: sansStyle(12, color: p.inkSoft, weight: FontWeight.w600),
                              ),
                              TextSpan(text: f.phrase),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
