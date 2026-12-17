import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/brand.dart';

/// Glowing misbaha bead arc for the adhkar section only — the actual
/// prayer beads, filling bead by bead with every tap. Journeys and
/// stories use the fine LightThread instead (Marco's request).
/// Pearl beads on darkness, one amber bead, one teal bead, and a
/// larger pulsing "current" bead with a soft halo.
///
/// Phase 5: the fill is continuous, not stepped — each bead lights,
/// grows and gains its halo in proportion to the fractional progress,
/// so the light flows around the arc; on completion a soft ripple
/// ring breathes out from the arc (the misbaha round-complete moment).
///
/// [progress] is the dhikr round progress in [0, 1]. The centre is
/// left empty for the circular counter placed over it by the caller.
class BeadArc extends StatefulWidget {
  const BeadArc({
    super.key,
    required this.progress,
    this.beadCount = 33,
    this.animate = true,
    this.size = 240,
  });

  final double progress;
  final int beadCount;
  final bool animate;
  final double size;

  @override
  State<BeadArc> createState() => _BeadArcState();
}

class _BeadArcState extends State<BeadArc>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
    if (widget.animate) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse.value = 0.5;
    }
  }

  @override
  void didUpdateWidget(BeadArc oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.animate && _pulse.isAnimating) {
      _pulse.stop();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) {
          // Smoothly ease the fill toward the target progress.
          return TweenAnimationBuilder<double>(
            tween: Tween<double>(end: widget.progress.clamp(0, 1)),
            duration: const Duration(milliseconds: 850),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return CustomPaint(
                painter: _BeadArcPainter(
                  progress: value,
                  beadCount: widget.beadCount,
                  pulse: widget.animate ? _pulse.value : 0.5,
                ),
              );
            },
          );
        },
        ),
      ),
    );
  }
}

class _BeadArcPainter extends CustomPainter {
  const _BeadArcPainter({
    required this.progress,
    required this.beadCount,
    required this.pulse,
  });

  final double progress;
  final int beadCount;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.40;
    // Arc opens at the top like a hanging misbaha loop: beads run from
    // upper-right, down around the bottom, to upper-left (RTL reading).
    const startAngle = -math.pi * 0.32;
    const sweep = math.pi * 1.64;

    // Faint cord the beads rest on.
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Brand.goldLight.withAlpha(52),
    );

    final litExact = progress * beadCount;
    final currentIndex = litExact.floor().clamp(0, beadCount - 1);
    final complete = progress >= 0.999;

    // Completion ripple: a soft ring breathing outward, in time with
    // the pulse, when the round/lesson is complete.
    if (complete) {
      canvas.drawCircle(
        center,
        radius * (1.10 + 0.10 * pulse),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = Brand.goldLight
              .withAlpha((90 * (1 - pulse)).round().clamp(0, 255)),
      );
      canvas.drawCircle(
        center,
        radius * (0.88 + 0.05 * pulse),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = Brand.goldLight
              .withAlpha((60 * pulse).round().clamp(0, 255)),
      );
    }

    for (var i = 0; i < beadCount; i++) {
      final t = beadCount == 1 ? 0.0 : i / (beadCount - 1);
      final angle = startAngle + sweep * t;
      final pos = center + Offset(radius * math.cos(angle), radius * math.sin(angle));
      final isCurrent = !complete && i == currentIndex;
      // Fractional light for this bead: 0 dark, 1 fully lit, easing
      // through the in-between as progress flows past it.
      final litFactor =
          complete ? 1.0 : (litExact - i).clamp(0.0, 1.0);
      final isLit = litFactor > 0.02;
      // One amber bead and one teal bead among the pearl, as in the
      // reference; the final bead is the larger glowing "imam".
      final isAmber = i == beadCount ~/ 3;
      final isTeal = i == (beadCount * 2) ~/ 3;
      final isImam = i == beadCount - 1;

      var beadRadius = size.shortestSide * 0.021;
      if (isImam) beadRadius *= 1.45;
      // Beads swell gently as their light arrives.
      beadRadius *= 0.92 + 0.14 * litFactor;
      if (isCurrent) beadRadius *= 1.22 + 0.14 * pulse;

      final Color base;
      if (isAmber) {
        base = Brand.amber;
      } else if (isTeal) {
        base = Brand.tealLight;
      } else {
        base = Brand.pearl;
      }

      // Halo for lit and current beads.
      if (isLit || isCurrent) {
        final haloAlpha = isCurrent
            ? (46 + 38 * pulse).round()
            : ((complete && isImam ? 84 : 36) * litFactor).round();
        canvas.drawCircle(
          pos,
          beadRadius * (isCurrent ? 2.6 : 2.0),
          Paint()
            ..shader = RadialGradient(
              colors: [
                Brand.goldLight.withAlpha(haloAlpha),
                Brand.goldLight.withAlpha(0),
              ],
            ).createShader(
              Rect.fromCircle(center: pos, radius: beadRadius * 2.6),
            ),
        );
      }

      // Pearl body with a soft top-left highlight.
      final beadRect = Rect.fromCircle(center: pos, radius: beadRadius);
      canvas.drawCircle(
        pos,
        beadRadius,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.4),
            colors: [
              Color.lerp(
                base.withAlpha(120),
                Colors.white,
                isCurrent ? 1 : litFactor,
              )!,
              Color.lerp(
                base.withAlpha(64),
                base,
                isCurrent ? 1 : litFactor,
              )!,
              Color.lerp(
                Brand.nightDeep.withAlpha(160),
                Color.lerp(base, Brand.nightDeep, 0.45)!,
                isCurrent ? 1 : litFactor,
              )!,
            ],
            stops: const [0, 0.45, 1],
          ).createShader(beadRect),
      );
      if (isCurrent || (complete && isImam)) {
        canvas.drawCircle(
          pos,
          beadRadius,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = Brand.goldLight.withAlpha(220),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BeadArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.beadCount != beadCount ||
        oldDelegate.pulse != pulse;
  }
}
