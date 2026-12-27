import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/dinam_controller.dart';
import '../core/formats.dart';
import '../core/l10n.dart';
import '../core/tithi.dart';
import 'glyphs.dart';
import 'palette.dart';
import 'txt.dart';

// ------------------------------------------------------------- toast (overlay)
void showToast(BuildContext context, String message) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (ctx) => Positioned(
      left: 24,
      right: 24,
      bottom: 110 + MediaQuery.viewInsetsOf(ctx).bottom,
      child: IgnorePointer(
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xF2141A33),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0x33FFFFFF)),
              ),
              child: Txt(message, style: sansStyle(13.5, color: const Color(0xFFFBF3E3), weight: FontWeight.w500)),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  Future.delayed(const Duration(milliseconds: 1900), () {
    try {
      entry.remove();
    } catch (_) {}
  });
}

// --------------------------------------------------------------- sheet route
Future<T?> showSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final p = Palette.of(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: tr('Close'),
    barrierColor: Colors.black.withValues(alpha: p.dark ? 0.6 : 0.4),
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (ctx, _, _) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        FocusManager.instance.primaryFocus?.unfocus();
      });
      return Material(type: MaterialType.transparency, child: builder(ctx));
    },
    transitionBuilder: (ctx, a, _, child) {
      final curved = CurvedAnimation(
        parent: a,
        curve: const Cubic(0.22, 1.0, 0.36, 1.0),
        reverseCurve: const Cubic(0.4, 0.0, 1.0, 1.0),
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.025), end: Offset.zero).animate(curved),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}

double sheetWidth(BuildContext context, double factor, {double max = 520}) {
  final w = MediaQuery.sizeOf(context).width * factor;
  return w > max ? max : w;
}

// ------------------------------------------------------------ shared widgets
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, required this.accent, required this.palette});
  final String text;
  final Color accent;
  final Palette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 0, 8),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(right: 7),
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          Txt(
            text,
            style: monoStyle(10, weight: FontWeight.bold, em: 0.06, color: accent, height: 1.2),
          ),
        ],
      ),
    );
  }
}

class CardBox extends StatelessWidget {
  const CardBox({super.key, required this.border, required this.palette, required this.children, this.padding});
  final Color border;
  final Palette palette;
  final List<Widget> children;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: padding ?? const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: palette.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

class DividerLine extends StatelessWidget {
  const DividerLine(this.palette, {super.key});
  final Palette palette;
  @override
  Widget build(BuildContext context) => Container(
        height: 1,
        margin: const EdgeInsets.symmetric(vertical: 12),
        color: palette.line,
      );
}

class HintText extends StatelessWidget {
  const HintText(this.text, {super.key, required this.palette});
  final String text;
  final Palette palette;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Txt(text, style: sansStyle(13, color: palette.inkSoft, height: 1.25)),
      );
}

class TagPill extends StatelessWidget {
  const TagPill(this.text, {super.key, required this.bg, required this.fg});
  final String text;
  final Color bg;
  final Color fg;
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 14),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Txt(text, style: monoStyle(9.5, weight: FontWeight.bold, em: 0.05, color: fg, height: 1.2)),
      );
}

class SmallButton extends StatelessWidget {
  const SmallButton(this.label, {super.key, required this.palette, required this.onTap, this.color});
  final String label;
  final Palette palette;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 40,
        constraints: const BoxConstraints(minWidth: 56),
        margin: const EdgeInsets.only(right: 8, top: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: palette.paperDeep,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: palette.line, width: 1),
        ),
        // A Row with mainAxisSize.min keeps the button as wide as its label
        // (Container.alignment would expand it to the full parent width inside
        // a Wrap, stacking buttons that should sit side by side).
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Txt(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: sansStyle(12.5, color: color ?? palette.inkSoft),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SheetButton extends StatelessWidget {
  const SheetButton(this.label, {super.key, required this.filled, required this.palette, required this.onTap});
  final String label;
  final bool filled;
  final Palette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final btn = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? palette.ink : palette.paperDeep,
          borderRadius: BorderRadius.circular(24),
          border: filled ? null : Border.all(color: palette.lineStrong, width: 1),
        ),
        child: Txt(label, style: mediumStyle(14, color: filled ? palette.paper : palette.ink)),
      ),
    );
    if (!filled) return btn;
    return Padding(padding: const EdgeInsets.only(left: 8), child: btn);
  }
}

