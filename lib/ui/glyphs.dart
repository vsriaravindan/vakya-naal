import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

import '../core/l10n.dart';
import 'palette.dart';

// ---------------------------------------------------------------- Icon paths
const String _about = 'M21 12 C21 16.97 16.97 21 12 21 C7.03 21 3 16.97 3 12 C3 7.03 7.03 3 12 3 C16.97 3 21 7.03 21 12 Z M12 11 L12 16.5 M12 7.5 L12 7.51';
const String _apply = 'M20.5 3.5 L12.5 11.5 M14.63 13.61 L10.39 9.37 C7.63 10.43 4.95 14.81 4.52 19.48 C9.19 19.05 13.57 16.37 14.63 13.61 Z';
const String _calendar = 'M6 5 L18 5 C19.38 5 20.5 6.12 20.5 7.5 L20.5 18 C20.5 19.38 19.38 20.5 18 20.5 L6 20.5 C4.62 20.5 3.5 19.38 3.5 18 L3.5 7.5 C3.5 6.12 4.62 5 6 5 Z M3.5 10 L20.5 10 M8 2.5 L8 6.5 M16 2.5 L16 6.5 M12 15.25 L12 15.26';
const String _chart = 'M5.5 3 L18.5 3 C19.88 3 21 4.12 21 5.5 L21 18.5 C21 19.88 19.88 21 18.5 21 L5.5 21 C4.12 21 3 19.88 3 18.5 L3 5.5 C3 4.12 4.12 3 5.5 3 Z M7.5 7.5 L16.5 7.5 L16.5 16.5 L7.5 16.5 Z M7.5 3 L7.5 7.5 M12 3 L12 7.5 M16.5 3 L16.5 7.5 M7.5 16.5 L7.5 21 M12 16.5 L12 21 M16.5 16.5 L16.5 21 M3 7.5 L7.5 7.5 M3 12 L7.5 12 M3 16.5 L7.5 16.5 M16.5 7.5 L21 7.5 M16.5 12 L21 12 M16.5 16.5 L21 16.5 M12 12 L12 12.01';
const String _chevron = 'M6 9 L12 15 L18 9';
const String _clock = 'M21 12 C21 16.97 16.97 21 12 21 C7.03 21 3 16.97 3 12 C3 7.03 7.03 3 12 3 C16.97 3 21 7.03 21 12 Z M12 7 L12 12 L15.5 14';
const String _panchangam = 'M6 3 L14 3 L18 7 L18 21 L6 21 Z M14 3 L14 7 L18 7 M9 11.5 L15 11.5 M9 15 L15 15 M9 18 L13 18';
const String _panchangamSeal = 'M12 1.5 C17.8 1.5 22.5 6.2 22.5 12 C22.5 17.8 17.8 22.5 12 22.5 C6.2 22.5 1.5 17.8 1.5 12 C1.5 6.2 6.2 1.5 12 1.5 Z M12 6 L12 18 M6 12 L18 12 M12 6 L18 6 M18 12 L18 18 M12 18 L6 18 M6 12 L6 6';
const String _restore = 'M8.5 4.5 L4.5 8.5 L8.5 12.5 M4.5 8.5 L14 8.5 C17.6 8.5 20 11 20 14.25 C20 17.5 17.6 20 14 20 L8.5 20';
const String _search = 'M17 10.5 C17 14.09 14.09 17 10.5 17 C6.91 17 4 14.09 4 10.5 C4 6.91 6.91 4 10.5 4 C14.09 4 17 6.91 17 10.5 Z M15.1 15.1 L20.5 20.5';
const String _shraddha = 'M12 8.5 C8.5 7 8.5 4.5 12 2.5 C15.5 4.5 15.5 7 12 8.5 Z M15.5 12 C17 8.5 19.5 8.5 21.5 12 C19.5 15.5 17 15.5 15.5 12 Z M12 15.5 C15.5 17 15.5 19.5 12 21.5 C8.5 19.5 8.5 17 12 15.5 Z M8.5 12 C7 15.5 4.5 15.5 2.5 12 C4.5 8.5 7 8.5 8.5 12 Z M12 12 L12 12.01';
const String _today = 'M18 4.52 C16.52 3.53 14.78 3 13 3 C8.03 3 4 7.03 4 12 C4 16.97 8.03 21 13 21 C14.78 21 16.52 20.47 18 19.48 C13.67 19.77 10 16.34 10 12 C10 7.66 13.67 4.23 18 4.52 Z M19.3 12 C19.3 13.27 18.27 14.3 17 14.3 C15.73 14.3 14.7 13.27 14.7 12 C14.7 10.73 15.73 9.7 17 9.7 C18.27 9.7 19.3 10.73 19.3 12 Z';
const String _vratham = 'M12 2.5 C13.6 4.7 15.2 6.5 15.2 9.1 C15.2 11.1 13.8 12.5 12 12.5 C10.2 12.5 8.8 11.1 8.8 9.1 C8.8 6.5 10.4 4.7 12 2.5 Z M3 15.5 L21 15.5 C21 19 17 21 12 21 C7 21 3 19 3 15.5 Z';
const String _warning = 'M12 3 L22 20.5 L2 20.5 Z M12 9.5 L12 14 M12 17.3 L12 17.31';

