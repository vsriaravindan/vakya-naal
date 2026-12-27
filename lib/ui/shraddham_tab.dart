import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/astro.dart';
import '../core/dinam_controller.dart';
import '../core/formats.dart';
import '../core/l10n.dart';
import '../core/models.dart';
import '../core/tithi.dart';
import 'glyphs.dart';
import 'palette.dart';
import 'widgets.dart';
import 'txt.dart';

class ShraddhamTab extends StatelessWidget {
  const ShraddhamTab({super.key, required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    final records = c.prefs.records;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionTitle('SHRADDHAM DATES', accent: p.indigo, palette: p),
        CardBox(
          border: p.indigoEdge,
          palette: p,
          children: [
            if (records.isEmpty)
              HintText(
                'Add the date of passing and the app will give you the shraddha date for any year.',
                palette: p,
              ),
            for (var i = 0; i < records.length; i++) ...[
              _RecordRow(key: ValueKey('record_$i'), controller: c, index: i, record: records[i]),
              if (i < records.length - 1) DividerLine(p),
            ],
            SealButton(
              key: const ValueKey('add_record'),
              label: 'Add record',
              palette: p,
              onTap: () => showRecordDialog(context, c, -1),
            ),
          ],
        ),
      ],
    );
  }
}

class _RecordRow extends StatefulWidget {
  const _RecordRow({super.key, required this.controller, required this.index, required this.record});
  final DinamController controller;
  final int index;
  final ShraddhaRecord record;

  @override
  State<_RecordRow> createState() => _RecordRowState();
}

class _RecordRowState extends State<_RecordRow> with SingleTickerProviderStateMixin {
  bool _open = false;
  late final AnimationController _ring;
  Timer? _delay;

