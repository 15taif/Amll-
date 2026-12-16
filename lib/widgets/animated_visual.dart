import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/brand.dart';

/// Dark luminous nature backdrop drawn entirely in code (no image assets),
/// in the spirit of a calm cinematic dhikr video: a deep night gradient,
/// a soft moon glow, twinkling stars and light particles, drifting cloud
/// fog, a slowly "breathing" orb of light behind the text, and a layered
/// natural scene at the bottom that changes per journey:
///
/// - `sea`: night sea, layered moving waves, moonlight shimmering on water.
/// - `sky`: starry sky, larger crescent, drifting clouds, distant dunes.
/// - `oasis`: quiet desert oasis, dune layers, palm silhouettes, a small
///   glowing pool.
/// - `underwater`: rays of light falling through deep water, rising
///   bubbles and slow fish silhouettes.
///
/// The scene is always dark (a video-like experience) in both light and
/// dark app themes. [variant] keys come from content JSON and only pick
/// the small emblem shown in card headers. Set [animate] to false for
/// reduced motion; the scene then rests at a calm still frame.
class AnimatedVisual extends StatefulWidget {
  const AnimatedVisual({
    super.key,
    required this.variant,
    this.backdrop = 'sea',
    this.height = 220,
    this.fill = false,
    this.animate = true,
  });

  final String variant;

  /// Natural backdrop key: sea, sky, oasis or underwater.
  final String backdrop;
  final double height;

  /// Expand to fill the parent (lesson player background) instead of
  /// using the fixed [height] card.
  final bool fill;
  final bool animate;

  @override
  State<AnimatedVisual> createState() => _AnimatedVisualState();
}

