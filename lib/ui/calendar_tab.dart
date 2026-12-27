import 'package:material_ui/material_ui.dart';

import '../core/dinam_controller.dart';
import '../core/festivals.dart';
import '../core/l10n.dart';
import '../core/names.dart';
import '../core/tithi.dart';
import 'display.dart';
import 'kit.dart';
import 'palette.dart';
import 'panchangam_sheet.dart';
import 'share_cards.dart';
import 'txt.dart';

class CalendarTab extends StatefulWidget {
  const CalendarTab({super.key, required this.controller});
  final DinamController controller;

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  int? _selMs;
  String _filter = 'all';
  final Map<int, List<Mark>> _markCache = {};

  DinamController get c => widget.controller;
  Tithi get t => Tithi.instance;

  List<Mark> _marks(int dayMs) {
    final key = dayMs ~/ 86400000;
    return _markCache.putIfAbsent(key, () {
      final sunset = t.sunsetFor(dayMs, c.lat, c.lon);
      return Festivals.instance.forDay(dayMs, c.lat, c.lon, sunset);
    });
  }

  void _shift(int delta) {
    setState(() => _selMs = null);
    c.shiftCalendarMonth(delta);
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final nowMs = c.nowMs;
    final nowLocal = Tithi.local(nowMs);
    final nowYear = nowLocal.year;
    final nowMonth = nowLocal.month - 1;
    final year = c.calYear ?? nowYear;
    final month = c.calMonth ?? nowMonth;
    final todayStart = Tithi.utcMs(nowYear, nowLocal.month, nowLocal.day, 0, 0) - istOffsetMs;
    final today = Tithi.local(todayStart);

    final firstUtc = DateTime.utc(year, month + 1, 1);
    final daysInMonth = DateTime.utc(year, month + 2, 0).day;
    final firstWeekday = firstUtc.weekday % 7; // Sunday = 0
    final firstMs = Tithi.utcMs(year, month + 1, 1, 0, 0) - istOffsetMs;
    final lastMs = firstMs + (daysInMonth - 1) * 86400000;

    final smStartIdx = t.monthAt(t.sunriseFor(firstMs, c.lat, c.lon));
    final smEndIdx = t.monthAt(t.sunriseFor(lastMs, c.lat, c.lon));
    final smStart = L10n.isTa ? tamilMonthsTamil[smStartIdx] : tamilMonths[smStartIdx];
    final smEnd = L10n.isTa ? tamilMonthsTamil[smEndIdx] : tamilMonths[smEndIdx];
    final solarLabel = smStart == smEnd ? smStart : '$smStart – $smEnd';
    final solarTamil = smStartIdx == smEndIdx
        ? tamilMonthsTamil[smStartIdx]
        : '${tamilMonthsTamil[smStartIdx]} – ${tamilMonthsTamil[smEndIdx]}';

    int selMs;
    final keep = _selMs;
    if (keep != null) {
      final sd = Tithi.local(keep);
      if (sd.year == year && sd.month == month + 1) {
        selMs = keep;
      } else {
        selMs = firstMs;
      }
    } else if (year == nowYear && month == nowMonth) {
      selMs = Tithi.utcMs(nowYear, nowLocal.month, nowLocal.day, 0, 0) - istOffsetMs;
    } else {
      selMs = firstMs;
    }
    final selLocal = Tithi.local(selMs);
    final selSunrise = t.sunriseFor(selMs, c.lat, c.lon);
    final selSunset = t.sunsetFor(selMs, c.lat, c.lon);
    final selMarks = _marks(selMs);
    final selTithi = t.tithiAt(selSunset);
    final selNak = t.nakshatraAt(selSunset);
    final selMd = Festivals.instance.monthAndDay(selSunrise, c.lat, c.lon);

    // Highlights: every day with a mark worth showing in the list.
    final highlights = <(int, Mark)>[];
    for (var d = 0; d < daysInMonth; d++) {
      final ms = firstMs + d * 86400000;
      for (final m in _marks(ms)) {
        if (m.major || m.id == 'EKADASI' || m.id == 'BULL' || m.id == 'MOON_FULL' || m.id == 'MOON_NEW') {
          highlights.add((ms, m));
        }
      }
    }

    final shown = highlights.where((e) {
      if (_filter == 'all') return true;
      final tone = e.$2.tone;
      if (_filter == 'festival') return tone == Tone.festival;
      if (_filter == 'fast') return tone == Tone.fast;
      return tone == Tone.moon || tone == Tone.star;
    }).toList();

    final rows = <List<int?>>[];
    var day = 1;
    for (var week = 0; week < 6 && day <= daysInMonth; week++) {
      final row = List<int?>.filled(7, null);
      for (var wd = 0; wd < 7; wd++) {
        if (week == 0 && wd < firstWeekday) continue;
        if (day > daysInMonth) break;
        row[wd] = day;
        day++;
      }
      rows.add(row);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ----------------------------------------------------------- header
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
          child: Row(
            children: [
              _ArrowButton(icon: Icons.chevron_left_rounded, key: const ValueKey('cal_prev'), onTap: () => _shift(-1)),
              Expanded(
                child: Column(
                  children: [
                    Txt(
                      '${lGregMonth(month)} $year',
                      style: displayStyle(32, color: p.ink, height: 1.0),
                    ),
                    const SizedBox(height: 2),
                    Txt(
                      L10n.isTa ? solarLabel : '$solarLabel · $solarTamil',
                      style: tamilStyle(12.5, color: p.inkSoft),
                    ),
                    const SizedBox(height: 4),
                    GhostButton(
                      'Share month',
                      key: const ValueKey('cal_share'),
                      dense: true,
                      icon: Icons.ios_share_rounded,
                      onTap: () => showShareCardSheet(context, c, kind: ShareKind.month, year: year, month: month),
                    ),
                  ],
                ),
              ),
              _ArrowButton(icon: Icons.chevron_right_rounded, key: const ValueKey('cal_next'), onTap: () => _shift(1)),
            ],
          ),
        ),
        if (year != nowYear || month != nowMonth)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Center(
              child: GhostButton(
                'Back to today',
                key: const ValueKey('cal_today'),
                dense: true,
                onTap: () {
                  c.calYear = null;
                  c.calMonth = null;
                  setState(() => _selMs = todayStart);
                  c.shiftCalendarMonth(0);
                },
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Wrap(
            spacing: 7,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              _FilterPill(key: const ValueKey('cal_filter_all'), label: 'All', selected: _filter == 'all', onTap: () => setState(() => _filter = 'all')),
              _FilterPill(key: const ValueKey('cal_filter_festival'), label: 'Festivals', selected: _filter == 'festival', onTap: () => setState(() => _filter = 'festival')),
              _FilterPill(key: const ValueKey('cal_filter_fast'), label: 'Fasting', selected: _filter == 'fast', onTap: () => setState(() => _filter = 'fast')),
              _FilterPill(key: const ValueKey('cal_filter_sky'), label: 'Moon & stars', selected: _filter == 'sky', onTap: () => setState(() => _filter = 'sky')),
            ],
          ),
        ),
        Row(
          children: [
            for (var wd = 0; wd < 7; wd++)
              Expanded(
                child: Center(
                  child: Txt(
                    lWeekdayShortSun(wd).substring(0, 1),
                    style: labelStyle(11.5, color: wd == 0 ? p.vermilion : p.inkSoft, strong: true),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        SurfaceCard(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              for (final row in rows)
                Row(
                  children: [
                    for (final d in row)
                      Expanded(
                        child: d == null
                            ? const SizedBox(height: 70)
                            : _DayCell(
                                day: d,
                                tithiCode: tithiShort(t.tithiAt(t.sunsetFor(firstMs + (d - 1) * 86400000, c.lat, c.lon))),
                                events: _marks(firstMs + (d - 1) * 86400000),
                                selected: d == selLocal.day,
                                isToday: d == today.day && selLocal.month == today.month && selLocal.year == today.year && today.year == nowYear && today.month == nowLocal.month,
                                onTap: () => setState(() => _selMs = firstMs + (d - 1) * 86400000),
                              ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ------------------------------------------------- selected day card
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Txt(
                '${lWeekdayLongSun(selLocal.weekday % 7)}, ${selLocal.day} ${lGregMonth(selLocal.month - 1)}',
                style: displayStyle(24, color: p.ink, height: 1.05),
              ),
              const SizedBox(height: 3),
              Txt(
                L10n.isTa
                    ? '${tamilMonthsTamil[selMd.$1]} ${selMd.$2}'
                    : '${tamilMonths[selMd.$1]} ${selMd.$2} · ${tamilMonthsTamil[selMd.$1]} ${selMd.$2}',
                style: tamilStyle(12.5, color: p.inkSoft),
              ),
              const SizedBox(height: 8),
              LedgerRow(
                label: 'Tithi',
                value: t.label(selTithi),
                sub: L10n.isTa ? tr('at sunset') : '${t.scriptName(selTithi)} · at sunset',
                valueColor: p.ink,
                dense: true,
              ),
              LedgerRow(
                label: 'Nakshatra',
                value: '${lNak(selNak)} · ${lPada(t.nakshatraPadaAt(selSunset))}',
                sub: L10n.isTa ? null : nakshatraScript(selNak),
                dense: true,
              ),
              LedgerRow(
                label: 'Sun',
                value: '${hm(t.sunriseFor(selMs, c.lat, c.lon))} → ${hm(selSunset)}',
                dense: true,
              ),
              if (selMarks.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    for (final m in selMarks)
                      Pill(
                        m.name,
                        tone: m.tone == Tone.festival
                            ? 'gold'
                            : (m.tone == Tone.fast ? 'teal' : (m.tone == Tone.moon ? 'indigo' : 'bad')),
                        icon: festivalIcon(m.id),
                        dense: true,
                        fontSize: 11.5,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      'Full panchangam',
                      key: const ValueKey('cal_open_day'),
                      icon: Icons.menu_book_rounded,
                      height: 44,
                      onTap: () => showPanchangamSheet(context, c, dayMs: selMs),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // --------------------------------------------------------- highlights
        SectionHead(
          title: 'This month',
          subtitle: shown.isEmpty
              ? (_filter == 'all' ? 'Quiet month — no festivals marked.' : 'Nothing marked in this filter.')
              : trArgs('{n} observances and festivals', {'n': '${shown.length}'}),
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
        ),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
          child: shown.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Txt(_filter == 'all' ? 'A quiet month in the calendar.' : 'Nothing marked in this filter.', style: sansStyle(13, color: p.inkSoft)),
                )
              : Column(
                  children: [
                    for (var i = 0; i < shown.length; i++) ...[
                      _HighlightRow(
                        ms: shown[i].$1,
                        mark: shown[i].$2,
                        p: p,
                        onTap: () {
                          setState(() => _selMs = shown[i].$1);
                          showPanchangamSheet(context, c, dayMs: shown[i].$1);
                        },
                      ),
                      if (i < shown.length - 1) Divider(height: 1, thickness: 1, color: p.line),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 14,
          runSpacing: 6,
          children: [
            _LegendDot(p: p, color: p.gold, label: 'Festival'),
            _LegendDot(p: p, color: p.patina, label: 'Fast'),
            _LegendDot(p: p, color: p.indigo, label: 'Moon day'),
            _LegendDot(p: p, color: p.vermilion, label: 'Star day'),
          ],
        ),
        const SizedBox(height: 8),
        InfoNote(
          'Month grid marks: festival dots in gold, fasts in teal, Purnima/Amavasya in indigo and star days in vermilion. Every day is computed from the live ephemeris, so moving forward and back always recalculates.',
          margin: const EdgeInsets.fromLTRB(4, 2, 4, 8),
        ),
      ],
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({super.key, required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(color: p.cardBg, shape: BoxShape.circle, border: Border.all(color: p.line)),
        child: Icon(icon, color: p.ink, size: 22),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.tithiCode,
    required this.events,
    required this.selected,
    required this.isToday,
    required this.onTap,
  });

  final int day;
  final String tithiCode;
  final List<Mark> events;
  final bool selected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final marks = events.take(3).toList();
    return GestureDetector(
      key: ValueKey('cal_day_$day'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 80,
        margin: const EdgeInsets.all(1.5),
        padding: const EdgeInsets.fromLTRB(6, 5, 5, 5),
        decoration: BoxDecoration(
          color: selected ? p.night : (isToday ? p.goldPale.withValues(alpha: p.dark ? 0.35 : 0.7) : Colors.transparent),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? p.night : (isToday ? p.gold : Colors.transparent),
            width: 1.2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Txt(
              '$day',
              style: displayStyle(18, color: selected ? p.onNight : p.ink, height: 1.0),
            ),
            const SizedBox(height: 2),
            Txt(
              tithiCode,
              maxLines: 1,
              overflow: TextOverflow.clip,
              softWrap: false,
              style: sansStyle(8.5, color: selected ? p.nightSoft : p.inkSoft, weight: FontWeight.w600),
            ),
            const Spacer(),
            Row(
              children: [
                for (final m in marks)
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.only(right: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? p.saffron : toneColor(p, m.tone),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({super.key, required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? p.ink : p.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? p.ink : p.line),
        ),
        child: Txt(label, style: sansStyle(11.5, color: selected ? p.paper : p.inkSoft, weight: FontWeight.w600)),
      ),
    );
  }
}

class _HighlightRow extends StatelessWidget {
  const _HighlightRow({required this.ms, required this.mark, required this.p, required this.onTap});
  final int ms;
  final Mark mark;
  final Palette p;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final d = Tithi.local(ms);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            SizedBox(
              width: 34,
              child: Column(
                children: [
                  Txt('${d.day}', style: displayStyle(21, color: p.ink, height: 1.0)),
                  Txt(lWeekdayShort(d.weekday), style: sansStyle(9.5, color: p.inkSoft, weight: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: p.softFor(mark.tone == Tone.fast ? 'teal' : (mark.tone == Tone.moon ? 'indigo' : (mark.tone == Tone.star ? 'bad' : 'gold'))), shape: BoxShape.circle),
              child: Icon(
                festivalIcon(mark.id),
                size: 16,
                color: toneColor(p, mark.tone),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Txt(
                mark.name,
                style: sansStyle(14, color: p.ink, weight: mark.major ? FontWeight.w700 : FontWeight.w500),
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 18, color: p.inkSoft),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.p, required this.color, required this.label});
  final Palette p;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Txt(label, style: sansStyle(11, color: p.inkSoft, weight: FontWeight.w500)),
      ],
    );
  }
}