const Map<int, String> _iconSources = {
  0: _calendar,
  1: _clock,
  2: _today,
  3: _vratham,
  4: _shraddha,
  5: _chart,
  6: _about,
  7: _search,
  8: _chevron,
  9: _apply,
  10: _restore,
  11: _warning,
  12: _panchangam,
  13: _panchangamSeal,
};

/// Same SVG-subset path parser the original uses (M, L, C, Z; absolute only).
Path parseSvgPath(String d) {
  final re = RegExp(r'[MLCZmlcz]|-?\d*\.?\d+');
  final tokens = re.allMatches(d).map((m) => m.group(0)!).toList();
  final p = Path();
  var i = 0;
  var cmd = 'M';
  double f(int idx) => double.parse(tokens[idx]);
  while (i < tokens.length) {
    final t = tokens[i];
    if (t.length == 1 && RegExp(r'[A-Za-z]').hasMatch(t)) {
      cmd = t;
      i++;
      if (cmd == 'Z' || cmd == 'z') p.close();
    } else {
      switch (cmd) {
        case 'C':
        case 'c':
          p.cubicTo(f(i), f(i + 1), f(i + 2), f(i + 3), f(i + 4), f(i + 5));
          i += 6;
        case 'L':
        case 'l':
          p.lineTo(f(i), f(i + 1));
          i += 2;
        case 'M':
        case 'm':
          p.moveTo(f(i), f(i + 1));
          i += 2;
        default:
          i++;
      }
    }
  }
  return p;
}

final Map<int, Path> _iconCache = {};
Path iconPath(int kind) {
  return _iconCache.putIfAbsent(kind, () => parseSvgPath(_iconSources[kind] ?? _warning));
}

double iconStrokeWidth(int kind) => kind == 11 ? 2.25 : 1.75;

/// Kind constants (match the original integer ids).
class GlyphKind {
  static const int calendar = 0;
  static const int clock = 1;
  static const int today = 2;
  static const int vratham = 3;
  static const int shraddha = 4;
  static const int chart = 5;
  static const int about = 6;
  static const int search = 7;
  static const int chevron = 8;
  static const int apply = 9;
  static const int restore = 10;
  static const int warning = 11;
  static const int panchangam = 12;
  static const int panchangamSeal = 13;
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.kind, this.color);
  final int kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scale = math.min(size.width, size.height) / 24.0;
    canvas.save();
    canvas.translate((size.width - 24 * scale) / 2, (size.height - 24 * scale) / 2);
    canvas.scale(scale, scale);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = color
      ..strokeWidth = iconStrokeWidth(kind)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(iconPath(kind), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.kind != kind || old.color != color;
}

