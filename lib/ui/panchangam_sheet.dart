import 'package:material_ui/material_ui.dart';

import '../core/dinam_controller.dart';
import '../core/festivals.dart';
import '../core/jyotisha.dart';
import '../core/l10n.dart';
import '../core/models.dart';
import '../core/names.dart';
import '../core/panchangam.dart';
import '../core/tithi.dart';
import 'display.dart';
import 'kit.dart';
import 'palette.dart';
import 'widgets.dart';
import 'txt.dart';

/// Full panchangam for a day: both sunrise and sunset readings, kalam,
/// Abhijit, Brahma muhurta, good windows and the 16-part Gowri panchangam.
Future<void> showPanchangamSheet(BuildContext context, DinamController c, {int? dayMs}) {
  return showSheet<void>(
    context,
    builder: (ctx) => _PanchangamSheet(controller: c, dayMs: dayMs ?? c.nowMs),
  );
}

class _PanchangamSheet extends StatefulWidget {
  const _PanchangamSheet({required this.controller, required this.dayMs});
  final DinamController controller;
  final int dayMs;

  @override
  State<_PanchangamSheet> createState() => _PanchangamSheetState();
}

class _PanchangamSheetState extends State<_PanchangamSheet> {
  bool _sunset = true;

  Future<void> _addToVratham(BuildContext context, DinamController c, Mark m, int dayTithi) async {
    final name = m.name;
    if (c.prefs.observances.any((o) => o.name == name)) {
      showToast(context, tr('Already in Vratham'));
      return;
    }
    final tithis = switch (m.id) {
      'BULL' => [13, 28],
      'EKADASI' || 'VAIKUNTA_EKADASI' => [11, 26],
      'MOON_FULL' || 'CHITRA_POURNAMI' => [15],
      'MOON_NEW' || 'THAI_AMAVASAI' => [30],
      _ => [dayTithi],
    };
    final o = Observance(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      tithis: [...tithis]..sort(),
      wallpaperUri: '',
      restoreUri: '',
      enabled: true,
    );
    await c.addObservance(o);
    if (context.mounted) showToast(context, tr('Added to Vratham'));
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = widget.controller;
    final t = Tithi.instance;
    final day = widget.dayMs;
    final sunrise = t.sunriseFor(day, c.lat, c.lon);
    final sunset = t.sunsetFor(day, c.lat, c.lon);
    final nextSunrise = t.sunriseFor(sunset + 12 * 3600000, c.lat, c.lon);
    final prevSunset = t.sunsetFor(sunrise - 86400000, c.lat, c.lon);
    final moment = _sunset ? sunset : sunrise;
    final th = t.at(moment);
    final nak = t.nakshatraAt(moment);
    final yoga = t.yogaAt(moment);
    final karana = t.karanaAt(moment);
    final md = Festivals.instance.monthAndDay(sunrise, c.lat, c.lon);
    final marks = Festivals.instance.forDay(day, c.lat, c.lon, sunset);
    final (rk, yk, kk) = Panchangam.instance.kalam(day, sunrise, sunset);
    final abhijit = Panchangam.instance.abhijit(sunrise, sunset);
    final abhijitOn = Tithi.local(day).weekday != 3;
    final brahma = Panchangam.instance.brahmaMuhurta(sunrise, prevSunset);
    final gowri = Panchangam.instance.gowri(day, sunrise, sunset, nextSunrise);
    final good = Panchangam.instance.goodWindows(day, sunrise, sunset, nextSunrise, prevSunset);

    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: sheetWidth(context, 0.95), maxHeight: MediaQuery.sizeOf(context).height * 0.92),
          child: Container(
            margin: const EdgeInsets.only(top: 24),
            decoration: BoxDecoration(
              color: p.paper,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              border: Border.all(color: p.line),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 14, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Txt('Panchangam', style: displayStyle(30, color: p.ink, height: 1.0)),
                            const SizedBox(height: 2),
                            Txt(
                              '${dateLong(day)} · ${lTamilMonth(md.$1)} ${md.$2}',
                              style: sansStyle(12.5, color: p.inkSoft),
                            ),
                          ],
                        ),
                      ),
                      GhostButton('Close', dense: true, onTap: () => Navigator.of(context).pop()),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Txt(
                              _sunset ? 'Reading at sunset' : 'Reading at sunrise',
                              style: labelStyle(13.5, color: p.ink),
                            ),
                            _MiniToggle(
                              left: 'Sunrise',
                              right: 'Sunset',
                              rightSelected: _sunset,
                              onChanged: (v) => setState(() => _sunset = v),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        NightPanel(
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                          margin: const EdgeInsets.only(bottom: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Txt(
                                            t.bareName(th[0]),
                                            style: displayStyle(40, color: p.onNight, height: 1.0),
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Txt(
                                          L10n.isTa
                                              ? '${pakshaName(th[0])} · ${pakshaEnglish(th[0])}'
                                              : '${t.scriptName(th[0])} · ${pakshaName(th[0])}',
                                          style: tamilStyle(14, color: p.onNight),
                                        ),
                                        const SizedBox(height: 10),
                                        Txt(
                                          '${hm(th[1])} → ${hm(th[2])}',
                                          style: sansStyle(13, color: p.nightSoft, weight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  ),
                                  MoonDisc(
                                    illumination: t.moonPhaseAt(moment).$1,
                                    waning: t.moonPhaseAt(moment).$2,
                                    size: 78,
                                    shadow: const Color(0xFF33223F),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              _NightLedger(rows: [
                                (
                                  tr('Tithi'),
                                  L10n.isTa
                                      ? t.label(th[0])
                                      : '${t.label(th[0])} · ${t.scriptName(th[0])}',
                                ),
                                (
                                  tr('Nakshatra'),
                                  L10n.isTa
                                      ? '${lNak(nak)} · ${lPada(t.nakshatraPadaAt(moment))}'
                                      : '${nakshatraNames[nak]} · ${nakshatraScript(nak)} · pada ${t.nakshatraPadaAt(moment)}',
                                ),
                                (tr('Yoga'), lYoga(yoga)),
                                (tr('Karana'), karanaNameOf(karana)),
                              ]),
                            ],
                          ),
                        ),
                        SurfaceCard(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Txt('Sun & sky', style: displayStyle(21, color: p.ink, height: 1.05)),
                              const SizedBox(height: 6),
                              LedgerRow(label: 'Sunrise', value: hm(sunrise), icon: Icons.wb_twilight_rounded, dense: true),
                              LedgerRow(label: 'Sunset', value: hm(sunset), icon: Icons.nights_stay_rounded, dense: true),
                              LedgerRow(label: 'Abhijit', value: abhijitOn ? spanText(abhijit) : '—', icon: Icons.bolt_rounded, dense: true, sub: '8th of the 15 daytime muhurtas (midday ± 1/30 of the day); not on Wednesdays'),
                              LedgerRow(label: 'Brahma muhurta', value: spanText(brahma), icon: Icons.auto_awesome_rounded, dense: true, sub: 'Last two of the 15 night muhurtas before sunrise'),
                            ],
                          ),
                        ),
                        SurfaceCard(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Txt('Kalam', style: displayStyle(21, color: p.ink, height: 1.05)),
                              const SizedBox(height: 2),
                              Txt('Avoid beginning anything important in these windows.', style: sansStyle(12, color: p.inkSoft)),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(child: _KalamTile(name: 'Rahu kalam', span: rk, tone: 'bad', icon: Icons.block_rounded)),
                                  const SizedBox(width: 8),
                                  Expanded(child: _KalamTile(name: 'Yamagandam', span: yk, tone: 'gold', icon: Icons.timelapse_rounded)),
                                  const SizedBox(width: 8),
                                  Expanded(child: _KalamTile(name: 'Kuligai', span: kk, tone: 'indigo', icon: Icons.hourglass_bottom_rounded)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SurfaceCard(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Txt('Good windows', style: displayStyle(21, color: p.ink, height: 1.05)),
                              const SizedBox(height: 2),
                              Txt('Good Gowri periods, Abhijit and Brahma muhurta, with Rahu kalam, Yamagandam and Kuligai cut out.', style: sansStyle(12, color: p.inkSoft, height: 1.35)),
                              const SizedBox(height: 8),
                              for (final s in good)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 5),
                                  child: Row(
                                    children: [
                                      Container(width: 8, height: 8, decoration: BoxDecoration(color: p.good, shape: BoxShape.circle)),
                                      const SizedBox(width: 9),
                                      Expanded(child: Txt(lSpanName(s.name), style: sansStyle(13.5, color: p.ink, weight: FontWeight.w600))),
                                      Txt(spanText(s), style: sansStyle(13, color: p.inkSoft)),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        SurfaceCard(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Txt('Gowri panchangam', style: displayStyle(21, color: p.ink, height: 1.05)),
                              const SizedBox(height: 2),
                              Txt('Eight parts of the day, eight of the night. Auspicious names are marked.', style: sansStyle(12, color: p.inkSoft)),
                              const SizedBox(height: 10),
                              _GowriGrid(spans: gowri.sublist(0, 8), p: p),
                              const SizedBox(height: 10),
                              Txt('Night', style: labelStyle(12.5, color: p.inkSoft, strong: true)),
                              const SizedBox(height: 4),
                              _GowriGrid(spans: gowri.sublist(8, 16), p: p),
                            ],
                          ),
                        ),
                        if (marks.isNotEmpty)
                          SurfaceCard(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Txt('On this day', style: displayStyle(21, color: p.ink, height: 1.05)),
                                const SizedBox(height: 4),
                                for (final m in marks)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 5),
                                    child: Row(
                                      children: [
                                        Icon(festivalIcon(m.id), size: 18, color: toneColor(p, m.tone)),
                                        const SizedBox(width: 9),
                                        Expanded(
                                          child: Txt(
                                            m.name,
                                            style: sansStyle(14, color: p.ink, weight: m.major ? FontWeight.w700 : FontWeight.w500),
                                          ),
                                        ),
                                        if (m.major) ...[
                                          Pill('Festival', tone: 'gold', dense: true, fontSize: 11),
                                          const SizedBox(width: 6),
                                        ] else
                                          const SizedBox(width: 6),
                                        GestureDetector(
                                          key: ValueKey('add_mark_${m.id}'),
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () => _addToVratham(context, c, m, th[0]),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                            decoration: BoxDecoration(
                                              color: p.paperDeep,
                                              borderRadius: BorderRadius.circular(14),
                                              border: Border.all(color: p.line),
                                            ),
                                            child: Txt('+ Vratham', style: sansStyle(10.5, color: p.inkSoft, weight: FontWeight.w600)),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        InfoNote(
                          trArgs(
                            'Tithi, nakshatra, yoga and karana are read from Vakya (Vakyakarana) nirayana longitudes — Kali ahargana, Bhupajna and the Moon table. Sunrise and sunset are the Vakya times for {place} (06:00 / 18:00 local mean time ± half Cara + Bhujantara).',
                            {'place': c.prefs.locName},
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniToggle extends StatelessWidget {
  const _MiniToggle({required this.left, required this.right, required this.rightSelected, required this.onChanged});
  final String left;
  final String right;
  final bool rightSelected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget item(String label, bool selected, VoidCallback onTap, Key key) {
      return GestureDetector(
        key: key,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? p.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Txt(label, style: sansStyle(12, weight: FontWeight.w600, color: selected ? p.paper : p.inkSoft)),
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: p.paperDeep, borderRadius: BorderRadius.circular(24), border: Border.all(color: p.line)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            item(left, !rightSelected, () => onChanged(false), const ValueKey('panchanga_sunrise')),
            item(right, rightSelected, () => onChanged(true), const ValueKey('panchanga_sunset')),
          ],
        ),
      ),
    );
  }
}

class _NightLedger extends StatelessWidget {
  const _NightLedger({required this.rows});
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 84,
                  child: Txt(rows[i].$1, style: sansStyle(12, color: p.nightSoft, weight: FontWeight.w500)),
                ),
                Expanded(
                  child: Txt(rows[i].$2, style: sansStyle(14, color: p.onNight, weight: FontWeight.w600, height: 1.3)),
                ),
              ],
            ),
          ),
          if (i < rows.length - 1) Divider(height: 1, thickness: 1, color: p.onNight.withValues(alpha: 0.1)),
        ],
      ],
    );
  }
}