// ------------------------------------------------------------------- fields
class DinamTextField extends StatelessWidget {
  const DinamTextField({
    super.key,
    required this.controller,
    this.hint = '',
    this.readOnly = false,
    this.onTap,
    this.suffixIcon,
    this.keyboardType,
    this.maxLines = 1,
    this.bottomMargin = 9,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String hint;
  final bool readOnly;
  final VoidCallback? onTap;
  final int? suffixIcon;
  final TextInputType? keyboardType;
  final int maxLines;
  final double bottomMargin;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: bottomMargin),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: keyboardType,
        maxLines: maxLines == 1 && readOnly ? 1 : maxLines,
        autofocus: autofocus,
        style: sansStyle(15.5, color: p.ink),
        cursorColor: p.gold,
        decoration: InputDecoration(
          hintText: hint.isEmpty ? null : tr(hint),
          hintStyle: sansStyle(15.5, color: p.inkSoft),
          filled: true,
          fillColor: p.paperDeep,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: p.line, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: p.gold, width: 1.5),
          ),
          suffixIcon: suffixIcon == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: GlyphIcon(suffixIcon!, color: p.inkSoft, size: 19),
                ),
          suffixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 19),
        ),
      ),
    );
  }
}

Widget formLabel(Palette p, String text) => Padding(
      padding: const EdgeInsets.fromLTRB(2, 6, 0, 6),
      child: Txt(text, style: labelStyle(12.5, color: p.inkSoft, strong: true)),
    );

class DinamDropdown extends StatelessWidget {
  const DinamDropdown({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });
  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final sel = (selected >= 0 && selected < options.length) ? selected : 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: p.paperDeep,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.line, width: 1),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            value: sel,
            isExpanded: true,
            isDense: true,
            dropdownColor: p.cardBg,
            iconEnabledColor: p.inkSoft,
            iconSize: 22,
            style: sansStyle(15, color: p.ink),
            items: [
              for (var i = 0; i < options.length; i++)
                DropdownMenuItem<int>(
                  value: i,
                  child: Txt(options[i], overflow: TextOverflow.ellipsis, style: sansStyle(15, color: p.ink)),
                ),
            ],
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- form dialog
class FormCard extends StatelessWidget {
  const FormCard({super.key, 
    required this.title,
    required this.palette,
    required this.children,
    required this.actions,
  });
  final String title;
  final Palette palette;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.cardBg,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: palette.line, width: 1),
      ),
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Txt(
            title,
            style: displayStyle(27, color: palette.ink, height: 1.05),
          ),
          Container(height: 1, margin: const EdgeInsets.only(top: 12), color: palette.line),
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Row(mainAxisAlignment: MainAxisAlignment.end, children: actions),
          ),
        ],
      ),
    );
  }
}

/// Mirrors the original `showForm`: title, body builder, Cancel + save button.
/// The sheet closes first, then [onSave] runs (so validation toasts land on
/// the screen behind, like the original).
Future<void> showFormDialog(
  BuildContext context, {
  required String title,
  String saveLabel = 'Save',
  required List<Widget> Function(BuildContext) body,
  required VoidCallback onSave,
  String cancelLabel = 'Cancel',
}) {
  final p = Palette.of(context);
  return showSheet<void>(
    context,
    builder: (ctx) {
      final w = sheetWidth(ctx, 0.92);
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: SizedBox(
            width: w,
            child: FormCard(
              title: title,
              palette: p,
              actions: [
                SheetButton(
                  cancelLabel,
                  filled: false,
                  palette: p,
                  onTap: () => Navigator.of(ctx).pop(),
                ),
                SheetButton(
                  saveLabel,
                  filled: true,
                  palette: p,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    onSave();
                  },
                ),
              ],
              children: body(ctx),
            ),
          ),
        ),
      );
    },
  );
}

Future<void> showNoticeDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  required VoidCallback onAction,
}) {
  final p = Palette.of(context);
  return showFormDialog(
    context,
    title: title,
    saveLabel: action,
    onSave: onAction,
    body: (ctx) => [Txt(message, style: sansStyle(14, color: p.inkSoft, height: 1.35))],
  );
}

// ------------------------------------------------------------ place field
class PlaceField extends StatefulWidget {
  const PlaceField({
    super.key,
    required this.controller,
    required this.initialName,
    required this.lat0,
    required this.lon0,
    required this.withCoords,
  });

