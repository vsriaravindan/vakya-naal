import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/dinam_controller.dart';
import '../core/formats.dart';
import '../core/models.dart';
import '../core/tithi.dart';
import 'glyphs.dart';
import 'kit.dart';
import 'palette.dart';
import 'widgets.dart';
import 'txt.dart';

class VrathamTab extends StatefulWidget {
  const VrathamTab({super.key, required this.controller});
  final DinamController controller;

  @override
  State<VrathamTab> createState() => _VrathamTabState();
}

class _VrathamTabState extends State<VrathamTab> {
  String? _flashText;
  Color _flashFg = Colors.black;
  Color _flashBg = Colors.white;
  int _flashSeq = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _flash(String text, Color fg, Color bg, {int hold = 1600}) {
    _timer?.cancel();
    final seq = ++_flashSeq;
    setState(() {
      _flashText = text;
      _flashFg = fg;
      _flashBg = bg;
    });
    _timer = Timer(Duration(milliseconds: hold + 200), () {
      if (!mounted || seq != _flashSeq) return;
      setState(() => _flashText = null);
    });
  }

  Future<void> _applyNow(Palette p, Observance o) async {
    if (o.wallpaperUri.isEmpty) {
      _flash('PICK A WALLPAPER FIRST', p.inkSoft, p.paperDeep);
      return;
    }
    final msg = await widget.controller.applyObservanceWallpaper(o);
    if (!mounted) return;
    if (!msg.startsWith('Wallpaper applied')) {
      _flash('COULD NOT APPLY', p.vermilion, p.paperDeep, hold: 2400);
    } else {
      _flash('WALLPAPER APPLIED', p.patina, p.patinaPale);
    }
  }

