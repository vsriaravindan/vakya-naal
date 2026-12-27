import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'palette.dart';
import 'txt.dart';

/// Surface card of the 2.0 design system: warm card, hairline border, soft
/// 22 dp corners. No drop shadows — depth comes from the paper tones.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin = const EdgeInsets.only(bottom: 14),
    this.color,
    this.border,
    this.radius = 22,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final Color? color;
  final Color? border;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final body = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.cardBg,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border ?? p.line, width: 1),
      ),
      child: child,
    );
    final wrapped = onTap == null
        ? body
        : GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: body);
    return Padding(padding: margin, child: wrapped);
  }
}

/// Deep indigo panel used for the hero moments (today's tithi, gochara score,
/// chart grids, month summary).
class NightPanel extends StatelessWidget {
  const NightPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.margin = const EdgeInsets.only(bottom: 14),
    this.radius = 26,
  });

  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: margin,
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(p.night, p.saffron, p.dark ? 0.07 : 0.05)!,
              Color.lerp(p.night, Colors.black, p.dark ? 0.22 : 0.34)!,
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -46,
              top: -46,
              child: IgnorePointer(
                child: Container(
                  width: 170,
                  height: 170,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        p.saffron.withValues(alpha: 0.30),
                        p.saffron.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

/// Section heading with an optional trailing action. Sentence case label,
/// serif title.
class SectionHead extends StatelessWidget {
  const SectionHead({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(4, 10, 4, 10),
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Txt(title, style: displayStyle(24, color: p.ink, height: 1.05)),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Txt(subtitle!, style: sansStyle(12.5, color: p.inkSoft, height: 1.3)),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Rounded pill. [tone] picks a semantic pair from the palette.
class Pill extends StatelessWidget {
  const Pill(
    this.text, {
    super.key,
    this.tone = 'neutral',
    this.icon,
    this.onTap,
    this.filled = true,
    this.textColor,
    this.fontSize = 12,
    this.dense = false,
  });

  final String text;
  final String tone;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool filled;
  final Color? textColor;
  final double fontSize;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final fg = textColor ?? (tone == 'night' ? p.onNight : p.strongFor(tone));
    final bg = filled
        ? (tone == 'night' ? p.night : p.softFor(tone))
        : Colors.transparent;
    final child = Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 9 : 12, vertical: dense ? 4 : 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
        border: filled ? null : Border.all(color: p.lineStrong, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Txt(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
                color: fg,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return child;
    return GestureDetector(key: key, behavior: HitTestBehavior.opaque, onTap: onTap, child: child);
  }
}

/// Primary action button (indigo in light, cream-on-indigo in dark).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.label, {super.key, required this.onTap, this.icon, this.expand = true, this.tone, this.height = 48});

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool expand;
  final Color? tone;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final bg = tone ?? p.ink;
    final fg = tone == null ? p.paper : Colors.white;
    final content = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(26)),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) Icon(icon, size: 18, color: fg),
            if (icon != null) const SizedBox(width: 8),
            Flexible(
              child: Txt(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: sansStyle(14.5, weight: FontWeight.w600, color: fg),
              ),
            ),
          ],
        ),
      ),
    );
    return content;
  }
}

/// Quiet secondary action: outlined, label-sized.
class GhostButton extends StatelessWidget {
  const GhostButton(this.label, {super.key, required this.onTap, this.icon, this.tone, this.dense = false});

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? tone;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final fg = tone ?? p.ink;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: dense ? 36 : 44,
        padding: EdgeInsets.symmetric(horizontal: dense ? 12 : 16),
        decoration: BoxDecoration(
          color: p.cardBg.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: p.lineStrong, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: dense ? 15 : 17, color: fg),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Txt(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: sansStyle(dense ? 12.5 : 13.5, weight: FontWeight.w600, color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Label/value ledger row with an optional leading icon.
class LedgerRow extends StatelessWidget {
  const LedgerRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.valueColor,
    this.sub,
    this.dense = false,
    this.tamil,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? valueColor;
  final String? sub;
  final bool dense;
  final String? tamil;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: dense ? 6 : 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 1, right: 9),
              child: Icon(icon, size: 17, color: p.gold),
            ),
          ],
          SizedBox(
            width: 104,
            child: Txt(label, style: sansStyle(12.5, color: p.inkSoft, weight: FontWeight.w500)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Txt(
                  value,
                  style: sansStyle(dense ? 14 : 15, color: valueColor ?? p.ink, weight: FontWeight.w600, height: 1.25),
                ),
                if (sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Txt(sub!, style: sansStyle(11.5, color: p.inkSoft, height: 1.25)),
                  ),
                if (tamil != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Txt(tamil!, style: tamilStyle(12.5, color: p.inkSoft)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Five-dot rating used for gochara strength.
class StarDots extends StatelessWidget {
  const StarDots(this.value, {super.key, this.color, this.inactive, this.size = 8, this.max = 5});

  final int value;
  final Color? color;
  final Color? inactive;
  final double size;
  final int max;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < max; i++)
          Padding(
            padding: EdgeInsets.only(right: i == max - 1 ? 0 : 3),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < value ? (color ?? p.gold) : (inactive ?? p.line),
              ),
            ),
          ),
      ],
    );
  }
}

