import 'package:material_ui/material_ui.dart';

import '../core/astro.dart';
import '../core/dasha.dart';
import '../core/dinam_controller.dart';
import '../core/festivals.dart';
import '../core/formats.dart';
import '../core/jyotisha.dart';
import '../core/l10n.dart';
import '../core/names.dart';
import '../core/panchangam.dart';
import '../core/tithi.dart';
import 'dialogs_extra.dart';
import 'display.dart';
import 'kit.dart';
import 'palette.dart';
import 'panchangam_sheet.dart';
import 'txt.dart';

class TodayTab extends StatelessWidget {
  const TodayTab({super.key, required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    final t = Tithi.instance;
    final nowMs = c.nowMs;
    final local = Tithi.local(nowMs);
    final sunrise = t.sunriseFor(nowMs, c.lat, c.lon);
    final sunset = t.sunsetFor(nowMs, c.lat, c.lon);
    final basisMs = c.basisMoment(nowMs);
    final basisIsSunset = c.prefs.tithiBasis != 'sunrise';
    final th = t.at(basisMs);
    final n = th[0];
    final nak = t.nakshatraAt(basisMs);
    final yoga = t.yogaAt(basisMs);
    final karana = t.karanaAt(basisMs);
    final md = Festivals.instance.monthAndDay(sunrise, c.lat, c.lon);
    final marks = Festivals.instance.forDay(nowMs, c.lat, c.lon, sunset);
    final phase = t.moonPhaseAt(basisMs);
    final weekday = local.weekday % 7;

    final name = c.hasBirth ? c.prefs.birthName : '';
    final themeLabel = c.prefs.themeMode == 'system'
        ? 'AUTO'
        : (c.prefs.themeMode == 'light' ? 'LIGHT' : 'DARK');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ------------------------------------------------------------ header
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 0, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Txt(
                      name.isEmpty ? tr('Vanakkam') : trArgs('Vanakkam, {name}', {'name': lDefault(name)}),
                      style: displayStyle(31, color: p.ink, height: 1.0),
                    ),
                    const SizedBox(height: 4),
                    Txt(
                      '${lWeekdayLongSun(weekday)}, ${local.day} ${lGregMonth(local.month - 1)} ${local.year}',
                      style: sansStyle(12.5, color: p.inkSoft, weight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                key: const ValueKey('theme_toggle'),
                behavior: HitTestBehavior.opaque,
                onTap: c.cycleTheme,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: p.line),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        c.prefs.themeMode == 'dark'
                            ? Icons.dark_mode_rounded
                            : (c.prefs.themeMode == 'light' ? Icons.light_mode_rounded : Icons.brightness_auto_rounded),
                        size: 15,
                        color: p.goldDeep,
                      ),
                      const SizedBox(width: 5),
                      Txt(themeLabel, style: labelStyle(11, color: p.inkSoft, strong: true)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // -------------------------------------------------------------- hero
        NightPanel(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Txt(
                          '${weekdayTamil[weekday]} · ${tamilMonthsTamil[md.$1]} ${md.$2}',
                          style: tamilStyle(13, color: p.nightSoft),
                        ),
                        const SizedBox(height: 2),
                        Txt(
                          '${pakshaName(n)} · ${pakshaEnglish(n)}',
                          style: sansStyle(12.5, color: p.nightSoft, weight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    key: const ValueKey('basis_toggle'),
                    behavior: HitTestBehavior.opaque,
                    onTap: c.toggleBasis,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: p.onNight.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: p.onNight.withValues(alpha: 0.24)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.schedule_rounded, size: 14, color: p.onNight),
                          const SizedBox(width: 5),
                          Txt(
                            basisIsSunset ? tr('At sunset') : tr('At sunrise'),
                            style: sansStyle(12, color: p.onNight, weight: FontWeight.w600),
                          ),
                          const SizedBox(width: 2),
                          Icon(Icons.expand_more_rounded, size: 16, color: p.onNight),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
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
                            t.bareName(n),
                            maxLines: 1,
                            style: displayStyle(56, color: p.onNight, height: 0.98),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Txt(
                          L10n.isTa
                              ? trArgs('{nak} நட்சத்திரம்', {'nak': lNak(nak)})
                              : t.scriptName(n),
                          style: tamilStyle(22, color: p.saffron, weight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  MoonDisc(illumination: phase.$1, waning: phase.$2, size: 96, shadow: const Color(0xFF33223F)),
                ],
              ),
              const SizedBox(height: 12),
              Txt(
                L10n.isTa
                    ? '${lTamilMonth(md.$1)} ${md.$2}  ·  ${lNak(nak)}'
                    : '${tamilMonths[md.$1]} ${md.$2}  ·  ${nakshatraNames[nak]}  ·  ${nakshatraScript(nak)}',
                style: sansStyle(13.5, color: p.onNight, weight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: t.tithiProgressAt(basisMs),
                  minHeight: 5,
                  backgroundColor: p.onNight.withValues(alpha: 0.14),
                  valueColor: AlwaysStoppedAnimation(p.saffron),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Txt(
                      trArgs('Since {t}', {'t': hm(th[1])}),
                      style: sansStyle(11.5, color: p.nightSoft),
                    ),
                  ),
                  Txt(
                    trArgs('Next tithi {t}', {'t': hm(th[2])}),
                    style: sansStyle(11.5, color: p.nightSoft),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (marks.isNotEmpty) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final m in marks.take(3))
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: p.onNight.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(festivalIcon(m.id), size: 13, color: p.saffron),
                            const SizedBox(width: 5),
                            Txt(m.name, style: sansStyle(11.5, color: p.onNight, weight: FontWeight.w600)),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  key: const ValueKey('panchangam_seal'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showPanchangamSheet(context, c),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(color: p.onNight, borderRadius: BorderRadius.circular(22)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Txt('Full panchangam', maxLines: 1, overflow: TextOverflow.ellipsis, style: sansStyle(12.5, color: p.night, weight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.arrow_forward_rounded, size: 15, color: p.night),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // --------------------------------------------------------- week strip
        SizedBox(
          height: 104,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(vertical: 2),
            itemCount: 7,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final dayMs = nowMs + (i - 3) * 86400000;
              final d = Tithi.local(dayMs);
              final wd = d.weekday % 7;
              final isToday = i == 3;
              final daySunset = t.sunsetFor(dayMs, c.lat, c.lon);
              final tn = t.tithiAt(daySunset);
              final dphase = t.moonPhaseAt(daySunset);
              return GestureDetector(
                key: ValueKey('week_day_${i - 3}'),
                behavior: HitTestBehavior.opaque,
                onTap: () => showPanchangamSheet(context, c, dayMs: dayMs),
                child: Container(
                  width: 58,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: isToday ? p.night : p.cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isToday ? p.night : p.line),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Txt(
                        lWeekdayShortSun(wd),
                        style: labelStyle(10.5, color: isToday ? p.nightSoft : p.inkSoft, strong: true),
                      ),
                      Txt(
                        '${d.day}',
                        style: displayStyle(23, color: isToday ? p.onNight : p.ink, height: 1.0),
                      ),
                      MoonDisc(
                        illumination: dphase.$1,
                        waning: dphase.$2,
                        size: 22,
                        glow: false,
                        shadow: isToday ? const Color(0xFF33223F) : p.paperDeep,
                      ),
                      Txt(
                        L10n.isTa
                            ? '${tn <= 15 ? 'சு' : 'கி'}${(tn - 1) % 15 + 1}'
                            : '${pakshaLetter(tn)}${(tn - 1) % 15 + 1}',
                        style: sansStyle(10, color: isToday ? p.onNight : p.inkSoft, weight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),

        // --------------------------------------------------------- panchangam
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Txt('Panchangam', style: displayStyle(23, color: p.ink, height: 1.05)),
                  ),
                  GestureDetector(
                    key: const ValueKey('change_location'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showLocationDialog(context, c),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                      decoration: BoxDecoration(
                        color: p.paperDeep,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: p.line),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.place_rounded, size: 15, color: p.goldDeep),
                          const SizedBox(width: 4),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 118),
                            child: Txt(
                              c.prefs.locName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: labelStyle(12, color: p.ink, strong: true),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(Icons.expand_more_rounded, size: 15, color: p.inkSoft),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              LedgerRow(
                label: 'Tithi',
                value: t.label(n),
                sub: L10n.isTa ? '${pakshaName(n)} · ${pakshaEnglish(n)}' : '${t.scriptName(n)} · ${pakshaEnglish(n)}',
              ),
              LedgerRow(
                label: 'Nakshatra',
                value: lNak(nak),
                sub: L10n.isTa ? lPada(t.nakshatraPadaAt(basisMs)) : '${nakshatraScript(nak)} · pada ${t.nakshatraPadaAt(basisMs)}',
              ),
              LedgerRow(label: 'Yoga', value: lYoga(yoga)),
              LedgerRow(label: 'Karana', value: karanaNameOf(karana)),
              LedgerRow(label: 'Sunrise', value: hm(sunrise), icon: Icons.wb_twilight_rounded),
              LedgerRow(label: 'Sunset', value: hm(sunset), icon: Icons.nights_stay_rounded),
              const SizedBox(height: 6),
              _KalamStrip(palette: p, dayMs: nowMs, sunrise: sunrise, sunset: sunset),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ------------------------------------------------------------- for you
        if (c.hasBirth) _ForYou(controller: c, p: p) else _AddBirthCard(controller: c, p: p),
        const SizedBox(height: 14),

        // ------------------------------------------------------- quick actions
        Row(
          children: [
            Expanded(
              child: _QuickTile(
                key: const ValueKey('quick_muhurta'),
                icon: Icons.wb_sunny_rounded,
                tone: 'gold',
                title: 'Muhurta',
                subtitle: 'Good times',
                onTap: () => c.openOverlay('muhurta'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _QuickTile(
                key: const ValueKey('quick_rasi'),
                icon: Icons.auto_awesome_rounded,
                tone: 'indigo',
                title: 'Rasi phala',
                subtitle: 'All 12 rasis',
                onTap: () => c.openRasi(),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _QuickTile(
                key: const ValueKey('quick_shraddham'),
                icon: Icons.local_florist_rounded,
                tone: 'teal',
                title: 'Shraddham',
                subtitle: 'Dates',
                onTap: () => c.openOverlay('shraddham'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // ----------------------------------------------------- next observance
        _NextObservance(controller: c, p: p),

        InfoNote(
          'Offline and private: every value is computed on this phone from Vakya (Vakyakarana) longitudes, sunrise and Lagna. The app has no INTERNET permission.',
          margin: const EdgeInsets.fromLTRB(4, 6, 4, 8),
        ),
      ],
    );
  }
}

class _KalamStrip extends StatelessWidget {
  const _KalamStrip({required this.palette, required this.dayMs, required this.sunrise, required this.sunset});
  final Palette palette;
  final int dayMs;
  final int sunrise;
  final int sunset;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final (rk, yk, kk) = Panchangam.instance.kalam(dayMs, sunrise, sunset);
    Widget tile(String name, Span s, String tone) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(color: p.softFor(tone), borderRadius: BorderRadius.circular(14)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Txt(name, style: sansStyle(10.5, color: p.inkSoft, weight: FontWeight.w600)),
                const SizedBox(height: 2),
                Txt('${hmShort(s.start)} – ${hmShort(s.end)}', style: sansStyle(11.5, color: p.ink, weight: FontWeight.w700)),
              ],
            ),
          ),
        );
    return Row(
      children: [
        tile('Rahu kalam', rk, 'bad'),
        const SizedBox(width: 6),
        tile('Yamagandam', yk, 'gold'),
        const SizedBox(width: 6),
        tile('Kuligai', kk, 'indigo'),
      ],
    );
  }
}

class _ForYou extends StatelessWidget {
  const _ForYou({required this.controller, required this.p});
  final DinamController controller;
  final Palette p;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = Tithi.instance;
    final nowMs = c.nowMs;
    final natal = c.prefs.natalMoon;
    final natalNak = c.prefs.natalNak;
    final reading = c.todayReading;
    final basisMs = c.basisMoment(nowMs);
    final todayNak = t.nakshatraAt(basisMs);
    final taraNum = (((todayNak - natalNak) + 27) % 27) + 1;
    const taraNames = ['Janma', 'Sampat', 'Vipat', 'Kshema', 'Pratyari', 'Sadhaka', 'Vadha', 'Mitra', 'Atimitra'];
    final tara = taraNames[(taraNum - 1) % 9];
    final steady = const {'Sampat', 'Kshema', 'Sadhaka', 'Mitra', 'Atimitra'}.contains(tara);
    final d = c.prefs.birthMs > 0 ? Dasha.instance.current(c.prefs.birthMs, natalNak, nowMs) : null;
    final eighth = (natal + 7) % 12;
    final windows = t.transitWindows(eighth, nowMs, 1);
    final month = t.moonSignAt(basisMs);

    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Txt('For you today', style: displayStyle(23, color: p.ink, height: 1.05))),
              Pill(trArgs('Chandra in {rasi}', {'rasi': lRasi(natal)}), tone: 'teal', dense: true, fontSize: 11),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              StarDots(reading.stars, size: 9, color: p.gold),
              const SizedBox(width: 8),
              Expanded(
                child: Txt(
                  '${reading.stars}/5 · ${reading.headline}',
                  style: sansStyle(12.5, color: p.inkSoft, weight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Txt(reading.summary, style: sansStyle(14, color: p.ink, height: 1.45)),
          const SizedBox(height: 10),
          for (final f in reading.positives.take(2))
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle_rounded, size: 16, color: p.good),
                  const SizedBox(width: 7),
                  Expanded(child: Txt(f.phrase, style: sansStyle(12.5, color: p.ink, height: 1.35))),
                ],
              ),
            ),
          for (final f in reading.cautions.take(1))
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error_outline_rounded, size: 16, color: p.bad),
                  const SizedBox(width: 7),
                  Expanded(child: Txt(f.phrase, style: sansStyle(12.5, color: p.ink, height: 1.35))),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(color: p.paperDeep, borderRadius: BorderRadius.circular(16)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                LedgerRow(
                  label: 'Tara bala',
                  value: lTara(tara),
                  dense: true,
                  valueColor: steady ? p.good : p.bad,
                  sub: steady ? 'Steady — good for beginnings' : 'Careful — postpone what can wait',
                ),
                LedgerRow(
                  label: 'Moon now',
                  value: trArgs('{rasi} · {ord} from Chandra', {
                    'rasi': lRasi(month),
                    'ord': ordinal((((month - natal) + 12) % 12) + 1),
                  }),
                  dense: true,
                  sub: todayNak == natalNak ? 'Today is your janma star day' : trArgs('Tara counted from {nak}', {'nak': lNak(natalNak)}),
                ),
                if (d != null)
                  LedgerRow(
                    label: 'Dasha',
                    value: '${lLord(d.maha)} · ${lLord(d.antar)}',
                    dense: true,
                    sub: trArgs('Until {date} · {gloss}', {'date': dateDMonY(d.antarEnd), 'gloss': dashaGloss(d.maha)}),
                  ),
                if (windows.isNotEmpty)
                  LedgerRow(
                    label: 'Ashtamam',
                    value: () {
                      final w = windows.first;
                      final live = nowMs >= w.$1 && nowMs <= w.$2;
                      return live
                          ? trArgs('Now, until {t}', {'t': _stamp(w.$2)})
                          : trArgs('Next {a} → {b}', {'a': _stamp(w.$1), 'b': _stamp(w.$2)});
                    }(),
                    dense: true,
                    valueColor: p.vermilion,
                    sub: 'Chandra through the 8th from your rasi',
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GhostButton(
                  'Rasi phala',
                  key: const ValueKey('open_gochara'),
                  icon: Icons.auto_awesome_rounded,
                  dense: true,
                  onTap: () => c.openRasi(rasi: natal),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GhostButton(
                  'Jathagam',
                  key: const ValueKey('open_jathagam'),
                  icon: Icons.grid_view_rounded,
                  dense: true,
                  onTap: () => c.setTab(2),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _stamp(int ms) {
  final c = Tithi.local(ms);
  return '${c.day} ${lGregMonthShort(c.month - 1)}, ${two(c.hour)}:${two(c.minute)}';
}

class _AddBirthCard extends StatelessWidget {
  const _AddBirthCard({required this.controller, required this.p});
  final DinamController controller;
  final Palette p;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: p.indigoPale, borderRadius: BorderRadius.circular(14)),
                child: Icon(Icons.brightness_3_rounded, color: p.indigo, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Txt('Make it yours', style: displayStyle(22, color: p.ink, height: 1.05)),
                    const SizedBox(height: 2),
                    Txt('Add birth details for your jathagam, dasha and daily gochara.', style: sansStyle(12.5, color: p.inkSoft, height: 1.35)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            'Add birth details',
            key: const ValueKey('today_add_birth'),
            icon: Icons.add_rounded,
            onTap: () => showBirthDialog(context, controller),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({super.key, required this.icon, required this.tone, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String tone;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: p.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: p.softFor(tone), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 18, color: p.strongFor(tone)),
            ),
            const SizedBox(height: 10),
            Txt(title, style: sansStyle(13.5, color: p.ink, weight: FontWeight.w700)),
            Txt(subtitle, style: sansStyle(11, color: p.inkSoft)),
          ],
        ),
      ),
    );
  }
}

class _NextObservance extends StatelessWidget {
  const _NextObservance({required this.controller, required this.p});
  final DinamController controller;
  final Palette p;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    if (c.prefs.observances.where((o) => o.enabled && o.tithis.isNotEmpty).isEmpty) {
      return const SizedBox.shrink();
    }
    final next = nextObservance(c.prefs.observances, c.nowMs, c.lat, c.lon);
    if (next == null) return const SizedBox.shrink();
    final (name, dayMs, days) = next;
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      margin: const EdgeInsets.only(bottom: 10),
      onTap: () => c.setTab(3),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: p.patinaPale, borderRadius: BorderRadius.circular(14)),
            child: Icon(Icons.wallpaper_rounded, size: 20, color: p.patina),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Txt('Next observance', style: sansStyle(11.5, color: p.inkSoft, weight: FontWeight.w600)),
                const SizedBox(height: 1),
                Txt(
                    '${tr(name)} · ${days == 0 ? tr('today') : (days == 1 ? tr('tomorrow') : trArgs('in {n} days', {'n': '$days'}))}',
                    style: sansStyle(14.5, color: p.ink, weight: FontWeight.w700)),
                Txt(dateDMonY(dayMs), style: sansStyle(11.5, color: p.inkSoft)),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: p.inkSoft),
        ],
      ),
    );
  }
}