/// Line icon (the original `Glyph` drawable) sized to [size] dp.
class GlyphIcon extends StatelessWidget {
  const GlyphIcon(this.kind, {super.key, required this.color, required this.size});
  final int kind;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _IconPainter(kind, color)),
    );
  }
}

// ----------------------------------------------------------- Calendar glyphs
const Map<String, String> calendarGlyphPaths = {
  'DEEPAM': 'M3.5 13 C4.2 18 8 21 12 21 C16 21 19.8 18 20.5 13 Z M12 10.2 C9.6 8.8 9.8 6.2 12 3 C14.2 6.2 14.4 8.8 12 10.2 Z',
  'DEEPAM_ROW': 'M2.5 15.2 C2.8 18.6 3.8 19.6 4.9 19.6 C6 19.6 7 18.6 7.3 15.2 Z M4.9 12.2 L4.9 6.4 M9.6 15.2 C9.9 18.6 10.9 19.6 12 19.6 C13.1 19.6 14.1 18.6 14.4 15.2 Z M12 12.2 L12 6.4 M16.7 15.2 C17 18.6 18 19.6 19.1 19.6 C20.2 19.6 21.2 18.6 21.5 15.2 Z M19.1 12.2 L19.1 6.4',
  'PONGAL_POT': 'M7 11.8 C3.4 13.2 3.4 19.2 8 20.8 L16 20.8 C20.6 19.2 20.6 13.2 17 11.8 M6.4 11.8 L17.6 11.8 M8.2 11.8 C6.2 11.8 6.2 8.6 8.6 8.6 C8.6 6 11.8 5.4 12.3 7.4 C13.6 5.4 16.4 6.2 16 8.6 C18 8.8 18 11.8 15.8 11.8 M12.6 14.6 L12.6 18.2',
  'MODAK': 'M12 3 C12.6 5 18.8 7 18.8 13.4 C18.8 18 16 20.8 12 20.8 C8 20.8 5.2 18 5.2 13.4 C5.2 7 11.4 5 12 3 Z M12 6.6 C9.4 9 8.6 14 10 19.6 M12 6.6 C14.6 9 15.4 14 14 19.6',
  'VEL': 'M18.13 4.12 C18.6 9.05 16.01 12.36 11.11 13.1 C10.65 8.17 13.24 4.86 18.13 4.12 Z M7.55 13.11 L11.97 16.56 M11.11 13.1 L5.82 19.88',
  'KALASH': 'M8.6 12.4 C5 14 4.6 19.2 8.8 20.8 L15.2 20.8 C19.4 19.2 19 14 15.4 12.4 Z M14.9 8.2 C14.9 9.8 13.6 11.1 12 11.1 C10.4 11.1 9.1 9.8 9.1 8.2 C9.1 6.6 10.4 5.3 12 5.3 C13.6 5.3 14.9 6.6 14.9 8.2 Z M9.6 9.6 C6.6 9.4 4.4 7.4 3.8 4.2 C7.2 4.4 9.4 6.4 9.6 9.6 Z M14.4 9.6 C17.4 9.4 19.6 7.4 20.2 4.2 C16.8 4.4 14.6 6.4 14.4 9.6 Z',
  'WAVE': 'M2.5 6.5 C4.4 3.9 5.35 3.9 7.25 6.5 C9.15 9.1 10.1 9.1 12 6.5 C13.9 3.9 14.85 3.9 16.75 6.5 C18.65 9.1 19.6 9.1 21.5 6.5 M2.5 12 C4.4 9.4 5.35 9.4 7.25 12 C9.15 14.6 10.1 14.6 12 12 C13.9 9.4 14.85 9.4 16.75 12 C18.65 14.6 19.6 14.6 21.5 12 M2.5 17.5 C4.4 14.9 5.35 14.9 7.25 17.5 C9.15 20.1 10.1 20.1 12 17.5 C13.9 14.9 14.85 14.9 16.75 17.5 C18.65 20.1 19.6 20.1 21.5 17.5',
  'KOLAM': 'M12 12 C12 9.2 14 7 17 6.2 C17.6 9.2 15.2 12 12 12 Z M12 12 C14.8 12 17 14 17.8 17 C14.8 17.6 12 15.2 12 12 Z M12 12 C12 14.8 10 17 7 17.8 C6.4 14.8 8.8 12 12 12 Z M12 12 C9.2 12 7 10 6.2 7 C9.2 6.4 12 8.8 12 12 Z M12.9 3.8 C12.9 4.3 12.5 4.7 12 4.7 C11.5 4.7 11.1 4.3 11.1 3.8 C11.1 3.3 11.5 2.9 12 2.9 C12.5 2.9 12.9 3.3 12.9 3.8 Z M21.1 12 C21.1 12.5 20.7 12.9 20.2 12.9 C19.7 12.9 19.3 12.5 19.3 12 C19.3 11.5 19.7 11.1 20.2 11.1 C20.7 11.1 21.1 11.5 21.1 12 Z M12.9 20.2 C12.9 20.7 12.5 21.1 12 21.1 C11.5 21.1 11.1 20.7 11.1 20.2 C11.1 19.7 11.5 19.3 12 19.3 C12.5 19.3 12.9 19.7 12.9 20.2 Z M4.7 12 C4.7 12.5 4.3 12.9 3.8 12.9 C3.3 12.9 2.9 12.5 2.9 12 C2.9 11.5 3.3 11.1 3.8 11.1 C4.3 11.1 4.7 11.5 4.7 12 Z',
  'TRISHUL': 'M12 2.5 L12 21.5 M5.5 4.5 C5.5 9.8 8 13.4 12 13.4 C16 13.4 18.5 9.8 18.5 4.5 M5.5 4.5 L5.5 2.5 M18.5 4.5 L18.5 2.5 M9.4 17 L14.6 17',
  'VEENA': 'M13.17 18.97 C11.67 20.89 8.7 21.06 6.52 19.36 C4.35 17.66 3.79 14.73 5.29 12.81 C6.79 10.9 9.76 10.73 11.94 12.43 C14.12 14.13 14.67 17.06 13.17 18.97 Z M11.94 12.43 L18.47 4.07 M14.5 8.34 C13.72 9.34 12.27 9.51 11.27 8.73 C10.27 7.95 10.09 6.5 10.88 5.5 C11.66 4.5 13.1 4.32 14.1 5.11 C15.11 5.89 15.28 7.33 14.5 8.34 Z M16.4 3.47 L19.55 5.93',
  'AYUDHA': 'M10.38 5.5 L10.55 2.81 L13.45 2.81 L13.62 5.5 L15.45 6.26 L17.47 4.48 L19.52 6.53 L17.74 8.55 L18.5 10.38 L21.19 10.55 L21.19 13.45 L18.5 13.62 L17.74 15.45 L19.52 17.47 L17.47 19.52 L15.45 17.74 L13.62 18.5 L13.45 21.19 L10.55 21.19 L10.38 18.5 L8.55 17.74 L6.53 19.52 L4.48 17.47 L6.26 15.45 L5.5 13.62 L2.81 13.45 L2.81 10.55 L5.5 10.38 L6.26 8.55 L4.48 6.53 L6.53 4.48 L8.55 6.26 Z M14.7 12 C14.7 13.49 13.49 14.7 12 14.7 C10.51 14.7 9.3 13.49 9.3 12 C9.3 10.51 10.51 9.3 12 9.3 C13.49 9.3 14.7 10.51 14.7 12 Z',
  'BOW': 'M6.5 3 C15 5.5 15 18.5 6.5 21 M6.5 3 L6.5 21 M3 12 L21 12 M17.6 8.8 L21 12 L17.6 15.2',
  'BULL': 'M7.4 6.6 C6 5.4 5 4.2 4.6 2.8 M16.6 6.6 C18 5.4 19 4.2 19.4 2.8 M7.4 8.6 C7.4 6.6 9.4 5.4 12 5.4 C14.6 5.4 16.6 6.6 16.6 8.6 C16.6 12.4 14.8 15.6 12 15.6 C9.2 15.6 7.4 12.4 7.4 8.6 Z M9.2 9 L10.6 9 M13.4 9 L14.8 9 M10.4 13 L10.4 14.2 M13.6 13 L13.6 14.2',
  'COW': 'M3.8 5.2 C6.4 6.2 7.6 8 8 10.2 M20.2 5.2 C17.6 6.2 16.4 8 16 10.2 M6.2 4.2 C6.9 6.6 8.4 8.4 10.4 9.2 M17.8 4.2 C17.1 6.6 15.6 8.4 13.6 9.2 M8 10.6 C8 8.4 9.7 7 12 7 C14.3 7 16 8.4 16 10.6 C16 15.4 14.4 19.6 12 19.6 C9.6 19.6 8 15.4 8 10.6 Z M10.4 13 L10.4 14 M13.6 13 L13.6 14 M12 19.6 L12 21.2',
  'KIRUTHIGAI': 'M12 2.6 C8.6 7.4 8.2 11.6 12 14.4 C15.8 11.6 15.4 7.4 12 2.6 Z M9.4 18 L14.6 18',
  'EKADASI': 'M17.17 4.67 C13.44 2.01 8.3 2.58 5.24 6 C2.19 9.42 2.19 14.58 5.24 18 C8.3 21.42 13.44 21.99 17.17 19.33 L17.17 19.33 C14.31 19.73 11.48 18.43 9.92 15.99 C8.36 13.56 8.36 10.44 9.92 8.01 C11.48 5.57 14.31 4.27 17.17 4.67 Z M21.05 7.6 C21.05 8.32 20.47 8.9 19.75 8.9 C19.03 8.9 18.45 8.32 18.45 7.6 C18.45 6.88 19.03 6.3 19.75 6.3 C20.47 6.3 21.05 6.88 21.05 7.6 Z',
  'PRADOSHAM': 'M8.29 3.05 C6.79 4.98 7.02 7.74 8.82 9.4 C10.61 11.06 13.39 11.06 15.18 9.4 C16.98 7.74 17.21 4.98 15.71 3.05 L15.71 3.05 C15.96 4.53 15.31 6.01 14.06 6.83 C12.81 7.65 11.19 7.65 9.94 6.83 C8.69 6.01 8.04 4.53 8.29 3.05 Z M7.49 16.44 C7.86 19.82 9.74 20.95 12 20.95 C14.26 20.95 16.14 19.82 16.51 16.44 Z M12 14.56 L12 13.43',
  'MOON_FULL': 'M21.2 12 C21.2 17.08 17.08 21.2 12 21.2 C6.92 21.2 2.8 17.08 2.8 12 C2.8 6.92 6.92 2.8 12 2.8 C17.08 2.8 21.2 6.92 21.2 12 Z M16.4 12 C16.4 14.43 14.43 16.4 12 16.4 C9.57 16.4 7.6 14.43 7.6 12 C7.6 9.57 9.57 7.6 12 7.6 C14.43 7.6 16.4 9.57 16.4 12 Z',
  'MOON_NEW': 'M20.6 12 C20.6 16.75 16.75 20.6 12 20.6 C7.25 20.6 3.4 16.75 3.4 12 C3.4 7.25 7.25 3.4 12 3.4 C16.75 3.4 20.6 7.25 20.6 12 Z',
  'STAR': 'M12 3 L14.41 9.28 L21.13 9.63 L15.9 13.87 L17.64 20.37 L12 16.7 L6.36 20.37 L8.1 13.87 L2.87 9.63 L9.59 9.28 Z',
  'NAMAM': 'M6.2 3 L7.8 14.6 C8.2 18.4 9.8 20.8 12 20.8 C14.2 20.8 15.8 18.4 16.2 14.6 L17.8 3 M12 5.6 L12 15.6',
  'THALI': 'M4.5 2.7 C5.5 9.7 8.6 13.1 12 13.9 C15.4 13.1 18.5 9.7 19.5 2.7 M15.4 17.9 C15.4 19.78 13.88 21.3 12 21.3 C10.12 21.3 8.6 19.78 8.6 17.9 C8.6 16.02 10.12 14.5 12 14.5 C13.88 14.5 15.4 16.02 15.4 17.9 Z',
  'SHRADDHAM': 'M3.5 6.6 C7 4 10 8.8 13 6.2 C16 3.8 18 5.8 20.5 5 L20.5 17.2 C18 18 16 16 13 18.4 C10 20.8 7 16 3.5 18.6 Z M3.5 12.6 C7 10 10 14.8 13 12.2 C16 9.8 18 11.8 20.5 11',
};

