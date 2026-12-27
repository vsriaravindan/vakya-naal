import 'package:material_ui/material_ui.dart';

import '../core/dinam_controller.dart';
import '../core/formats.dart';
import '../core/l10n.dart';
import '../core/muhurta_finder.dart';
import '../core/tithi.dart';
import 'display.dart';
import 'glyphs.dart';
import 'kit.dart';
import 'palette.dart';
import 'panchangam_sheet.dart';
import 'txt.dart';
import 'widgets.dart';

class MuhurtaFinderScreen extends StatefulWidget {
  const MuhurtaFinderScreen({super.key, required this.controller});
  final DinamController controller;

  @override
  State<MuhurtaFinderScreen> createState() => _MuhurtaFinderScreenState();
}

class _MuhurtaFinderScreenState extends State<MuhurtaFinderScreen> {
  int _purpose = 0;
  int _range = 30;
  late int _startMs;
  late final TextEditingController _startText;
  List<MuhurtaDay> _days = const [];

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    _startMs = Tithi.dayStartOf(c.nowMs) + 12 * 3600000;
    final d = Tithi.local(_startMs);
    _startText = TextEditingController(text: fmtDate(d.day, d.month, d.year));
    _recalc();
  }

  @override
  void dispose() {
    _startText.dispose();
    super.dispose();
  }

  void _recalc() {
    final c = widget.controller;
    _days = findMuhurtaDays(
      fromMs: _startMs,
      days: _range,
      purpose: kMuhurtaPurposes[_purpose],
      lat: c.lat,
      lon: c.lon,
    );
  }

  Future<void> _pickStart() async {
    final t = TextEditingController(text: _startText.text);
    await showCalendarPicker(context, t);
    final d = parseDate(t.text);
    t.dispose();
    if (d == null || !mounted) return;
    setState(() {
      _startMs = Tithi.utcMs(d.$3, d.$2, d.$1, 12, 0) - istOffsetMs;
      final l = Tithi.local(_startMs);
      _startText.text = fmtDate(l.day, l.month, l.year);
      _recalc();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = widget.controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        BackHeader(
          title: 'Muhurta finder',
          subtitle: 'Good days for a purpose, from tithi, nakshatra, weekday and Gowri windows',
          onBack: c.closeOverlay,
        ),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              formLabel(p, 'Purpose'),
              DinamDropdown(
                options: [for (final x in kMuhurtaPurposes) tr(x.name)],
                selected: _purpose,
                onChanged: (v) => setState(() {
                  _purpose = v;
                  _recalc();
                }),
              ),
              formLabel(p, 'Start date'),
              DinamTextField(
                controller: _startText,
                hint: 'Date',
                readOnly: true,
                suffixIcon: GlyphKind.calendar,
                onTap: _pickStart,
              ),
              formLabel(p, 'Search for'),
              Row(
                children: [
                  for (final r in const [30, 60, 90])
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: r == 90 ? 0 : 8),
                        child: _RangePill(
                          key: ValueKey('finder_range_$r'),
                          label: trArgs('{n} days', {'n': '$r'}),
                          selected: _range == r,
                          onTap: () => setState(() {
                            _range = r;
                            _recalc();
                          }),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        SectionHead(
          title: _days.isEmpty ? 'No matching days in this range' : trArgs('{n} matching days', {'n': '${_days.length}'}),
          subtitle: 'Tap a day for its full panchangam',
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
        ),
        if (_days.isEmpty)
          SurfaceCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Txt(
              'Try a longer range or another purpose. The finder checks weekday, nakshatra, tithi and good windows — a classical muhurta also needs the lagna and birth star.',
              style: sansStyle(12.5, color: p.inkSoft, height: 1.4),
            ),
          )
        else
          for (final d in _days)
            _DayCard(
              key: ValueKey('finder_day_${d.ms ~/ 86400000}'),
              day: d,
              p: p,
              onTap: () => showPanchangamSheet(context, c, dayMs: d.ms),
            ),
        InfoNote(
          'Indicative day finder: weekdays, nakshatras, tithis and Gowri windows follow traditional favouring rules for the chosen purpose, with Ashtami, Amavasya and Rikta tithis avoided. A complete muhurta for weddings, housewarming or upanayanam also weighs the lagna and both charts — confirm with an astrologer.',
          margin: const EdgeInsets.fromLTRB(4, 10, 4, 8),
        ),
      ],
    );
  }
}

class _RangePill extends StatelessWidget {
  const _RangePill({super.key, required this.label, required this.selected, required this.onTap});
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
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? p.ink : p.paperDeep,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? p.ink : p.line),
        ),
        child: Txt(
          label,
          style: sansStyle(12.5, color: selected ? p.paper : p.inkSoft, weight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({super.key, required this.day, required this.p, required this.onTap});
  final MuhurtaDay day;
  final Palette p;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Tithi.instance;
    final c = Tithi.local(day.ms);
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
      margin: const EdgeInsets.only(bottom: 10),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 50,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: p.goldPale, borderRadius: BorderRadius.circular(14)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Txt('${c.day}', style: displayStyle(21, color: p.goldDeep, height: 1.0)),
                Txt(lGregMonthShort(c.month - 1), style: sansStyle(9.5, color: p.inkSoft, weight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Txt(
                  '${lWeekdayLong(c.weekday)}, ${c.day} ${lGregMonth(c.month - 1)}',
                  style: sansStyle(13.5, color: p.ink, weight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Txt(
                  '${t.label(day.tithi)} · ${lNak(day.nakshatra)}',
                  style: sansStyle(11.5, color: p.inkSoft, height: 1.3),
                ),
                const SizedBox(height: 2),
                Txt(
                  '${tr('Good time')}: ${hmShort(day.goodStart)}–${hmShort(day.goodEnd)} · ${trArgs('{n} min', {'n': '${day.goodMinutes}'})}',
                  style: sansStyle(11.5, color: p.good, weight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          StarDots(day.score, size: 6, color: p.gold, inactive: p.line),
          Icon(Icons.chevron_right_rounded, size: 19, color: p.inkSoft),
        ],
      ),
    );
  }
}