class _KalamTile extends StatelessWidget {
  const _KalamTile({required this.name, required this.span, required this.tone, required this.icon});
  final String name;
  final Span span;
  final String tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
      decoration: BoxDecoration(color: p.softFor(tone), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: p.strongFor(tone)),
          const SizedBox(height: 8),
          Txt(name, style: sansStyle(11.5, color: p.inkSoft, weight: FontWeight.w600)),
          const SizedBox(height: 2),
          Txt('${hmShort(span.start)} – ${hmShort(span.end)}', style: sansStyle(12.5, color: p.ink, weight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _GowriGrid extends StatelessWidget {
  const _GowriGrid({required this.spans, required this.p});
  final List<Span> spans;
  final Palette p;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < spans.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Panchangam.instance.isAuspicious(spans[i].name) ? p.good : p.lineStrong,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 78,
                  child: Txt(
                    lGowri(spans[i].name),
                    style: sansStyle(12.5, color: p.ink, weight: Panchangam.instance.isAuspicious(spans[i].name) ? FontWeight.w700 : FontWeight.w400),
                  ),
                ),
                Expanded(
                  child: Txt(
                    '${hmShort(spans[i].start)} – ${hmShort(spans[i].end)}',
                    style: sansStyle(12, color: p.inkSoft),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