final Map<String, Path> _calendarCache = {};
Path? calendarGlyphPath(String id) {
  final src = calendarGlyphPaths[id];
  if (src == null) return null;
  return _calendarCache.putIfAbsent(id, () => parseSvgPath(src));
}

class _CalendarGlyphPainter extends CustomPainter {
  _CalendarGlyphPainter(this.id, this.color, this.density);
  final String id;
  final Color color;
  final double density;

  @override
  void paint(Canvas canvas, Size size) {
    final path = calendarGlyphPath(id);
    if (path == null || size.isEmpty) return;
    final scale = math.min(size.width, size.height) / 24.0;
    canvas.save();
    canvas.scale(scale, scale);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (density * 1.75) / 2.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CalendarGlyphPainter old) =>
      old.id != id || old.color != color || old.density != density;
}

/// Festival glyph (the original `CalendarGlyph`).
class CalendarGlyphIcon extends StatelessWidget {
  const CalendarGlyphIcon(this.id, {super.key, required this.color, required this.size});
  final String id;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CalendarGlyphPainter(id, color, MediaQuery.devicePixelRatioOf(context)),
      ),
    );
  }
}

// ------------------------------------------------------------- Moon glyph
class MoonGlyph extends StatefulWidget {
  const MoonGlyph({
    super.key,
    required this.litFraction,
    required this.waning,
    required this.unlitColor,
    required this.litColor,
    required this.ringColor,
    this.size = 26,
    this.delayMs = 0,
  });