  @override
  void initState() {
    super.initState();
    _ring = AnimationController(vsync: this, duration: const Duration(milliseconds: 280));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _ring.value = 1;
      } else {
        _delay = Timer(const Duration(milliseconds: 120), () {
          if (mounted) _ring.forward(from: 0);
        });
      }
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = widget.controller;
    final r = widget.record;
    final t = Tithi.instance;
    final ti = t.at(r.ms);
    final next = nextOccurrence(r.ms, c.nowMs, c.now.year, c.lat, c.lon);
    final dateText = '${fmtDateIso(r.date)}  ${fmtTime12(r.time)} - ${r.place}';
    final tithiText = '${lTamilMonth(t.monthAt(r.ms))} - ${t.label(ti[0])}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            key: ValueKey('record_head_${widget.index}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _open = !_open),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Txt(r.name, style: displayStyle(17, color: p.ink, height: 1.15)),
                      const SizedBox(height: 2),
                      Txt(dateText, style: sansStyle(12.5, color: p.inkSoft, height: 1.25)),
                      Txt(tithiText, style: sansStyle(12.5, color: p.inkSoft, height: 1.25)),
                      if (next != null)
                        Container(
                          margin: const EdgeInsets.only(top: 7),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: p.indigoPale, borderRadius: BorderRadius.circular(5)),
                          child: Txt(
                            trArgs('SHRADDHAM  {date}', {'date': dateEeeDMmmYUpper(next.$1)}),
                            style: monoStyle(10.5, weight: FontWeight.bold, em: 0.06, color: p.indigo, height: 1.2),
                          ),
                        ),
                    ],
                  ),
                ),
                if (next != null)
                  AnimatedBuilder(
                    animation: _ring,
                    builder: (context, _) => RingView(
                      next.$2,
                      size: 60,
                      accent: p.goldDeep,
                      track: p.line,
                      label: p.ink,
                      muted: p.inkSoft,
                      reveal: CurvedAnimation(parent: _ring, curve: const Cubic(0.22, 1.0, 0.36, 1.0)).value,
                    ),
                  ),
                const SizedBox(width: 6),
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  curve: const Cubic(0.4, 0.0, 0.2, 1.0),
                  child: ChevronView(open: _open, color: p.inkSoft),
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: const Cubic(0.4, 0.0, 0.2, 1.0),
            alignment: Alignment.topCenter,
            child: _open
                ? Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Wrap(
                      children: [
                        SmallButton('Shraddha date', palette: p, onTap: () => showYearDialog(context, c, r)),
                        SmallButton('Edit', palette: p, onTap: () => showRecordDialog(context, c, widget.index)),
                        SmallButton(
                          'Remove',
                          palette: p,
                          color: p.vermilion,
                          onTap: () => _confirmRemove(context, c, widget.index, r),
                        ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity, height: 0),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRemove(BuildContext context, DinamController c, int index, ShraddhaRecord rec) {
    return showNoticeDialog(
      context,
      title: 'Remove record?',
      message: trArgs('This removes {name} and its saved dates. It cannot be undone.', {'name': tr(rec.name)}),
      action: 'Remove',
      onAction: () => c.removeRecordAt(index),
    );
  }
}

/// Add (index < 0) or edit a shraddha record.
Future<void> showRecordDialog(BuildContext context, DinamController c, int index) async {
  final existing = (index >= 0 && index < c.prefs.records.length) ? c.prefs.records[index] : null;
  final key = GlobalKey<_RecordFormState>();
  await showFormDialog(
    context,
    title: existing == null ? 'Add record' : 'Edit record',
    onSave: () {
      final s = key.currentState;
      if (s == null) return;
      s.save(context, c, index);
    },
    body: (ctx) => [_RecordForm(key: key, controller: c, existing: existing)],
  );
}

class _RecordForm extends StatefulWidget {
  const _RecordForm({super.key, required this.controller, this.existing});
  final DinamController controller;
  final ShraddhaRecord? existing;

  @override
  State<_RecordForm> createState() => _RecordFormState();
}

class _RecordFormState extends State<_RecordForm> {
  late final TextEditingController _name;
  late final TextEditingController _date;
  late final TextEditingController _time;
  final GlobalKey<PlaceFieldState> _place = GlobalKey<PlaceFieldState>();

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final now = widget.controller.now;
    _name = TextEditingController(text: e?.name ?? '');
    final d = e == null ? null : parseDate(e.date);
    _date = TextEditingController(
      text: d != null ? fmtDate(d.$1, d.$2, d.$3) : fmtDate(now.day, now.month, now.year),
    );
    _time = TextEditingController(text: e == null ? '12:00 PM' : fmtTime12(e.time));
  }

  @override
  void dispose() {
    _name.dispose();
    _date.dispose();
    _time.dispose();
    super.dispose();
  }

  void save(BuildContext context, DinamController c, int index) {
    final date = parseDate(_date.text);
    if (date == null) {
      showToast(context, 'Date must be DD-MM-YYYY');
      return;
    }
    final (dd, mo, yy) = date;
    final (hh, mm) = parseTime(_time.text);
    final ms = Tithi.utcMs(yy, mo, dd, hh, mm) - istOffsetMs;
    final name = _name.text.trim().isEmpty ? 'Unnamed' : _name.text.trim();
    final place = _place.currentState?.name() ?? c.prefs.locName;
    c.saveRecord(
      index,
      ShraddhaRecord(
        name: name,
        ms: ms,
        date: '${yy.toString().padLeft(4, '0')}-${two(mo)}-${two(dd)}',
        time: '${two(hh)}:${two(mm)}',
        place: place,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = widget.controller;
    final e = widget.existing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        formLabel(p, 'Name'),
        DinamTextField(controller: _name, hint: 'Name', key: fieldKey('record_name')),
        formLabel(p, 'Date of passing'),
        DinamTextField(
          key: fieldKey('record_date'),
          controller: _date,
          hint: 'Date',
          readOnly: true,
          suffixIcon: GlyphKind.calendar,
          onTap: () => showCalendarPicker(context, _date),
        ),
        formLabel(p, 'Time (IST)'),
        DinamTextField(
          key: fieldKey('record_time'),
          controller: _time,
          hint: 'Time (IST)',
          readOnly: true,
          suffixIcon: GlyphKind.clock,
          onTap: () => showClockPicker(context, _time),
        ),
        PlaceField(
          key: _place,
          controller: c,
          initialName: e?.place ?? c.prefs.locName,
          lat0: 0,
          lon0: 0,
          withCoords: false,
        ),
      ],
    );
  }
}

/// Asks for a year and shows the shraddha date for it.
Future<void> showYearDialog(BuildContext context, DinamController c, ShraddhaRecord rec) async {
  final p = Palette.of(context);
  final year = TextEditingController(text: '${c.now.year}');
  await showFormDialog(
    context,
    title: 'Shraddha year',
    saveLabel: 'Show',
    onSave: () {
      final y = int.tryParse(year.text.trim());
      if (y == null) return;
      showNoticeDialog(
        context,
        title: 'Shraddha date',
        message: shraddhaText(rec.ms, y, c.lat, c.lon),
        action: 'Close',
        onAction: () {},
      );
    },
    body: (ctx) => [
      formLabel(p, 'Which year?'),
      DinamTextField(controller: year, hint: 'Year', keyboardType: TextInputType.number, key: fieldKey('year')),
    ],
  );
}