  final DinamController controller;
  final String initialName;
  final double lat0;
  final double lon0;
  final bool withCoords;

  @override
  State<PlaceField> createState() => PlaceFieldState();
}

class PlaceFieldState extends State<PlaceField> {
  late final TextEditingController _search;
  late final TextEditingController _lat;
  late final TextEditingController _lon;
  late String _chosen;
  String _query = '';
  List<(String, double, double)> _hits = const [];
  List<String> _hitStates = const [];

  @override
  void initState() {
    super.initState();
    _chosen = widget.initialName.trim().isEmpty ? 'Custom' : widget.initialName;
    _search = TextEditingController();
    _lat = TextEditingController(text: widget.lat0.toStringAsFixed(4));
    _lon = TextEditingController(text: widget.lon0.toStringAsFixed(4));
  }

  @override
  void dispose() {
    _search.dispose();
    _lat.dispose();
    _lon.dispose();
    super.dispose();
  }

  void _refilter(String q) {
    final query = q.trim().toLowerCase();
    if (query.isEmpty) {
      _hits = const [];
      _hitStates = const [];
      return;
    }
    final all = widget.controller.places;
    final states = widget.controller.placeStates;
    String st(int i) => i < states.length ? states[i] : '';
    var idx = <int>[];
    for (var i = 0; i < all.length; i++) {
      if (all[i].$1.toLowerCase().startsWith(query)) idx.add(i);
    }
    if (idx.isEmpty) {
      for (var i = 0; i < all.length; i++) {
        final hay = '${all[i].$1} ${st(i)}'.toLowerCase();
        if (hay.contains(query)) idx.add(i);
      }
    }
    // Exact match first, then shorter names, then alphabetical — so "Chen"
    // shows Chennai before long village names.
    idx.sort((a, b) {
      final an = all[a].$1.toLowerCase();
      final bn = all[b].$1.toLowerCase();
      final ae = an == query ? 0 : 1;
      final be = bn == query ? 0 : 1;
      if (ae != be) return ae - be;
      final al = an.startsWith(query) ? 0 : 1;
      final bl = bn.startsWith(query) ? 0 : 1;
      if (al != bl) return al - bl;
      final c = an.length.compareTo(bn.length);
      return c != 0 ? c : an.compareTo(bn);
    });
    final take = idx.take(40).toList();
    _hits = [for (final i in take) all[i]];
    _hitStates = [for (final i in take) st(i)];
  }

  String name() => _chosen.trim().isEmpty ? 'Custom' : _chosen;
  double? lat() => double.tryParse(_lat.text);
  double? lon() => double.tryParse(_lon.text);

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final children = <Widget>[
      formLabel(p, 'Chosen place'),
      Padding(
        padding: const EdgeInsets.fromLTRB(2, 2, 0, 8),
        child: Row(
          children: [
            Icon(Icons.place_rounded, size: 16, color: p.gold),
            const SizedBox(width: 5),
            Expanded(child: Txt(_chosen, style: labelStyle(13.5, color: p.goldDeep, strong: true))),
          ],
        ),
      ),
      formLabel(p, 'Search'),
      DinamTextField(
        controller: _search,
        hint: 'Search a town, city or district',
      ),
      if (_query.isNotEmpty)
        Container(
          margin: const EdgeInsets.only(bottom: 9),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.line, width: 1),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200),
            child: _hits.isEmpty
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
                    child: Txt('No match', style: sansStyle(12.5, color: p.inkSoft)),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: _hits.length,
                    separatorBuilder: (_, _) => Divider(height: 1, thickness: 1, color: p.line),
                    itemBuilder: (context, i) {
                      final hit = _hits[i];
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _chosen = hit.$1;
                            _lat.text = hit.$2.toStringAsFixed(4);
                            _lon.text = hit.$3.toStringAsFixed(4);
                            _search.text = hit.$1;
                            _query = '';
                            _hits = const [];
                            _hitStates = const [];
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                          child: Row(
                            children: [
                              Expanded(child: Txt(hit.$1, style: sansStyle(14.5, color: p.ink, weight: FontWeight.w500))),
                              if (i < _hitStates.length && _hitStates[i].isNotEmpty)
                                Txt(_hitStates[i], style: sansStyle(11.5, color: p.inkSoft)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      if (widget.withCoords) ...[
        formLabel(p, 'Latitude'),
        DinamTextField(controller: _lat, hint: 'Latitude', keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true)),
        formLabel(p, 'Longitude'),
        DinamTextField(controller: _lon, hint: 'Longitude', keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true)),
      ],
    ];
    // The search listener lives here so typing filters in the same frame.
    _search.removeListener(_onSearch);
    _search.addListener(_onSearch);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: children);
  }

  void _onSearch() {
    final q = _search.text;
    if (q == _query) return;
    setState(() {
      _query = q.trim();
      _refilter(q);
    });
  }
}

