import 'package:material_ui/material_ui.dart';

import '../core/dinam_controller.dart';
import '../core/formats.dart';
import '../core/l10n.dart';
import '../core/porutham.dart';
import '../core/tithi.dart';
import 'glyphs.dart';
import 'kit.dart';
import 'palette.dart';
import 'txt.dart';
import 'widgets.dart';

class PoruthamScreen extends StatelessWidget {
  const PoruthamScreen({super.key, required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    final girl = c.matchGirl;
    final boy = c.matchBoy;
    final result = girl != null && boy != null
        ? computePorutham(girl, boy, fallbackLat: c.lat, fallbackLon: c.lon)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        BackHeader(
          title: 'Porutham',
          subtitle: 'Marriage matching — 10 poruthams',
          onBack: c.closeOverlay,
        ),
        if (result != null)
          NightPanel(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            margin: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Txt('Porutham score', style: sansStyle(11.5, color: p.nightSoft, weight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Txt(result.verdict, style: displayStyle(30, color: p.onNight, height: 1.05)),
                      const SizedBox(height: 4),
                      Txt(result.kujaNote, style: sansStyle(12, color: p.nightSoft, height: 1.35)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    StarDots(result.score, max: result.maxScore, size: 8, color: p.saffron, inactive: const Color(0xFF3A466F)),
                    const SizedBox(height: 4),
                    Txt('${result.score}/${result.maxScore}', style: displayStyle(34, color: p.onNight, height: 1.0)),
                  ],
                ),
              ],
            ),
          ),
        _PersonCard(
          key: const ValueKey('porutham_girl'),
          label: 'Girl',
          person: girl,
          onTap: () => _edit(context, c, boy: false),
        ),
        const SizedBox(height: 10),
        _PersonCard(
          key: const ValueKey('porutham_boy'),
          label: 'Boy',
          person: boy,
          onTap: () => _edit(context, c, boy: true),
        ),
        if (result == null) ...[
          const SizedBox(height: 12),
          InfoNote(
            'Enter both birth details (date, time and place). The score uses the Moon nakshatra and rasi with the traditional ten porutham rules.',
          ),
        ] else ...[
          const SizedBox(height: 14),
          SectionHead(
            title: 'The ten poruthams',
            subtitle: 'Green ticks are matching; red marks are to be checked',
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          ),
          SurfaceCard(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
            child: Column(
              children: [
                for (var i = 0; i < result.items.length; i++) ...[
                  _PoruthamRow(item: result.items[i], p: p),
                  if (i < result.items.length - 1) Divider(height: 1, thickness: 1, color: p.line),
                ],
              ],
            ),
          ),
          InfoNote(
            'Traditional 10-porutham rules — Dina, Gana, Mahendra, Stree Deerga, Yoni, Rasi, Rasiyathipati, Vashya, Varna and Nadi — plus Kuja dosha from both charts. For a marriage, also weigh both full jathagams and family custom; this is a guide, not a verdict.',
            margin: const EdgeInsets.fromLTRB(4, 10, 4, 8),
          ),
        ],
      ],
    );
  }

  Future<void> _edit(BuildContext context, DinamController c, {required bool boy}) async {
    await showMatchPersonDialog(context, c, boy: boy, existing: boy ? c.matchBoy : c.matchGirl);
  }
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({super.key, required this.label, required this.person, required this.onTap});
  final String label;
  final MatchPerson? person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final m = person;
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: p.softFor(m == null ? 'gold' : 'teal'), borderRadius: BorderRadius.circular(14)),
            child: Icon(m == null ? Icons.person_add_alt_1_rounded : Icons.person_rounded, size: 21, color: p.strongFor(m == null ? 'gold' : 'teal')),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Txt(label, style: sansStyle(11.5, color: p.inkSoft, weight: FontWeight.w600)),
                const SizedBox(height: 1),
                Txt(
                  m == null ? tr('Add details') : (m.name.isEmpty ? tr('Unnamed') : m.name),
                  style: sansStyle(15, color: p.ink, weight: FontWeight.w700),
                ),
                if (m != null) ...[
                  const SizedBox(height: 2),
                  Txt(
                    '${dateDMonY(m.ms)} · ${lRasi(m.moonSign)} · ${lNak(m.nakshatra)}${m.place.isEmpty ? '' : ' · ${m.place}'}',
                    style: sansStyle(11.5, color: p.inkSoft, height: 1.3),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          GhostButton(m == null ? 'Add' : 'Edit', dense: true, onTap: onTap),
        ],
      ),
    );
  }
}

