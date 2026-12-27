import 'package:material_ui/material_ui.dart';

import '../core/dinam_controller.dart';
import '../core/formats.dart';
import '../core/l10n.dart';
import '../core/tithi.dart';
import 'glyphs.dart';
import 'palette.dart';
import 'widgets.dart';
import 'txt.dart';

/// Location picker / manual coordinates dialog.
Future<void> showLocationDialog(BuildContext context, DinamController c) async {
  final fieldKey = GlobalKey<PlaceFieldState>();
  await showFormDialog(
    context,
    title: 'Location',
    onSave: () {
      final f = fieldKey.currentState;
      if (f == null) return;
      final lat = f.lat();
      final lon = f.lon();
      if (lat == null || lon == null) {
        showToast(context, 'Enter valid coordinates');
        return;
      }
      c.setLocation(f.name(), lat, lon);
    },
    body: (ctx) => [
      PlaceField(
        key: fieldKey,
        controller: c,
        initialName: c.prefs.locName,
        lat0: c.lat,
        lon0: c.lon,
        withCoords: true,
      ),
    ],
  );
}

/// Birth details dialog: name, date, time (IST), place, optional rasi/nakshatra.
Future<void> showBirthDialog(BuildContext context, DinamController c) async {
  final key = GlobalKey<_BirthFormState>();

  await showFormDialog(
    context,
    title: 'Birth details',
    onSave: () {
      final s = key.currentState;
      if (s == null) return;
      s.save(context, c);
    },
    body: (ctx) => [_BirthForm(key: key, controller: c)],
  );
}

class _BirthForm extends StatefulWidget {
  const _BirthForm({super.key, required this.controller});
  final DinamController controller;

  @override
  State<_BirthForm> createState() => _BirthFormState();
}

class _BirthFormState extends State<_BirthForm> {
  late final TextEditingController _name;
  late final TextEditingController _date;
  late final TextEditingController _time;
  final GlobalKey<PlaceFieldState> _place = GlobalKey<PlaceFieldState>();
  late int _rasi;
  late int _nak;

  @override
  void initState() {
    super.initState();
    final prefs = widget.controller.prefs;
    final now = widget.controller.now;
    _name = TextEditingController(text: prefs.birthName);
    final d = prefs.birthDate.trim().isEmpty ? null : parseDate(prefs.birthDate);
    _date = TextEditingController(
      text: d != null ? fmtDate(d.$1, d.$2, d.$3) : fmtDate(now.day, now.month, now.year),
    );
    _time = TextEditingController(
      text: prefs.birthTime.trim().isEmpty ? '12:00 PM' : fmtTime12(prefs.birthTime),
    );
    _rasi = (prefs.natalMoon + 1).clamp(0, Tithi.signs.length);
    _nak = (prefs.natalNak + 1).clamp(0, Tithi.nakshatras.length);
  }

  @override
  void dispose() {
    _name.dispose();
    _date.dispose();
    _time.dispose();
    super.dispose();
  }

  void save(BuildContext context, DinamController c) {
    final t = Tithi.instance;
    final date = parseDate(_date.text);
    if (date == null) {
      showToast(context, 'Date must be DD-MM-YYYY');
      return;
    }
    final (dd, mo, yy) = date;
    final time = parseTime(_time.text);
    final (hh, mm) = time;
    final ms = Tithi.utcMs(yy, mo, dd, hh, mm) - istOffsetMs;
    final moon = _rasi > 0 ? _rasi - 1 : t.moonSignAt(ms);
    final star = _nak > 0 ? _nak - 1 : t.nakshatraAt(ms);
    final place = _place.currentState?.name() ?? c.prefs.birthPlace;
    final bLat = _place.currentState?.lat();
    final bLon = _place.currentState?.lon();
    final usePicked = bLat != null && bLon != null && (bLat != 0 || bLon != 0);
    c.saveBirth(
      birthMs: ms,
      natalMoon: moon,
      natalNak: star,
      name: _name.text,
      isoDate: '${yy.toString().padLeft(4, '0')}-${two(mo)}-${two(dd)}',
      hhmm: '${two(hh)}:${two(mm)}',
      place: place,
      birthLat: usePicked ? bLat : c.prefs.birthLat != 0 ? c.prefs.birthLat : c.lat,
      birthLon: usePicked ? bLon : c.prefs.birthLon != 0 ? c.prefs.birthLon : c.lon,
    );
    c.askNotifications(force: true);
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
        DinamTextField(controller: _name, hint: 'Name', key: fieldKey('birth_name')),
        formLabel(p, 'Date'),
        DinamTextField(
          key: fieldKey('birth_date'),
          controller: _date,
          hint: 'Date',
          readOnly: true,
          suffixIcon: GlyphKind.calendar,
          onTap: () => showCalendarPicker(context, _date),
        ),
        formLabel(p, 'Time (IST)'),
        DinamTextField(
          key: fieldKey('birth_time'),
          controller: _time,
          hint: 'Time (IST)',
          readOnly: true,
          suffixIcon: GlyphKind.clock,
          onTap: () => showClockPicker(context, _time),
        ),
        PlaceField(
          key: _place,
          controller: c,
          initialName: c.prefs.birthPlace,
          lat0: c.prefs.birthLat != 0 ? c.prefs.birthLat : c.lat,
          lon0: c.prefs.birthLon != 0 ? c.prefs.birthLon : c.lon,
          withCoords: false,
        ),
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Txt(
            'Place of birth sets the Lagna. Search the town or district and pick it from the list.',
            style: sansStyle(11.5, color: p.inkSoft, height: 1.3),
          ),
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