// ---------------------------------------------------------- date & clock pickers
String _fmtHmAm(int h12, int minute, bool pm) =>
    '${two(h12)}:${two(minute)} ${pm ? 'PM' : 'AM'}';

Future<void> showCalendarPicker(BuildContext context, TextEditingController field) async {
  final p = Palette.of(context);
  await showSheet<void>(
    context,
    builder: (ctx) => _CalendarPicker(palette: p, field: field),
  );
}

class _CalendarPicker extends StatefulWidget {
  const _CalendarPicker({required this.palette, required this.field});
  final Palette palette;
  final TextEditingController field;

  @override
  State<_CalendarPicker> createState() => _CalendarPickerState();
}

class _CalendarPickerState extends State<_CalendarPicker> {
  late int year;
  late int month; // 0-based
  late final int selDay;
  late final int selMonth;
  late final int selYear;
  late final TextEditingController _typed;

  @override
  void initState() {
    super.initState();
    final date = parseDate(widget.field.text);
    final now = DateTime.now();
    year = date != null ? date.$3 : now.year;
    month = (date != null ? date.$2 : now.month) - 1;
    selDay = date != null ? date.$1 : 1;
    selMonth = month;
    selYear = year;
    _typed = TextEditingController(text: fmtDate(selDay, month + 1, year));
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _shift(int delta) {
    setState(() {
      month += delta;
      if (month < 0) {
        month = 11;
        year--;
      } else if (month > 11) {
        month = 0;
        year++;
      }
    });
  }

  Future<void> _pickMonthYear() async {
    final picked = await showMonthYearPicker(context, widget.palette, year, month);
    if (picked != null) {
      setState(() {
        year = picked.$1;
        month = picked.$2;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final firstWeekdaySun0 = DateTime(year, month + 1, 1).weekday % 7;
    final total = firstWeekdaySun0 + daysInMonth;
    final rows = <Widget>[];
    var i = 0;
    while (i < total) {
      final cells = <Widget>[];
      for (var k = 0; k < 7; k++, i++) {
        if (i < firstWeekdaySun0) {
          cells.add(const Expanded(child: SizedBox(height: 42)));
        } else if (i < total) {
          final d = i - firstWeekdaySun0 + 1;
          final isSel = d == selDay && month == selMonth && year == selYear;
          cells.add(
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    widget.field.text = fmtDate(d, month + 1, year);
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSel ? p.gold : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: isSel ? null : Border.all(color: p.gold.withValues(alpha: 0), width: 1),
                    ),
                    child: Txt(
                      '$d',
                      style: sansStyle(14, color: isSel ? p.onGold : p.ink),
                    ),
                  ),
                ),
              ),
            ),
          );
        } else {
          cells.add(const Expanded(child: SizedBox(height: 42)));
        }
      }
      rows.add(Row(children: cells));
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: SizedBox(
          width: sheetWidth(context, 0.93),
          child: Container(
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: p.line, width: 1),
            ),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _arrow(p, '<', () => _shift(-1)),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _pickMonthYear,
                        child: Txt(
                          '${lGregMonth(month)}  $year',
                          textAlign: TextAlign.center,
                          style: monoStyle(11, weight: FontWeight.bold, em: 0.14, color: p.ink),
                        ),
                      ),
                    ),
                    _arrow(p, '>', () => _shift(1)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: DinamTextField(controller: _typed, hint: 'or type dd-mm-yyyy', key: const ValueKey('calendar_typed'))),
                    SheetButton(
                      'Go',
                      filled: true,
                      palette: p,
                      onTap: () {
                        final d = parseDate(_typed.text);
                        if (d == null) {
                          showToast(context, 'Use dd-mm-yyyy');
                        } else {
                          widget.field.text = fmtDate(d.$1, d.$2, d.$3);
                          Navigator.of(context).pop();
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (var wd = 0; wd < 7; wd++)
                      Expanded(
                        child: Txt(
                          L10n.isTa
                              ? lWeekdayShortSun(wd).substring(0, 1)
                              : const ['S', 'M', 'T', 'W', 'T', 'F', 'S'][wd],
                          textAlign: TextAlign.center,
                          style: monoStyle(9.5, color: p.inkSoft),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                ...rows,
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SheetButton('Close', filled: false, palette: p, onTap: () => Navigator.of(context).pop()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _arrow(Palette p, String t, VoidCallback onTap) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Txt(t, style: sansStyle(18, color: p.inkSoft)),
        ),
      );
}

Future<(int, int)?> showMonthYearPicker(BuildContext context, Palette p, int startYear, int startMonth) {
  return showSheet<(int, int)>(
    context,
    builder: (ctx) => _MonthYearPicker(palette: p, startYear: startYear, startMonth: startMonth),
  );
}

class _MonthYearPicker extends StatefulWidget {
  const _MonthYearPicker({required this.palette, required this.startYear, required this.startMonth});
  final Palette palette;
  final int startYear;
  final int startMonth;

  @override
  State<_MonthYearPicker> createState() => _MonthYearPickerState();
}

class _MonthYearPickerState extends State<_MonthYearPicker> {
  late int selMonth = widget.startMonth;
  late int selYear = widget.startYear;
  // 36 dp per year row; centre the selected year ~80 dp from the top.
  late final ScrollController _yearScroll = ScrollController(
    initialScrollOffset: ((selYear - (widget.startYear - 90)) * 36.0 - 80.0).clamp(0.0, double.infinity),
  );

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    Widget cell(String label, bool selected, VoidCallback onTap) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            height: 33,
            margin: const EdgeInsets.symmetric(vertical: 1.5),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: selected ? p.goldPale : null,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Txt(
              label,
              style: selected
                  ? monoStyle(13, weight: FontWeight.bold, color: p.ink)
                  : monoStyle(13, color: p.inkSoft),
            ),
          ),
        );
    return Center(
      child: SizedBox(
        width: sheetWidth(context, 0.85),
        child: Container(
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.line, width: 1),
          ),
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 240,
                child: Row(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          for (var m = 0; m < 12; m++)
                            cell(lGregMonthShort(m), m == selMonth, () => setState(() => selMonth = m)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        controller: _yearScroll,
                        padding: EdgeInsets.zero,
                        itemCount: (widget.startYear + 12) - (widget.startYear - 90) + 1,
                        itemBuilder: (context, idx) {
                          final y = widget.startYear - 90 + idx;
                          return cell('$y', y == selYear, () => setState(() => selYear = y));
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SheetButton('Cancel', filled: false, palette: p, onTap: () => Navigator.of(context).pop()),
                    SheetButton('Go', filled: true, palette: p, onTap: () => Navigator.of(context).pop((selYear, selMonth))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showClockPicker(BuildContext context, TextEditingController field) async {
  final p = Palette.of(context);
  await showSheet<void>(context, builder: (ctx) => _ClockPicker(palette: p, field: field));
}

class _ClockPicker extends StatefulWidget {
  const _ClockPicker({required this.palette, required this.field});
  final Palette palette;
  final TextEditingController field;

  @override
  State<_ClockPicker> createState() => _ClockPickerState();
}

class _ClockPickerState extends State<_ClockPicker> {
  late int hour12;
  late int minute;
  late bool pm;
  final TextEditingController _typed = TextEditingController();

  @override
  void initState() {
    super.initState();
    final t = parseTime(widget.field.text);
    final h24 = t.$1;
    minute = t.$2;
    pm = h24 >= 12;
    hour12 = h24 % 12 == 0 ? 12 : h24 % 12;
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Widget _chip(String t, bool on, VoidCallback onTap) {
    final p = widget.palette;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? p.gold : p.paperDeep,
              borderRadius: BorderRadius.circular(9),
              border: on ? null : Border.all(color: p.line, width: 1),
            ),
            child: Txt(t, style: monoStyle(13, weight: FontWeight.bold, color: on ? p.onGold : p.ink)),
          ),
        ),
      ),
    );
  }

  void _typeGo() {
    final t = _typed.text.toUpperCase();
    final pmPick = t.contains('PM');
    final clean = t.replaceAll('AM', '').replaceAll('PM', '').trim();
    final parts = clean.split(':');
    final h = parts.isNotEmpty ? int.tryParse(parts[0]) : null;
    final m = parts.length > 1 ? int.tryParse(parts[1]) : null;
    if (h == null || m == null || h > 23 || m > 59) {
      showToast(context, 'Use 03:50 PM');
      return;
    }
    setState(() {
      bool newPm;
      if (h > 12) {
        newPm = true;
      } else if (h != 12) {
        newPm = pmPick;
      } else {
        newPm = pmPick;
      }
      pm = newPm;
      hour12 = h == 0 ? 12 : (h > 12 ? h - 12 : h);
      minute = m;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: SizedBox(
          width: sheetWidth(context, 0.9),
          child: Container(
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: p.line, width: 1),
            ),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 4, 0, 12),
                  child: Txt(
                    _fmtHmAm(hour12, minute, pm),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'sans-serif-condensed',
                      fontWeight: FontWeight.bold,
                      fontSize: 40,
                      color: p.ink,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(child: DinamTextField(controller: _typed, hint: 'or type 03:50 PM', key: const ValueKey('clock_typed'))),
                    SheetButton('Go', filled: true, palette: p, onTap: _typeGo),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(3, 0, 0, 4),
                  child: Txt('HOUR', style: monoStyle(9.5, em: 0.1, color: p.inkSoft)),
                ),
                for (final start in const [1, 5, 9])
                  Row(
                    children: [
                      for (var k = 0; k < 4; k++)
                        _chip(two(start + k), start + k == hour12, () => setState(() => hour12 = start + k)),
                    ],
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(3, 8, 0, 4),
                  child: Txt('MINUTE', style: monoStyle(9.5, em: 0.1, color: p.inkSoft)),
                ),
                for (final start in const [0, 20, 40])
                  Row(
                    children: [
                      for (var k = 0; k < 4; k++)
                        _chip(two(start + k * 5), start + k * 5 == minute, () => setState(() => minute = start + k * 5)),
                    ],
                  ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _chip('AM', !pm, () => setState(() => pm = false)),
                    _chip('PM', pm, () => setState(() => pm = true)),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SheetButton('Cancel', filled: false, palette: p, onTap: () => Navigator.of(context).pop()),
                      SheetButton(
                        'Set',
                        filled: true,
                        palette: p,
                        onTap: () {
                          widget.field.text = _fmtHmAm(hour12, minute, pm);
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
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

// ------------------------------------------------------------ tithi picker
Future<List<int>?> showTithiPicker(BuildContext context, List<int> selected) {
  final p = Palette.of(context);
  return showSheet<List<int>>(context, builder: (ctx) => _TithiPicker(palette: p, initial: selected));
}

class _TithiPicker extends StatefulWidget {
  const _TithiPicker({required this.palette, required this.initial});
  final Palette palette;
  final List<int> initial;

  @override
  State<_TithiPicker> createState() => _TithiPickerState();
}

class _TithiPickerState extends State<_TithiPicker> {
  late final Set<int> _sel = {...widget.initial};

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Center(
      child: SizedBox(
        width: sheetWidth(context, 0.92),
        child: Container(
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.line, width: 1),
          ),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Txt('CHOOSE TITHIS', style: monoStyle(10.5, weight: FontWeight.bold, em: 0.14, color: p.inkSoft)),
              const SizedBox(height: 12),
              SizedBox(
                height: 360,
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: 30,
                  itemBuilder: (context, i) {
                    final n = i + 1;
                    return InkWell(
                      onTap: () => setState(() {
                        if (_sel.contains(n)) {
                          _sel.remove(n);
                        } else {
                          _sel.add(n);
                        }
                      }),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 40,
                              height: 40,
                              child: Checkbox(
                                value: _sel.contains(n),
                                onChanged: (v) => setState(() {
                                  if (v == true) {
                                    _sel.add(n);
                                  } else {
                                    _sel.remove(n);
                                  }
                                }),
                                activeColor: p.gold,
                                checkColor: p.onGold,
                                side: BorderSide(color: p.inkSoft, width: 1.5),
                              ),
                            ),
                            Expanded(child: Txt(Tithi.instance.label(n), style: sansStyle(14, color: p.ink))),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SheetButton('Done', filled: true, palette: p, onTap: () => Navigator.of(context).pop(_sel.toList())),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Key helper so text fields can be found in tests.
Key fieldKey(String name) => ValueKey('field_$name');
const Key kButtonCancel = ValueKey('btn_cancel');