class _PoruthamRow extends StatelessWidget {
  const _PoruthamRow({required this.item, required this.p});
  final PoruthamItem item;
  final Palette p;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              item.passed ? Icons.check_circle_rounded : Icons.cancel_rounded,
              size: 18,
              color: item.passed ? p.good : p.bad,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Txt(item.name, style: sansStyle(13.5, color: p.ink, weight: FontWeight.w700)),
                const SizedBox(height: 1),
                Txt(item.detail, style: sansStyle(11.5, color: p.inkSoft, height: 1.3)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Pill(item.passed ? 'Match' : 'Check', tone: item.passed ? 'good' : 'bad', dense: true, fontSize: 9.5),
        ],
      ),
    );
  }
}

/// Dialog for one person's birth details in the Porutham screen.
Future<void> showMatchPersonDialog(
  BuildContext context,
  DinamController c, {
  required bool boy,
  MatchPerson? existing,
}) async {
  final key = GlobalKey<_MatchFormState>();
  await showFormDialog(
    context,
    title: boy ? 'Boy birth details' : 'Girl birth details',
    onSave: () {
      final s = key.currentState;
      if (s == null) return;
      s.save(context, c, boy);
    },
    body: (ctx) => [_MatchForm(key: key, controller: c, existing: existing)],
  );
}

class _MatchForm extends StatefulWidget {
  const _MatchForm({super.key, required this.controller, this.existing});
  final DinamController controller;
  final MatchPerson? existing;

  @override
  State<_MatchForm> createState() => _MatchFormState();
}

class _MatchFormState extends State<_MatchForm> {
  late final TextEditingController _name;
  late final TextEditingController _date;
  late final TextEditingController _time;
  final GlobalKey<PlaceFieldState> _place = GlobalKey<PlaceFieldState>();
  late int _rasi;
  late int _nak;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    final e = widget.existing;
    final now = c.now;
    final ms = e?.ms ?? 0;
    final d = ms > 0 ? Tithi.local(ms) : now;
    _name = TextEditingController(text: e?.name ?? '');
    _date = TextEditingController(text: fmtDate(d.day, d.month, d.year));
    _time = TextEditingController(text: ms > 0 ? fmtTime12('${two(d.hour)}:${two(d.minute)}') : '12:00 PM');
    _rasi = e == null ? 0 : e.moonSign + 1;
    _nak = e == null ? 0 : e.nakshatra + 1;
  }

  @override
  void dispose() {
    _name.dispose();
    _date.dispose();
    _time.dispose();
    super.dispose();
  }

  Future<void> save(BuildContext context, DinamController c, bool boy) async {
    final date = parseDate(_date.text);
    if (date == null) {
      showToast(context, 'Date must be DD-MM-YYYY');
      return;
    }
    final (dd, mo, yy) = date;
    final (hh, mm) = parseTime(_time.text);
    final ms = Tithi.utcMs(yy, mo, dd, hh, mm) - istOffsetMs;
    final t = Tithi.instance;
    final lat = _place.currentState?.lat() ?? c.lat;
    final lon = _place.currentState?.lon() ?? c.lon;
    final place = _place.currentState?.name() ?? '';
    final person = MatchPerson.compute(
      name: _name.text,
      ms: ms,
      place: place,
      lat: lat,
      lon: lon,
      moonSign: _rasi > 0 ? _rasi - 1 : t.moonSignAt(ms),
      nakshatra: _nak > 0 ? _nak - 1 : t.nakshatraAt(ms),
    );
    await c.setMatchPerson(boy: boy, person: person);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = Palette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        formLabel(p, 'Name'),
        DinamTextField(controller: _name, hint: 'Name'),
        formLabel(p, 'Date'),
        DinamTextField(
          controller: _date,
          hint: 'Date',
          readOnly: true,
          suffixIcon: GlyphKind.calendar,
          onTap: () => showCalendarPicker(context, _date),
        ),
        formLabel(p, 'Time (IST)'),
        DinamTextField(
          controller: _time,
          hint: 'Time (IST)',
          readOnly: true,
          suffixIcon: GlyphKind.clock,
          onTap: () => showClockPicker(context, _time),
        ),
        PlaceField(
          key: _place,
          controller: c,
          initialName: widget.existing?.place ?? '',
          lat0: widget.existing?.lat != 0 ? widget.existing!.lat : c.lat,
          lon0: widget.existing?.lon != 0 ? widget.existing!.lon : c.lon,
          withCoords: false,
        ),
        formLabel(p, 'Chandra rasi (if known)'),
        DinamDropdown(
          options: [tr('From birth details'), for (var i = 0; i < 12; i++) lRasi(i)],
          selected: _rasi,
          onChanged: (v) => setState(() => _rasi = v),
        ),
        formLabel(p, 'Nakshatra (if known)'),
        DinamDropdown(
          options: [tr('From birth details'), for (var i = 0; i < 27; i++) lNak(i)],
          selected: _nak,
          onChanged: (v) => setState(() => _nak = v),
        ),
      ],
    );
  }
}
