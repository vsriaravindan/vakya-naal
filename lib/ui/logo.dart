import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Vakya Naal's mark: a golden sun rising above a cream palm-leaf manuscript
/// with a cord hole and verse strokes, on a plum night. Same 1024 geometry as
/// design/logo.svg and the Android adaptive icon vectors.
class VakyaMark extends StatelessWidget {
  const VakyaMark({super.key, this.size = 96, this.dim = false});

  final double size;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _VakyaMarkPainter(dim: dim)),
    );
  }
}

class _VakyaMarkPainter extends CustomPainter {
  _VakyaMarkPainter({required this.dim});
  final bool dim;

  static final Path _leaf = Path()
    ..moveTo(214, 592)
    ..cubicTo(214, 538, 258, 502, 318, 500)
    ..lineTo(684, 496)
    ..cubicTo(748, 494, 806, 532, 842, 580)
    ..cubicTo(806, 636, 748, 678, 684, 682)
    ..lineTo(318, 684)
    ..cubicTo(258, 682, 214, 646, 214, 592)
    ..close();

  static final Path _ridge = Path()
    ..moveTo(252, 596)
    ..cubicTo(330, 628, 420, 640, 520, 640)
    ..cubicTo(620, 640, 716, 628, 804, 592);

  static final Path _star = Path()
    ..moveTo(792, 206)
    ..cubicTo(797, 232, 804, 239, 828, 242)
    ..cubicTo(804, 245, 797, 252, 792, 278)
    ..cubicTo(787, 252, 780, 245, 756, 242)
    ..cubicTo(780, 239, 787, 232, 792, 206)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 1024.0;
    canvas.save();
    canvas.scale(s, s);
    final a = dim ? 0.55 : 1.0;

    // Rising sun with a soft glow.
    final sunCenter = const Offset(512, 356);
    canvas.drawCircle(
      sunCenter,
      190,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFF6A93C).withValues(alpha: 0.42 * a),
            const Color(0xFFF6A93C).withValues(alpha: 0.10 * a),
            const Color(0xFFF6A93C).withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.6, 1.0],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: 190)),
    );
    final sunRect = Rect.fromCircle(center: sunCenter, radius: 102);
    canvas.drawCircle(
      sunCenter,
      102,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.26),
          radius: 0.95,
          colors: [
            const Color(0xFFFFF2CC).withValues(alpha: a),
            const Color(0xFFFFC65C).withValues(alpha: a),
            const Color(0xFFE58A2C).withValues(alpha: a),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(sunRect),
    );

    // Four-point kolam star and a quiet dot.
    canvas.drawPath(_star, Paint()..color = const Color(0xFFF2B24C).withValues(alpha: a));
    canvas.drawCircle(const Offset(242, 232), 10, Paint()..color = const Color(0xFFF6E7C6).withValues(alpha: 0.85 * a));

    // Palm-leaf manuscript, tilted 5 degrees.
    canvas.save();
    canvas.translate(512, 590);
    canvas.rotate(-5 * math.pi / 180.0);
    canvas.translate(-512, -590);

    final leafRect = const Rect.fromLTWH(200, 480, 660, 220);
    canvas.drawPath(
      _leaf,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFCF3DE), Color(0xFFF4E3BF), Color(0xFFE4CA98)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(leafRect),
    );
    canvas.drawPath(
      _ridge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFC9933F).withValues(alpha: 0.5 * a),
    );
    // Cord hole.
    canvas.drawCircle(const Offset(296, 572), 16, Paint()..color = const Color(0xFF24122E));
    canvas.drawCircle(
      const Offset(296, 572),
      16,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = const Color(0xFFC9933F),
    );
    // Verse marks.
    final ink = Paint()..color = const Color(0xFF2A1436).withValues(alpha: 0.86);
    for (final x in const [404.0, 456.0, 508.0]) {
      canvas.drawCircle(Offset(x, 560), 12, ink);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(576, 548, 168, 24), const Radius.circular(12)),
      ink,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(576, 592, 108, 24), const Radius.circular(12)),
      ink,
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_VakyaMarkPainter old) => old.dim != dim;
}
