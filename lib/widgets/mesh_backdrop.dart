import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/brand.dart';
import 'stretchy_title.dart';

/// Living mesh-gradient backdrop (phase 9 identity): slow aurora blobs
/// of mint, violet, coral and gold drifting over the luminous night,
/// painted in code — no image assets. Static under reduced motion.
class MeshBackdrop extends StatefulWidget {
  const MeshBackdrop({super.key, this.dark = true, this.intensity = 1});

  final bool dark;
  final double intensity;

  @override
  State<MeshBackdrop> createState() => _MeshBackdropState();
}

class _MeshBackdropState extends State<MeshBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 22),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _drift,
        builder: (context, _) => CustomPaint(
          painter: _MeshPainter(
            t: _drift.value,
            dark: widget.dark,
            intensity: widget.intensity,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _MeshPainter extends CustomPainter {
  const _MeshPainter({
    required this.t,
    required this.dark,
    required this.intensity,
  });

  final double t;
  final bool dark;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final base = Paint()
      ..shader = LinearGradient(
        colors: dark
            ? const [Brand.ink, Color(0xFF0A1B33), Color(0xFF06231F)]
            : const [Color(0xFFFFF6E9), Color(0xFFEAF7F1), Color(0xFFF3ECFF)],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, base);

    // (colour, x, y, radius, speed, phase) — positions drift on slow
    // lissajous paths so the mesh feels alive but never busy.
    final blobs = <(Color, double, double, double, double, double)>[
      (Brand.aurora, 0.88, 0.08, 0.62, 1.0, 0.0),
      (Brand.violet, 0.08, 0.22, 0.55, 0.8, 1.7),
      (Brand.coral, 0.95, 0.78, 0.48, 0.65, 3.4),
      (Brand.gold, 0.18, 0.92, 0.52, 0.75, 5.1),
      (Brand.sky, 0.55, 0.45, 0.42, 0.9, 2.6),
    ];
    final alphaScale = (dark ? 0.5 : 0.34) * intensity;
    for (final (color, x, y, r, speed, phase) in blobs) {
      final cx = (x + math.sin(t * math.pi * 2 * speed + phase) * 0.07) *
          size.width;
      final cy = (y + math.cos(t * math.pi * 2 * speed + phase) * 0.06) *
          size.height;
      final radius = r * math.max(size.width, size.height) * 0.72;
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withAlpha((255 * alphaScale).round()),
            color.withAlpha(0),
          ],
        ).createShader(
          Rect.fromCircle(center: Offset(cx, cy), radius: radius),
        );
      canvas.drawCircle(Offset(cx, cy), radius, paint);
    }
  }

  @override
  bool shouldRepaint(_MeshPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.dark != dark ||
      oldDelegate.intensity != intensity;
}

/// Oversized modern section header: huge Markazi title, small count
/// pill, generous air. Replaces the old thin gold-bar headings.
class ModernHeader extends StatelessWidget {
  const ModernHeader({
    super.key,
    required this.title,
    this.count,
    this.trailing,
  });

  final String title;
  final String? count;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: StretchyTitle(
            text: title,
            alignment: Alignment.centerRight,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
        ),
        if (count != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: const LinearGradient(
                colors: [Brand.aurora, Brand.sky],
              ),
            ),
            child: Text(
              count!,
              style: const TextStyle(
                fontFamily: BrandFonts.ui,
                color: Brand.ink,
                fontWeight: FontWeight.w800,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