  final double litFraction;
  final bool waning;
  final Color unlitColor;
  final Color litColor;
  final Color ringColor;
  final double size;
  final int delayMs;

  @override
  State<MoonGlyph> createState() => _MoonGlyphState();
}

class _MoonGlyphState extends State<MoonGlyph> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _sweep;
  bool _started = false;
  Timer? _delay;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 240));
    _sweep = CurvedAnimation(parent: _c, curve: const Cubic(0.0, 0.0, 0.2, 1.0));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
      return;
    }
    _delay = Timer(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _c.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _sweep,
        builder: (context, _) => CustomPaint(
          painter: _MoonPainter(
            k: (widget.litFraction * _sweep.value).clamp(0.0, 1.0),
            waning: widget.waning,
            unlit: widget.unlitColor,
            lit: widget.litColor,
            ring: widget.ringColor,
            density: MediaQuery.devicePixelRatioOf(context),
          ),
        ),
      ),
    );
  }
}

class _MoonPainter extends CustomPainter {
  _MoonPainter({
    required this.k,
    required this.waning,
    required this.unlit,
    required this.lit,
    required this.ring,
    required this.density,
  });
  final double k;
  final bool waning;
  final Color unlit;
  final Color lit;
  final Color ring;
  final double density;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final c = w / 2.0;
    final r = (w / 2.0) - (1.0 * density);
    if (r <= 0) return;
    final fill = Paint()..style = PaintingStyle.fill;
    fill.color = unlit;
    canvas.drawCircle(Offset(c, c), r, fill);
    if (k > 0.97) {
      fill.color = lit;
      canvas.drawCircle(Offset(c, c), r, fill);
    } else if (k >= 0.03) {
      fill.color = lit;
      final path = _litPath(c, r, k);
      if (waning) {
        canvas.save();
        canvas.translate(c, c);
        canvas.scale(-1.0, 1.0);
        canvas.translate(-c, -c);
        canvas.drawPath(path, fill);
        canvas.restore();
      } else {
        canvas.drawPath(path, fill);
      }
    }
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = density
      ..color = ring;
    canvas.drawCircle(Offset(c, c), r, ringPaint);
  }

  Path _litPath(double c, double r, double k) {
    final path = Path();
    final s = (2.0 * k) - 1.0;
    final rx = s.abs() * r;
    path.moveTo(c, c - r);
    path.arcTo(Rect.fromLTRB(c - r, c - r, c + r, c + r), -math.pi / 2, math.pi, false);
    if (rx < 0.25 * density) {
      path.lineTo(c, c - r);
    } else {
      final rect = Rect.fromLTRB(c - rx, c - r, c + rx, c + r);
      path.arcTo(rect, math.pi / 2, s < 0 ? -math.pi : math.pi, false);
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(_MoonPainter old) =>
      old.k != k || old.waning != waning || old.lit != lit || old.unlit != unlit || old.ring != ring;
}

// -------------------------------------------------------------- Ring view
class RingView extends StatelessWidget {
  const RingView(
    this.daysLeft, {
    super.key,
    required this.accent,
    required this.track,
    required this.label,
    required this.muted,
    this.size = 60,
    this.reveal = 1.0,
  });

  final int daysLeft;
  final Color accent;
  final Color track;
  final Color label;
  final Color muted;
  final double size;
  final double reveal;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          daysLeft: daysLeft,
          accent: accent,
          track: track,
          label: label,
          muted: muted,
          reveal: reveal,
          density: MediaQuery.devicePixelRatioOf(context),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.daysLeft,
    required this.accent,
    required this.track,
    required this.label,
    required this.muted,
    required this.reveal,
    required this.density,
  });

  final int daysLeft;
  final Color accent;
  final Color track;
  final Color label;
  final Color muted;
  final double reveal;
  final double density;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = density * 3.2;
    final pad = (density * 1.5) + stroke;
    final box = Rect.fromLTRB(pad, pad, w - pad, h - pad);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawArc(box, 0, math.pi * 2, false, ring);
    final days = daysLeft < 0 ? 0 : daysLeft;
    final elapsed = (1.0 - (days / 365.0)).clamp(0.0, 1.0) * reveal;
    if (elapsed > 0.001) {
      ring.color = accent;
      canvas.drawArc(box, -math.pi / 2, elapsed * math.pi * 2, false, ring);
    }
    final bigSize = math.min(w, h) * 0.34;
    final cx = w / 2.0;
    final cy = h / 2.0;
    final big = TextPainter(
      text: TextSpan(
        text: '$daysLeft',
        style: TextStyle(
          fontFamily: 'sans-serif-condensed',
          fontWeight: FontWeight.bold,
          fontSize: bigSize,
          color: label,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    big.paint(canvas, Offset(cx - big.width / 2, cy + bigSize * 0.34 - big.height * 0.78));

    final smallSize = math.min(w, h) * 0.14;
    final small = TextPainter(
      text: TextSpan(
        text: L10n.isTa ? 'நாட்கள்' : 'DAYS',
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: smallSize,
          letterSpacing: 0.08 * smallSize,
          color: muted,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    small.paint(
      canvas,
      Offset(
        cx - small.width / 2,
        cy + bigSize * 0.34 + smallSize * 1.5 - small.height * 0.78,
      ),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.daysLeft != daysLeft || old.reveal != reveal || old.accent != accent || old.track != track || old.label != label;
}

// ------------------------------------------------------------- Chevron view
class ChevronView extends StatelessWidget {
  const ChevronView({super.key, required this.open, required this.color, this.size = 22});
  final bool open;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ChevronPainter(open, color, MediaQuery.devicePixelRatioOf(context))),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  _ChevronPainter(this.open, this.color, this.density);
  final bool open;
  final Color color;
  final double density;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = density * 1.8
      ..color = color;
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final dx = w * 0.22;
    final dy = h * 0.13;
    if (!open) {
      canvas.drawLine(Offset(cx - dx, cy - dy), Offset(cx, cy + dy), paint);
      canvas.drawLine(Offset(cx, cy + dy), Offset(cx + dx, cy - dy), paint);
    } else {
      canvas.drawLine(Offset(cx - dx, cy + dy), Offset(cx, cy - dy), paint);
      canvas.drawLine(Offset(cx, cy - dy), Offset(cx + dx, cy + dy), paint);
    }
  }

  @override
  bool shouldRepaint(_ChevronPainter old) => old.open != open || old.color != color;
}

// -------------------------------------------------------------- Seal button
/// Dark gradient button with a top highlight line and a press ring.
class SealButton extends StatefulWidget {
  const SealButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.palette,
    this.height = 44,
    this.fontSize = 14,
    this.expand = false,
  });

  final String label;
  final VoidCallback onTap;
  final Palette palette;
  final double height;
  final double fontSize;
  final bool expand;

  @override
  State<SealButton> createState() => _SealButtonState();
}

class _SealButtonState extends State<SealButton> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  bool _down = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      reverseDuration: const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final lit = p.dark ? const Color(0xFFFFFFFF) : const Color(0xFF2B2B2B);
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {
          setState(() => _down = true);
          _c.forward();
        },
        onTapUp: (_) {
          setState(() => _down = false);
          _c.reverse();
        },
        onTapCancel: () {
          setState(() => _down = false);
          _c.reverse();
        },
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, child) {
            final v = Curves.easeOutCubic.transform(_c.value);
            final ring = _c.value * 0.28;
            return Transform.scale(
              scale: 1.0 - (0.03 * (_down ? v : 0)),
              child: CustomPaint(
                foregroundPainter: _SealPainter(
                  ringAlpha: ring,
                  ringColor: p.paper,
                  highlight: p.dark ? const Color(0x33FFFFFF) : const Color(0x40FFFFFF),
                  density: MediaQuery.devicePixelRatioOf(context),
                ),
                child: child,
              ),
            );
          },
          child: Container(
            height: widget.height,
            constraints: const BoxConstraints(minWidth: 64),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [lit, p.ink],
              ),
            ),
            child: Text(
              tr(widget.label),
              style: mediumStyle(widget.fontSize, color: p.paper),
            ),
          ),
        ),
      ),
    );
  }
}

class _SealPainter extends CustomPainter {
  _SealPainter({required this.ringAlpha, required this.ringColor, required this.highlight, required this.density});
  final double ringAlpha;
  final Color ringColor;
  final Color highlight;
  final double density;

  @override
  void paint(Canvas canvas, Size size) {
    final hl = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = density
      ..color = highlight;
    const inset = 1.0;
    const r = 10.0;
    canvas.drawLine(
      Offset((inset + r) * density, inset * density),
      Offset(((size.width / density) - inset - r) * density, inset * density),
      hl,
    );
    if (ringAlpha <= 0.01) return;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = density
      ..color = ringColor.withValues(alpha: ringAlpha.clamp(0.0, 1.0));
    final i = 3.0 * density;
    final rr = 7.0 * density;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(i, i, size.width - i, size.height - i), Radius.circular(rr)), ring);
  }

  @override
  bool shouldRepaint(_SealPainter old) => old.ringAlpha != ringAlpha;
}
