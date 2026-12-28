import 'package:material_ui/material_ui.dart';

import '../core/dinam_controller.dart';
import '../core/formats.dart';
import '../core/l10n.dart';
import '../core/panchangam.dart';
import '../core/tithi.dart';
import 'display.dart';
import 'kit.dart';
import 'palette.dart';
import 'txt.dart';

/// Muhurta: auspicious windows for a day, computed from sunrise/sunset,
/// Gowri panchangam and the kalam windows.
class MuhurtaScreen extends StatefulWidget {
  const MuhurtaScreen({super.key, required this.controller});
  final DinamController controller;

  @override
  State<MuhurtaScreen> createState() => _MuhurtaScreenState();
}

class _MuhurtaScreenState extends State<MuhurtaScreen> {
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = widget.controller;
    final t = Tithi.instance;
    final nowMs = c.nowMs;
    final ms = Tithi.dayStartOf(nowMs) + _offset * 86400000 + 12 * 3600000;
    final sunrise = t.sunriseFor(ms, c.lat, c.lon);
    final sunset = t.sunsetFor(ms, c.lat, c.lon);
    final nextSunrise = t.sunriseFor(sunset + 12 * 3600000, c.lat, c.lon);
    final prevSunset = t.sunsetFor(sunrise - 86400000, c.lat, c.lon);
    final pn = Panchangam.instance;
    final good = pn.goodWindows(ms, sunrise, sunset, nextSunrise, prevSunset);
    final (rk, yk, kk) = pn.kalam(ms, sunrise, sunset);
    final abhijit = pn.abhijit(sunrise, sunset);
    final abhijitOn = Tithi.local(ms).weekday != 3;
    final brahma = pn.brahmaMuhurta(sunrise, prevSunset);
    final gowri = pn.gowri(ms, sunrise, sunset, nextSunrise);
    final liveNow = _offset == 0;
    final tithi = t.at(sunset)[0];
    final nak = t.nakshatraAt(sunrise);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        BackHeader(
          title: 'Muhurta',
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
              _Arrow(icon: Icons.chevron_left_rounded, key: const ValueKey('muhurta_prev'), onTap: () => setState(() => _offset -= 1)),
              const SizedBox(width: 6),
              _Arrow(icon: Icons.chevron_right_rounded, key: const ValueKey('muhurta_next'), onTap: () => setState(() => _offset += 1)),
            ],
          ),
        ),
        NightPanel(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Txt('Auspicious windows', style: displayStyle(30, color: p.onNight, height: 1.02)),
              const SizedBox(height: 3),
              Txt(
                trArgs(
                  'Between sunrise {rise} and sunset {set}. Good Gowri periods, Abhijit and Brahma muhurta, with Rahu kalam, Yamagandam and Kuligai cut out.',
                  {'rise': hm(sunrise), 'set': hm(sunset)},
                ),
                style: sansStyle(12.5, color: p.nightSoft, height: 1.4),
              ),
              const SizedBox(height: 12),
              if (good.isEmpty)
                Txt('No clean window of five minutes or more today.', style: sansStyle(13, color: p.onNight))
              else
                for (final s in good)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: BoxDecoration(
                      color: p.onNight.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: liveNow && nowMs >= s.start && nowMs <= s.end
                          ? Border.all(color: p.saffron, width: 1.2)
                          : null,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(color: p.onNight.withValues(alpha: 0.12), shape: BoxShape.circle),
                          child: Icon(Icons.wb_sunny_rounded, size: 17, color: p.saffron),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Txt(lSpanName(s.name), style: sansStyle(14.5, color: p.onNight, weight: FontWeight.w700)),
                              const SizedBox(height: 1),
                              Txt(
                                trArgs('{a} – {b} · {min} min', {
                                  'a': hm(s.start),
                                  'b': hm(s.end),
                                  'min': '${((s.end - s.start) / 60000).round()}',
                                }),
                                style: sansStyle(12, color: p.nightSoft),
                              ),
                            ],
                          ),
                        ),
                        if (liveNow && nowMs >= s.start && nowMs <= s.end) Pill('Now', tone: 'night', filled: false, dense: true, fontSize: 11),
                      ],
                    ),
                  ),
              const SizedBox(height: 4),
              Txt(
                trArgs('Tithi {tithi} · {nak} nakshatra', {
                  'tithi': t.bareName(tithi),
                  'nak': lNak(nak),
                }),
                style: sansStyle(12, color: p.nightSoft),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        SectionHead(
          title: 'Avoid for beginnings',
          subtitle: 'Kalam windows and the two anchor muhurtas',
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
        ),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            children: [
              LedgerRow(label: 'Rahu kalam', value: spanText(rk), icon: Icons.block_rounded, valueColor: p.bad, dense: true),
              LedgerRow(label: 'Yamagandam', value: spanText(yk), icon: Icons.timelapse_rounded, dense: true),
              LedgerRow(label: 'Kuligai', value: spanText(kk), icon: Icons.hourglass_bottom_rounded, dense: true),
              LedgerRow(label: 'Abhijit', value: abhijitOn ? spanText(abhijit) : '—', icon: Icons.bolt_rounded, sub: '8th of the 15 daytime muhurtas (midday ± 1/30 of the day); not on Wednesdays', dense: true),
              LedgerRow(label: 'Brahma muhurta', value: spanText(brahma), icon: Icons.auto_awesome_rounded, sub: 'Best for study, japa and starting the day', dense: true),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SectionHead(
          title: 'Gowri panchangam',
          subtitle: 'Day and night, eight parts each · auspicious names in bold',
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
        ),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Txt(trArgs('Day · {rise} – {set}', {'rise': hm(sunrise), 'set': hm(sunset)}), style: labelStyle(12, color: p.inkSoft, strong: true)),
              const SizedBox(height: 4),
              _GowriList(spans: gowri.sublist(0, 8), p: p),
              const SizedBox(height: 10),
              Divider(height: 1, thickness: 1, color: p.line),
              const SizedBox(height: 10),
              Txt(trArgs('Night · {set} – {rise}', {'set': hm(sunset), 'rise': hm(nextSunrise)}), style: labelStyle(12, color: p.inkSoft, strong: true)),
              const SizedBox(height: 4),
              _GowriList(spans: gowri.sublist(8, 16), p: p),
            ],
          ),
        ),
        InfoNote(
          'Good windows are the auspicious Gowri periods (Amirtham, Uthi, Labam, Dhanam, Sugam) plus Abhijit and Brahma muhurta, with Rahu kalam, Yamagandam and Kuligai subtracted. This is a daily timing guide, not a full muhurta for weddings or housewarming — those also weigh the lagna and the natal chart.',
          margin: const EdgeInsets.fromLTRB(4, 10, 4, 8),
        ),
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({super.key, required this.icon, required this.onTap});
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

class _GowriList extends StatelessWidget {
  const _GowriList({required this.spans, required this.p});
  final List<Span> spans;
  final Palette p;

  @override
  Widget build(BuildContext context) {
    final pn = Panchangam.instance;
    return Column(
      children: [
        for (final s in spans)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: pn.isAuspicious(s.name) ? p.good : p.lineStrong,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 9),
                SizedBox(
                  width: 86,
                  child: Txt(
                    lGowri(s.name),
                    style: sansStyle(13, color: p.ink, weight: pn.isAuspicious(s.name) ? FontWeight.w700 : FontWeight.w400),
                  ),
                ),
                Expanded(child: Txt('${hmShort(s.start)} – ${hmShort(s.end)}', style: sansStyle(12.5, color: p.inkSoft))),
              ],
            ),
          ),
      ],
    );
  }
}