  Future<void> _restore(Palette p, Observance o) async {
    final msg = await widget.controller.restoreObservanceWallpaper(o);
    if (!mounted) return;
    if (!msg.startsWith('Wallpaper restored')) {
      _flash('NOTHING TO RESTORE', p.vermilion, p.paperDeep, hold: 2400);
    } else {
      _flash('WALLPAPER RESTORED', p.inkSoft, p.paperDeep);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = widget.controller;
    final list = c.prefs.observances;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const PageTitle(title: 'Vratham', subtitle: 'Wallpaper for the days you observe'),
        Stack(
          clipBehavior: Clip.none,
          children: [
            CardBox(
              border: p.goldEdge,
              palette: p,
              children: [
                if (list.isEmpty)
                  HintText(
                    'No observances yet. Add one and pick the wallpaper you want on that day  -  it reverts by itself afterwards.',
                    palette: p,
                  ),
                for (final o in list) ...[
                  _obsRow(context, p, c, o),
                  DividerLine(p),
                ],
                SealButton(
                  key: const ValueKey('add_observance'),
                  label: 'Add observance',
                  palette: p,
                  onTap: () => showAddObservanceDialog(context, c),
                ),
              ],
            ),
            Positioned(
              top: 12,
              right: 12,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _flashText == null ? 0 : 1,
                  duration: const Duration(milliseconds: 180),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                    decoration: BoxDecoration(color: _flashBg, borderRadius: BorderRadius.circular(3)),
                    child: Txt(
                      _flashText ?? '',
                      style: monoStyle(9.5, weight: FontWeight.bold, em: 0.06, color: _flashFg),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _obsRow(BuildContext context, Palette p, DinamController c, Observance o) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Txt(o.name, style: displayStyle(17, color: p.ink, height: 1.15)),
                    const SizedBox(height: 2),
                    Txt(ruleText(o.tithis), style: sansStyle(12.5, color: p.inkSoft, height: 1.25)),
                  ],
                ),
              ),
              Switch(
                value: o.enabled,
                onChanged: (v) => c.setObservanceEnabled(o.id, v),
                activeTrackColor: p.gold,
                activeThumbColor: Colors.white,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: p.line,
                trackOutlineColor: WidgetStatePropertyAll(p.lineStrong.withValues(alpha: 0.4)),
              ),
            ],
          ),
          if (o.restoreUri.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Txt(
                'Android blocks reading your current wallpaper, so set a restore image if you want it put back automatically.',
                style: sansStyle(11, color: p.vermilion, height: 1.25),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              children: [
                SmallButton('Apply now', palette: p, onTap: () => _applyNow(p, o)),
                SmallButton('Restore', palette: p, onTap: () => _restore(p, o)),
                SmallButton('Rename', palette: p, onTap: () => _renameDialog(context, c, o)),
                SmallButton('Remove', palette: p, color: p.vermilion, onTap: () => c.removeObservance(o.id)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------- rename dialog
Future<void> _renameDialog(BuildContext context, DinamController c, Observance o) async {
  final p = Palette.of(context);
  final name = TextEditingController(text: o.name);
  await showFormDialog(
    context,
    title: 'Rename observance',
    onSave: () {
      final nm = name.text.trim();
      if (nm.isEmpty) {
        showToast(context, 'Enter a name');
        return;
      }
      c.replaceObservance(o.copyWith(name: nm));
    },
    body: (ctx) => [
      formLabel(p, 'Name'),
      DinamTextField(controller: name, hint: 'Name'),
    ],
  );
}

// ------------------------------------------------------ add observance flow
Future<void> showAddObservanceDialog(BuildContext context, DinamController c) {
  final p = Palette.of(context);
  return showSheet<void>(
    context,
    builder: (ctx) => Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: SizedBox(
          width: sheetWidth(ctx, 0.92),
          child: _AddObservanceForm(palette: p, controller: c),
        ),
      ),
    ),
  );
}

class _AddObservanceForm extends StatefulWidget {
  const _AddObservanceForm({required this.palette, required this.controller});
  final Palette palette;
  final DinamController controller;

  @override
  State<_AddObservanceForm> createState() => _AddObservanceFormState();
}

class _AddObservanceFormState extends State<_AddObservanceForm> {
  final TextEditingController _name = TextEditingController();
  int _preset = 0;
  late List<int> _tithis = [...observancePresets[0].$2];
  String _wallpaper = '';
  String _restore = '';
  String? _status;
  Color? _statusColor;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String get _summary => _tithis.isEmpty
      ? 'No tithis chosen yet'
      : (_tithis.toList()..sort()).map((n) => Tithi.instance.label(n)).join(', ');

  Future<void> _chooseTithis() async {
    final picked = await showTithiPicker(context, _tithis);
    if (picked == null || !mounted) return;
    setState(() => _tithis = picked.toList()..sort());
  }

  Future<void> _pick({required bool wallpaper}) async {
    final path = await widget.controller.pickImage();
    if (!mounted) return;
    final p = widget.palette;
    if (path == null) {
      setState(() {
        _status = 'Could not read that image';
        _statusColor = p.vermilion;
      });
      return;
    }
    setState(() {
      if (wallpaper) {
        _wallpaper = path;
        _status = 'Wallpaper saved';
      } else {
        _restore = path;
        _status = 'Restore image saved';
      }
      _statusColor = p.patina;
    });
  }

  void _save() {
    if (_tithis.isEmpty) {
      Navigator.of(context).pop();
      showToast(context, 'Choose at least one tithi');
      return;
    }
    final preset = observancePresets[_preset];
    var nm = _name.text.trim();
    if (nm.isEmpty) {
      nm = preset.$2.isEmpty
          ? (_tithis.toList()..sort()).map((n) => shortLabel(n)).join(', ')
          : preset.$1.split(' (').first;
    }
    final id = '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 30)}';
    final o = Observance(
      id: id,
      name: nm,
      tithis: _tithis.toList()..sort(),
      wallpaperUri: _wallpaper,
      restoreUri: _restore,
      enabled: true,
    );
    Navigator.of(context).pop();
    widget.controller.addObservance(o);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return FormCard(
      title: 'New observance',
      palette: p,
      actions: [
        SheetButton('Cancel', filled: false, palette: p, onTap: () => Navigator.of(context).pop()),
        SheetButton('Save', filled: true, palette: p, onTap: _save),
      ],
      children: [
        formLabel(p, 'Name'),
        DinamTextField(controller: _name, hint: 'Name (e.g. Pradosham)', key: const ValueKey('obs_name')),
        formLabel(p, 'Preset'),
        DinamDropdown(
          options: observancePresets.map((e) => e.$1).toList(),
          selected: _preset,
          onChanged: (v) => setState(() {
            _preset = v;
            final preset = observancePresets[v];
            if (preset.$2.isNotEmpty) _tithis = [...preset.$2];
          }),
        ),
        formLabel(p, 'Tithis'),
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 6, 0, 2),
          child: Txt(_summary, style: monoStyle(11, color: p.inkSoft, height: 1.3)),
        ),
        Wrap(
          children: [
            SmallButton('Choose tithis', palette: p, onTap: _chooseTithis),
            SmallButton('Choose wallpaper', palette: p, onTap: () => _pick(wallpaper: true)),
            SmallButton('Choose restore image', palette: p, onTap: () => _pick(wallpaper: false)),
          ],
        ),
        if (_wallpaper.isNotEmpty || _restore.isNotEmpty || _status != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_wallpaper.isNotEmpty)
                  Txt('Wallpaper: chosen', style: monoStyle(10.5, color: p.patina)),
                if (_restore.isNotEmpty)
                  Txt('Restore image: chosen', style: monoStyle(10.5, color: p.patina)),
                if (_status != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Txt(_status!, style: sansStyle(11.5, color: _statusColor ?? p.inkSoft)),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
