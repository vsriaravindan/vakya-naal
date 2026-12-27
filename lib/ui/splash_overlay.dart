import 'package:material_ui/material_ui.dart';

import 'logo.dart';
import 'palette.dart';
import 'txt.dart';

/// In-app splash: the Vakya Naal mark (sun rising over a palm-leaf
/// manuscript) on a plum night, then the wordmark, Tamil name and credit.
class SplashOverlay extends StatefulWidget {
  const SplashOverlay({super.key, required this.palette, required this.onDone});
  final Palette palette;
  final VoidCallback onDone;

  @override
  State<SplashOverlay> createState() => _SplashOverlayState();
}

class _SplashOverlayState extends State<SplashOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1140));
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  void _start() {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1.0;
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) _finish();
      });
      return;
    }
    _c.forward(from: 0).whenComplete(() {
      if (mounted) _finish();
    });
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    const bg = Color(0xFF1B0E26);
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value * 1140.0; // ms
          final markV = _seg(t, 40, 420, const Cubic(0.22, 1.0, 0.36, 1.0));
          final wordAlpha = _seg(t, 260, 240, const Cubic(0.0, 0.0, 0.2, 1.0));
          final wordSlide = _seg(t, 260, 280, const Cubic(0.22, 1.0, 0.36, 1.0));
          final subAlpha = _seg(t, 360, 260, const Cubic(0.0, 0.0, 0.2, 1.0));
          final creditAlpha = _seg(t, 470, 260, const Cubic(0.0, 0.0, 0.2, 1.0));
          final fade = _seg(t, 900, 240, const Cubic(0.4, 0.0, 1.0, 1.0));
          return Opacity(
            opacity: 1.0 - fade,
            child: Container(
              color: bg,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final h = constraints.maxHeight;
                  return Stack(
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: h * 0.5 - 190,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Opacity(
                              opacity: markV.clamp(0.0, 1.0),
                              child: Transform.scale(
                                scale: 0.84 + 0.16 * markV,
                                child: const VakyaMark(size: 170),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Opacity(
                              opacity: wordAlpha,
                              child: Transform.translate(
                                offset: Offset(0, 8 * (1 - wordSlide)),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Txt(
                                      'Vakya Naal',
                                      textAlign: TextAlign.center,
                                      style: displayStyle(48, color: p.onNight, height: 1.0),
                                    ),
                                    const SizedBox(height: 4),
                                    Txt(
                                      'வாக்கிய நாள்',
                                      textAlign: TextAlign.center,
                                      style: tamilStyle(19, color: p.saffron, weight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Opacity(
                              opacity: subAlpha,
                              child: Txt(
                                'Tamil Vakya panchangam · jathagam · gochara',
                                textAlign: TextAlign.center,
                                style: sansStyle(12, weight: FontWeight.w500, color: p.nightSoft, em: 0.04),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 44,
                        child: Opacity(
                          opacity: creditAlpha,
                          child: Txt(
                            'SRI ARAVINDAN',
                            textAlign: TextAlign.center,
                            style: sansStyle(
                              10,
                              weight: FontWeight.w600,
                              em: 0.3,
                              color: p.nightSoft,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  /// 0..1 progress of a segment starting at [delayMs] with [durMs].
  static double _seg(double t, double delayMs, double durMs, Curve curve) {
    final x = ((t - delayMs) / durMs).clamp(0.0, 1.0);
    return curve.transform(x);
  }
}