class _AnimatedVisualState extends State<AnimatedVisual>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 36),
    );
    if (widget.animate) {
      _controller.repeat();
    } else {
      _controller.value = 0.25;
    }
  }

  @override
  void didUpdateWidget(AnimatedVisual oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  IconData get _icon {
    switch (widget.variant) {
      case 'arch':
        return Icons.mosque_outlined;
      case 'waves':
        return Icons.waves;
      case 'sun':
        return Icons.wb_sunny_outlined;
      case 'moon':
        return Icons.nightlight_outlined;
      case 'book':
        return Icons.menu_book_outlined;
      case 'heart':
        return Icons.favorite_border;
      case 'hands':
        return Icons.volunteer_activism_outlined;
      case 'balance':
        return Icons.balance_outlined;
      case 'star':
      default:
        return Icons.auto_awesome_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scene = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final phase = _controller.value;
        // Very slow camera drift so layers feel alive without distracting.
        final zoom = widget.animate
            ? 1.04 + 0.02 * math.sin(phase * math.pi * 2)
            : 1.04;
        final pan = widget.animate ? 6 * math.sin(phase * math.pi * 2) : 0.0;
        return ClipRect(
          child: Transform.translate(
            offset: Offset(pan, 0),
            child: Transform.scale(
              scale: zoom,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Brand.nightDeep,
                          Brand.night,
                          Brand.nightTeal,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  CustomPaint(
                    painter: _NightScenePainter(
                      phase: phase,
                      backdrop: widget.backdrop,
                      animate: widget.animate,
                    ),
                  ),
                  // Small glowing emblem, only on card headers; the lesson
                  // scene itself stays minimal like the reference video.
                  if (!widget.fill)
                    Align(
                      alignment: const Alignment(0, -0.45),
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Brand.cream.withAlpha(22),
                          border: Border.all(
                            color: Brand.goldLight.withAlpha(150),
                            width: 1.3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Brand.gold.withAlpha(70),
                              blurRadius: 22,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(_icon, size: 29, color: Brand.cream),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (widget.fill) return scene;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(height: widget.height, width: double.infinity, child: scene),
    );
  }
}

class _NightScenePainter extends CustomPainter {
  const _NightScenePainter({
    required this.phase,
    required this.backdrop,
    required this.animate,
  });

  final double phase;
  final String backdrop;
  final bool animate;

  double get _t => animate ? phase : 0.25;

  /// Deterministic pseudo-random in [0, 1) from an integer seed, so stars
  /// and particles keep their places between frames.
  double _rand(int seed) {
    final value = math.sin(seed * 127.1 + 311.7) * 43758.5453;
    return value - value.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    _paintMoonGlow(canvas, size);
    _paintStars(canvas, size);
    _paintBreathingOrb(canvas, size);
    _paintCloudFog(canvas, size);
    switch (backdrop) {
      case 'sky':
        _paintSkyScene(canvas, size);
      case 'oasis':
        _paintOasisScene(canvas, size);
      case 'underwater':
        _paintUnderwaterScene(canvas, size);
      case 'sea':
      default:
        _paintSeaScene(canvas, size);
    }
    _paintLightParticles(canvas, size);
    _paintVignette(canvas, size);
  }

  void _paintMoonGlow(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.16);
    final radius = size.shortestSide * 0.42;
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          Brand.goldLight.withAlpha(52),
          Brand.goldLight.withAlpha(16),
          Brand.goldLight.withAlpha(0),
        ],
        stops: const [0, 0.45, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, glow);
    // Slender crescent above the text, like a quiet night sign.
    final crescentCenter = Offset(size.width * 0.5, size.height * 0.085);
    final r = size.shortestSide * 0.045;
    final outer = Path()
      ..addOval(Rect.fromCircle(center: crescentCenter, radius: r));
    final cut = Path()
      ..addOval(
        Rect.fromCircle(
          center: crescentCenter + Offset(r * 0.42, -r * 0.28),
          radius: r * 0.84,
        ),
      );
    canvas.drawPath(
      Path.combine(PathOperation.difference, outer, cut),
      Paint()..color = Brand.goldLight.withAlpha(225),
    );
  }

  void _paintStars(Canvas canvas, Size size) {
    final count = backdrop == 'underwater' ? 26 : 90;
    for (var i = 0; i < count; i++) {
      final x = _rand(i * 3 + 1) * size.width;
      final y = _rand(i * 3 + 2) * size.height * 0.62;
      final base = 0.35 + _rand(i * 3 + 3) * 0.65;
      final twinkle = animate
          ? 0.65 + 0.35 * math.sin(_t * math.pi * 2 * 3 + i * 1.7)
          : 0.85;
      final alpha = (150 * base * twinkle).round().clamp(0, 255);
      canvas.drawCircle(
        Offset(x, y),
        0.8 + _rand(i + 500) * 1.3,
        Paint()..color = Brand.cream.withAlpha(alpha),
      );
    }
  }

  /// Soft orb of light behind the words, expanding and fading slowly —
  /// the "breathing" calm of the reference experience.
  void _paintBreathingOrb(Canvas canvas, Size size) {
    final breath = animate
        ? 0.5 + 0.5 * math.sin(_t * math.pi * 2 * 6)
        : 0.5;
    final center = Offset(size.width * 0.5, size.height * 0.34);
    final radius = size.shortestSide * (0.34 + 0.05 * breath);
    final orb = Paint()
      ..shader = RadialGradient(
        colors: [
          Brand.goldLight.withAlpha(34 + (26 * breath).round()),
          Brand.tealLight.withAlpha(18),
          Brand.tealLight.withAlpha(0),
        ],
        stops: const [0, 0.55, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, orb);
  }

  void _paintCloudFog(Canvas canvas, Size size) {
    for (var i = 0; i < 5; i++) {
      final speed = 0.012 + i * 0.004;
      final drift = animate ? ((_t * speed * 36 + _rand(i + 900)) % 1.3) : _rand(i + 900);
      final cx = (drift - 0.15) * size.width;
      final cy = size.height * (0.14 + i * 0.11);
      final w = size.width * (0.55 + _rand(i + 910) * 0.4);
      final h = size.height * 0.055;
      final fog = Paint()
        ..shader = RadialGradient(
          colors: [
            Brand.cream.withAlpha(20),
            Brand.cream.withAlpha(0),
          ],
        ).createShader(
          Rect.fromCenter(center: Offset(cx, cy), width: w, height: h * 2),
        );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: w, height: h * 2),
        fog,
      );
    }
  }

  /// Night sea: layered filled waves drifting at different speeds, foam
  /// highlights on the crests, and a shimmering moonlight column.
  void _paintSeaScene(Canvas canvas, Size size) {
    final horizon = size.height * 0.66;
    // Sea body.
    final seaPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF0A2E42), Color(0xFF051826)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, horizon, size.width, size.height - horizon));
    canvas.drawRect(
      Rect.fromLTWH(0, horizon, size.width, size.height - horizon),
      seaPaint,
    );
    // Moonlight shimmer column.
    for (var i = 0; i < 26; i++) {
      final rowT = i / 26;
      final y = horizon + 6 + rowT * (size.height - horizon - 14);
      final wobble = animate
          ? math.sin(_t * math.pi * 2 * 4 + i * 1.3) * (4 + rowT * 16)
          : 0.0;
      final halfWidth = 8 + rowT * size.width * 0.10;
      final alpha = (90 * (1 - rowT * 0.75)).round();
      canvas.drawLine(
        Offset(size.width * 0.5 - halfWidth + wobble, y),
        Offset(size.width * 0.5 + halfWidth + wobble, y),
        Paint()
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..color = Brand.goldLight.withAlpha(alpha),
      );
    }
    // Layered waves.
    const layers = <(double, double, int)>[
      (0.70, 7, 46),
      (0.78, 10, 66),
      (0.87, 13, 92),
      (0.96, 16, 130),
    ];
    for (var layer = 0; layer < layers.length; layer++) {
      final (base, amp, alpha) = layers[layer];
      final speed = (layer + 1) * 0.9;
      final path = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width; x += 6) {
        final y = size.height * base +
            amp *
                math.sin(
                  (x / size.width) * math.pi * (3 + layer) +
                      (animate ? _t * math.pi * 2 * speed : 0) +
                      layer * 1.9,
                );
        path.lineTo(x, y);
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = const Color(0xFF03101C).withAlpha(90 + layer * 45),
      );
      // Foam highlight along the crest line.
      final crest = Path();
      for (var x = 0.0; x <= size.width; x += 6) {
        final y = size.height * base +
            amp *
                math.sin(
                  (x / size.width) * math.pi * (3 + layer) +
                      (animate ? _t * math.pi * 2 * speed : 0) +
                      layer * 1.9,
                );
        if (x == 0) {
          crest.moveTo(x, y);
        } else {
          crest.lineTo(x, y);
        }
      }
      canvas.drawPath(
        crest,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = Brand.cream.withAlpha(alpha),
      );
    }
  }

  /// Starry sky over distant dunes, with a larger crescent.
  void _paintSkyScene(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.72, size.height * 0.20);
    final r = size.shortestSide * 0.085;
    final outer = Path()..addOval(Rect.fromCircle(center: center, radius: r));
    final cut = Path()
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(r * 0.45, -r * 0.3),
          radius: r * 0.85,
        ),
      );
    canvas.drawCircle(
      center,
      r * 2.1,
      Paint()..color = Brand.goldLight.withAlpha(24),
    );
    canvas.drawPath(
      Path.combine(PathOperation.difference, outer, cut),
      Paint()..color = Brand.goldLight.withAlpha(235),
    );
    canvas.drawPath(
      eightPointStarPath(center + Offset(r * 1.25, -r * 0.55), r * 0.30),
      Paint()..color = Brand.gold.withAlpha(220),
    );
    _paintDuneLayers(canvas, size, base: 0.82);
  }

  /// Quiet oasis: dune layers, palm silhouettes, glowing pool.
  void _paintOasisScene(Canvas canvas, Size size) {
    _paintDuneLayers(canvas, size, base: 0.74);
    final ground = size.height * 0.94;
    _paintPalm(canvas, Offset(size.width * 0.16, ground), size.height * 0.30, 1);
    _paintPalm(canvas, Offset(size.width * 0.86, ground), size.height * 0.24, -1);
    // Glowing pool reflecting the moon.
    final poolCenter = Offset(size.width * 0.5, size.height * 0.945);
    final poolRect = Rect.fromCenter(
      center: poolCenter,
      width: size.width * 0.52,
      height: size.height * 0.045,
    );
    canvas.drawOval(
      poolRect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Brand.goldLight.withAlpha(90),
            const Color(0xFF0A3550).withAlpha(160),
          ],
        ).createShader(poolRect),
    );
    for (var i = 0; i < 7; i++) {
      final wobble = animate
          ? math.sin(_t * math.pi * 2 * 4 + i * 2.1) * 10
          : 0.0;
      final y = poolCenter.dy - 8 + i * 3.0;
      final half = size.width * (0.05 + i * 0.012);
      canvas.drawLine(
        Offset(poolCenter.dx - half + wobble, y),
        Offset(poolCenter.dx + half + wobble, y),
        Paint()
          ..strokeWidth = 1.3
          ..strokeCap = StrokeCap.round
          ..color = Brand.goldLight.withAlpha(110 - i * 12),
      );
    }
  }

  void _paintDuneLayers(Canvas canvas, Size size, {required double base}) {
    const shades = [0xFF0A2438, 0xFF071A2B, 0xFF04121F];
    for (var i = 0; i < shades.length; i++) {
      final path = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width; x += 8) {
        final y = size.height * (base + i * 0.07) +
            16 * math.sin((x / size.width) * math.pi * 2 + i * 2.2);
        path.lineTo(x, y);
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = Color(shades[i]).withAlpha(200 + i * 25),
      );
      // Moonlit crest edge.
      final crest = Path();
      for (var x = 0.0; x <= size.width; x += 8) {
        final y = size.height * (base + i * 0.07) +
            16 * math.sin((x / size.width) * math.pi * 2 + i * 2.2);
        if (x == 0) {
          crest.moveTo(x, y);
        } else {
          crest.lineTo(x, y);
        }
      }
      canvas.drawPath(
        crest,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = Brand.goldLight.withAlpha(40 + i * 18),
      );
    }
  }

  void _paintPalm(Canvas canvas, Offset base, double height, int lean) {
    final sway = animate ? math.sin(_t * math.pi * 2 * 2) * 3 : 0.0;
    final top = Offset(base.dx + lean * height * 0.16 + sway, base.dy - height);
    final trunk = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(
        base.dx + lean * height * 0.05,
        base.dy - height * 0.6,
        top.dx,
        top.dy,
      );
    canvas.drawPath(
      trunk,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF03101C),
    );
    final frondPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF052033);
    for (var i = 0; i < 7; i++) {
      final angle = -math.pi * (0.08 + i * 0.14);
      final length = height * (0.34 + _rand(i + 70) * 0.10);
      final end = Offset(
        top.dx + length * math.cos(angle) * (i < 3 ? -1 : 1) * 0.9 +
            sway * 1.6,
        top.dy + length * math.sin(angle) + height * 0.10,
      );
      final frond = Path()
        ..moveTo(top.dx, top.dy)
        ..quadraticBezierTo(
          top.dx + (end.dx - top.dx) * 0.5,
          top.dy - height * 0.10,
          end.dx,
          end.dy,
        );
      canvas.drawPath(frond, frondPaint);
    }
  }

  /// Underwater: god rays, rising bubbles, slow fish silhouettes.
  void _paintUnderwaterScene(Canvas canvas, Size size) {
    // Light rays slanting down from the surface.
    for (var i = 0; i < 5; i++) {
      final sway = animate ? math.sin(_t * math.pi * 2 * 2 + i) * 14 : 0.0;
      final topX = size.width * (0.12 + i * 0.19) + sway;
      final ray = Path()
        ..moveTo(topX, 0)
        ..lineTo(topX + size.width * 0.07, 0)
        ..lineTo(topX + size.width * 0.20, size.height * 0.78)
        ..lineTo(topX + size.width * 0.05, size.height * 0.78)
        ..close();
      canvas.drawPath(
        ray,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Brand.goldLight.withAlpha(30),
              Brand.goldLight.withAlpha(0),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.78)),
      );
    }
    // Fish silhouettes drifting across.
    for (var i = 0; i < 6; i++) {
      final speed = 0.010 + _rand(i + 300) * 0.012;
      final travel = animate
          ? ((_t * speed * 36 + _rand(i + 310)) % 1.25) - 0.12
          : _rand(i + 310);
      final direction = i.isEven ? 1 : -1;
      final x = direction > 0 ? travel * size.width : (1 - travel) * size.width;
      final y = size.height * (0.55 + _rand(i + 320) * 0.30) +
          (animate ? math.sin(_t * math.pi * 2 * 5 + i * 2) * 5 : 0);
      _paintFish(canvas, Offset(x, y), 13 + _rand(i + 330) * 12, direction);
    }
    // Rising bubbles.
    for (var i = 0; i < 22; i++) {
      final rise = animate
          ? ((_rand(i + 400) + _t * (0.25 + _rand(i + 410) * 0.3)) % 1.0)
          : _rand(i + 400);
      final x = _rand(i + 420) * size.width +
          (animate ? math.sin(_t * math.pi * 2 * 6 + i) * 4 : 0);
      final y = size.height * (0.98 - rise * 0.55);
      canvas.drawCircle(
        Offset(x, y),
        1.4 + _rand(i + 430) * 2.6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Brand.cream.withAlpha(70),
      );
    }
    // Sandy floor glow.
    final floor = Rect.fromLTWH(0, size.height * 0.92, size.width, size.height * 0.08);
    canvas.drawRect(
      floor,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Brand.goldLight.withAlpha(0),
            Brand.goldLight.withAlpha(26),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(floor),
    );
  }

  void _paintFish(Canvas canvas, Offset center, double length, int direction) {
    final paint = Paint()..color = const Color(0xFF02101E).withAlpha(190);
    final body = Path()
      ..moveTo(center.dx - direction * length / 2, center.dy)
      ..quadraticBezierTo(
        center.dx,
        center.dy - length * 0.30,
        center.dx + direction * length / 2,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx,
        center.dy + length * 0.30,
        center.dx - direction * length / 2,
        center.dy,
      )
      ..close();
    canvas.drawPath(body, paint);
    final tail = Path()
      ..moveTo(center.dx - direction * length / 2, center.dy)
      ..lineTo(
        center.dx - direction * length * 0.78,
        center.dy - length * 0.28,
      )
      ..lineTo(
        center.dx - direction * length * 0.78,
        center.dy + length * 0.28,
      )
      ..close();
    canvas.drawPath(tail, paint);
  }

  /// Tiny drifting motes of light, like dust in moonlight.
  void _paintLightParticles(Canvas canvas, Size size) {
    for (var i = 0; i < 34; i++) {
      final driftX = animate
          ? math.sin(_t * math.pi * 2 * 2 + i * 1.3) * 9
          : 0.0;
      final rise = animate
          ? ((_rand(i + 600) + _t * 0.05) % 1.0)
          : _rand(i + 600);
      final x = _rand(i + 610) * size.width + driftX;
      final y = size.height * (0.92 - rise * 0.8);
      final alpha = (40 + 70 * _rand(i + 620)).round();
      canvas.drawCircle(
        Offset(x, y),
        1 + _rand(i + 630) * 1.8,
        Paint()..color = Brand.goldLight.withAlpha(alpha),
      );
    }
  }

  void _paintVignette(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.transparent,
            Brand.nightDeep.withAlpha(120),
          ],
          stops: const [0.62, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_NightScenePainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.backdrop != backdrop ||
        oldDelegate.animate != animate;
  }
}