/// The moon phase disc: lit fraction [illumination] 0..1, lit on the right
/// while waxing and on the left while waning.
class MoonDisc extends StatelessWidget {
  const MoonDisc({
    super.key,
    required this.illumination,
    required this.waning,
    this.size = 96,
    this.light = const Color(0xFFFBF1D8),
    this.shadow = const Color(0xFF2C355E),
    this.glow = true,
  });

  final double illumination;
  final bool waning;
  final double size;
  final Color light;
  final Color shadow;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MoonDiscPainter(
          k: illumination.clamp(0.0, 1.0),
          waning: waning,
          light: light,
          shadow: shadow,
          glow: glow,
        ),
      ),
    );
  }
}

class _MoonDiscPainter extends CustomPainter {
  _MoonDiscPainter({
    required this.k,
    required this.waning,
    required this.light,
    required this.shadow,
    required this.glow,
  });

  final double k;
  final bool waning;
  final Color light;
  final Color shadow;
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;
    if (glow) {
      final g = Paint()
        ..shader = RadialGradient(
          colors: [light.withValues(alpha: 0.16 + 0.14 * k), light.withValues(alpha: 0.0)],
        ).createShader(Rect.fromCircle(center: c, radius: r * 1.32));
      canvas.drawCircle(c, r * 1.32, g);
    }
    // A few fixed stars around the disc.
    final star = Paint()..color = light.withValues(alpha: 0.45);
    for (final o in const [
      Offset(0.16, 0.2), Offset(0.88, 0.3), Offset(0.82, 0.82), Offset(0.1, 0.72), Offset(0.5, 0.06),
    ]) {
      canvas.drawCircle(Offset(size.width * o.dx, size.height * o.dy), 1.1, star);
    }

    final disc = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(c, r, Paint()..color = shadow);
    if (k <= 0.005) return;

    canvas.save();
    canvas.clipPath(Path()..addOval(disc));
    if (waning) {
      // Mirror around the canvas' vertical centre line (the disc is centred).
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final lit = Path();
    if (k < 0.5) {
      final a = r * (1 - 2 * k);
      lit.moveTo(c.dx, c.dy - r);
      lit.arcToPoint(Offset(c.dx, c.dy + r), radius: Radius.circular(r), clockwise: true);
      lit.arcToPoint(
        Offset(c.dx, c.dy - r),
        radius: Radius.elliptical(math.max(a, 0.01), r),
        clockwise: false,
      );
    } else {
      final a = r * (2 * k - 1);
      lit.moveTo(c.dx, c.dy - r);
      lit.arcToPoint(Offset(c.dx, c.dy + r), radius: Radius.circular(r), clockwise: true);
      lit.arcToPoint(
        Offset(c.dx, c.dy - r),
        radius: Radius.elliptical(a, r),
        clockwise: true,
      );
    }
    lit.close();
    canvas.drawPath(
      lit,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.25, -0.35),
          colors: [const Color(0xFFFFFFFF), light, const Color(0xFFE8D5AE)],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(disc),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MoonDiscPainter old) =>
      old.k != k || old.waning != waning || old.light != light || old.shadow != shadow;
}

/// Small back header for overlay screens (Rasi phala, Shraddham, Muhurta,
/// About).
class BackHeader extends StatelessWidget {
  const BackHeader({super.key, required this.title, this.subtitle, required this.onBack, this.trailing});

  final String title;
  final String? subtitle;
  final VoidCallback onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 2, 0, 10),
      child: Row(
        children: [
          GestureDetector(
            key: const ValueKey('overlay_back'),
            behavior: HitTestBehavior.opaque,
            onTap: onBack,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: p.cardBg,
                shape: BoxShape.circle,
                border: Border.all(color: p.line, width: 1),
              ),
              child: Icon(Icons.arrow_back_rounded, size: 20, color: p.ink),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Txt(title, style: displayStyle(26, color: p.ink, height: 1.02)),
                if (subtitle != null)
                  Txt(subtitle!, style: sansStyle(12, color: p.inkSoft)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Quiet inline note.
class InfoNote extends StatelessWidget {
  const InfoNote(this.text, {super.key, this.icon = Icons.info_outline_rounded, this.margin = const EdgeInsets.fromLTRB(6, 2, 6, 12)});

  final String text;
  final IconData icon;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: margin,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 14, color: p.inkSoft),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Txt(text, style: sansStyle(12, color: p.inkSoft, height: 1.4)),
          ),
        ],
      ),
    );
  }
}

/// Soft tinted notice block for results and errors inside sheets.
class NoticeBlock extends StatelessWidget {
  const NoticeBlock({super.key, required this.text, this.tone = 'gold', this.icon});

  final String text;
  final String tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final fg = p.strongFor(tone);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: p.softFor(tone), borderRadius: BorderRadius.circular(16)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Padding(padding: const EdgeInsets.only(top: 1), child: Icon(icon, size: 18, color: fg)),
            const SizedBox(width: 9),
          ],
          Expanded(child: Txt(text, style: sansStyle(13.5, color: p.ink, height: 1.45))),
        ],
      ),
    );
  }
}

/// Generates `AppBar`-free static page header.
class PageTitle extends StatelessWidget {
  const PageTitle({super.key, required this.title, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Txt(title, style: displayStyle(38, color: p.ink, height: 1.0)),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Txt(subtitle!, style: sansStyle(12.5, color: p.inkSoft, weight: FontWeight.w500)),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
