import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/progress_service.dart';
import '../theme/appearance.dart';
import '../theme/brand.dart';
import 'light_thread.dart';

/// Real nature photograph backdrop (phase 12 — Marco: «وخلفيات
/// طبيعية ليش خلفيات مولدة») with our light animated layers over
/// it, in the spirit of a calm cinematic dhikr video: slow Ken
/// Burns camera, twinkling stars, drifting fog and light particles
/// over the photo, a soft darkening for text. Photos are freely
/// licensed (Wikimedia Commons, see assets/images/CREDITS.md) and
/// downloaded in CI by scripts/download_photos.py; if a photo is
/// missing the fully drawn scene below is the safe fallback:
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
/// - `flowers` (phase 4): field of glowing blue flowers swaying under
///   the stars — the Qur'an journey.
/// - `coast` (phase 4): dark rocks and waves under drifting clouds, a
///   small faceless silhouette standing facing the sea — basics.
/// - `hill` (phase 4): green night hill under a deep blue starry sky,
///   grass tips catching the light — ethics.
///
/// Phase 5 makes the motion richer and smoother: multi-speed parallax
/// layers, a continuous slow camera drift, travelling wave motion in
/// sea/flowers/grass, more numerous twinkling light particles, and a
/// breathing glow with a soft expanding ring.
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
    this.showLightThread = false,
    this.threadProgress,
    this.threadBottom = 10,
  });

  final String variant;

  /// Natural backdrop key: sea, sky, oasis, underwater, flowers,
  /// coast or hill.
  final String backdrop;
  final double height;

  /// Expand to fill the parent (lesson player background) instead of
  /// using the fixed [height] card.
  final bool fill;
  final bool animate;

  /// Overlay the fine thread of light along the bottom of the scene
  /// (story previews; never in adhkar, which keeps its real beads).
  final bool showLightThread;

  /// Lit portion of the thread; when null a single point of light
  /// travels slowly back and forth as a quiet decorative glow.
  final double? threadProgress;

  /// Distance of the thread from the scene's bottom edge.
  final double threadBottom;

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
    // Appearance (phase 7): dawn→sunset→night palette, warmth and
    // softness flow into every scene backdrop.
    final palette = ProgressService.instance.appearancePalette;
    final scene = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final phase = _controller.value;
        // Continuous slow camera: breathing zoom plus a two-axis drift
        // at different periods, so the frame never sits still.
        final zoom = widget.animate
            ? 1.055 + 0.022 * math.sin(phase * math.pi * 2)
            : 1.05;
        final pan = widget.animate
            ? Offset(
                9 * math.sin(phase * math.pi * 2),
                5 * math.sin(phase * math.pi * 4 + 1.3),
              )
            : Offset.zero;
        return RepaintBoundary(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRect(
            child: Transform.translate(
              offset: pan,
            child: Transform.scale(
              scale: zoom,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Drawn fallback scene (visible only if the photo
                  // asset is missing, since the photo covers it).
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          palette.skyTop,
                          Color.lerp(palette.skyTop, palette.skyBottom, 0.55)!,
                          palette.skyBottom,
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
                      palette: palette,
                    ),
                  ),
                  // Real nature photo, Ken Burns via the camera
                  // transform above plus a slow alignment drift.
                  // Missing photo -> drawn scene, never a break.
                  Image.asset(
                    'assets/images/${widget.backdrop}.jpg',
                    fit: BoxFit.cover,
                    alignment: widget.animate
                        ? Alignment(
                            0.22 * math.sin(phase * math.pi * 2),
                            0.12 * math.cos(phase * math.pi * 2),
                          )
                        : Alignment.center,
                    cacheWidth: 1400,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox.expand(),
                    frameBuilder: (context, child, frame, wasSync) =>
                        wasSync || frame != null
                            ? child
                            : const SizedBox.expand(),
                  ),
                  // Gentle darkening + dawn/night tint over the
                  // photo so white words and glass stay readable.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withAlpha(88),
                          palette.skyTop.withAlpha(36),
                          Colors.black.withAlpha(118),
                        ],
                        stops: const [0, 0.5, 1],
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
                      palette: palette,
                      overlayOnly: true,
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
              ),
              if (widget.showLightThread)
                Positioned(
                  left: 22,
                  right: 22,
                  bottom: widget.threadBottom,
                  child: LightThread(
                    progress: widget.threadProgress ??
                        (widget.animate
                            ? 0.5 + 0.5 * math.sin(phase * math.pi * 2)
                            : 0.62),
                    animate: false,
                    height: 34,
                  ),
                ),
            ],
          ),
        );
      },
    );

    if (widget.fill) return scene;
    return ClipRRect(
      borderRadius: BorderRadius.circular(Brand.cardRadius),
      child: SizedBox(height: widget.height, width: double.infinity, child: scene),
    );
  }
}

class _NightScenePainter extends CustomPainter {
  const _NightScenePainter({
    required this.phase,
    required this.backdrop,
    required this.animate,
    required this.palette,
    this.overlayOnly = false,
  });

  final double phase;
  final String backdrop;
  final bool animate;
  final AppearancePalette palette;

  /// Over a real photo: stars, fog, breathing orb, particles and
  /// vignette only — no drawn landscape, moon or sun.
  final bool overlayOnly;

  double get _t => animate ? phase : 0.25;

  /// Deterministic pseudo-random in [0, 1) from an integer seed, so stars
  /// and particles keep their places between frames.
  double _rand(int seed) {
    final value = math.sin(seed * 127.1 + 311.7) * 43758.5453;
    return value - value.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (!overlayOnly) _paintMoonGlow(canvas, size);
    _paintStars(canvas, size);
    _paintBreathingOrb(canvas, size);
    _paintCloudFog(canvas, size);
    if (overlayOnly) {
      _paintLightParticles(canvas, size);
      _paintVignette(canvas, size);
      return;
    }
    switch (backdrop) {
      case 'sky':
        _paintSkyScene(canvas, size);
      case 'oasis':
        _paintOasisScene(canvas, size);
      case 'underwater':
        _paintUnderwaterScene(canvas, size);
      case 'flowers':
        _paintFlowerField(canvas, size);
      case 'coast':
        _paintCoastScene(canvas, size);
      case 'hill':
        _paintHillScene(canvas, size);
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
          palette.horizonGlow.withAlpha(52 + (50 * palette.sunAmount).round()),
          palette.horizonGlow.withAlpha(16),
          palette.horizonGlow.withAlpha(0),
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
    final moonAlpha =
        (225 * (1 - palette.sunAmount * 0.75)).round().clamp(40, 255);
    canvas.drawPath(
      Path.combine(PathOperation.difference, outer, cut),
      Paint()..color = palette.accentLight.withAlpha(moonAlpha),
    );
    // Sun disc low over the horizon at dawn/sunset phases.
    if (palette.sunAmount > 0.03) {
      final sunCenter = Offset(
        size.width * (0.5 + (palette.dayPhase - 0.3) * 0.35),
        size.height * (0.60 - palette.sunAmount * 0.10),
      );
      final sunR = size.shortestSide * 0.055;
      canvas.drawCircle(
        sunCenter,
        sunR * 2.6,
        Paint()
          ..shader = RadialGradient(
            colors: [
              palette.horizonGlow
                  .withAlpha((120 * palette.sunAmount).round()),
              palette.horizonGlow.withAlpha(0),
            ],
          ).createShader(
            Rect.fromCircle(center: sunCenter, radius: sunR * 2.6),
          ),
      );
      canvas.drawCircle(
        sunCenter,
        sunR,
        Paint()
          ..color = const Color(0xFFF6D9A8)
              .withAlpha((235 * palette.sunAmount).round().clamp(0, 255)),
      );
    }
  }

  void _paintStars(Canvas canvas, Size size) {
    final count = backdrop == 'underwater' ? 30 : 125;
    for (var i = 0; i < count; i++) {
      // Nearer stars drift a touch more: quiet parallax.
      final depth = _rand(i * 3 + 3);
      final drift = animate
          ? math.sin(_t * math.pi * 2 + i * 0.7) * (1 + depth * 5)
          : 0.0;
      final x = _rand(i * 3 + 1) * size.width + drift;
      final y = _rand(i * 3 + 2) * size.height * 0.62;
      final base = 0.35 + _rand(i * 3 + 3) * 0.65;
      final twinkle = animate
          ? 0.65 + 0.35 * math.sin(_t * math.pi * 2 * 3 + i * 1.7)
          : 0.85;
      final alpha = (150 * base * twinkle * palette.starVisibility)
          .round()
          .clamp(0, 255);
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
          palette.accentLight.withAlpha(34 + (26 * breath).round()),
          Brand.tealLight.withAlpha(18),
          Brand.tealLight.withAlpha(0),
        ],
        stops: const [0, 0.55, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, orb);
    // A soft ring expanding outward as the orb breathes in.
    if (animate) {
      canvas.drawCircle(
        center,
        radius * (1.02 + 0.30 * breath),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = Brand.goldLight
              .withAlpha((44 * (1 - breath)).round().clamp(0, 255)),
      );
    }
  }

  void _paintCloudFog(Canvas canvas, Size size) {
    for (var i = 0; i < 7; i++) {
      final speed = 0.010 + i * 0.005;
      final drift = animate ? ((_t * speed * 36 + _rand(i + 900)) % 1.3) : _rand(i + 900);
      final cx = (drift - 0.15) * size.width;
      final cy = size.height * (0.12 + i * 0.085);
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
      (0.68, 6, 38),
      (0.75, 8, 54),
      (0.82, 11, 74),
      (0.90, 14, 100),
      (0.97, 17, 136),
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
                    ) +
                amp *
                    0.38 *
                    math.sin(
                      (x / size.width) * math.pi * (7 + layer * 2) -
                          (animate ? _t * math.pi * 2 * speed * 1.7 : 0) +
                          layer,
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
                    ) +
                amp *
                    0.38 *
                    math.sin(
                      (x / size.width) * math.pi * (7 + layer * 2) -
                          (animate ? _t * math.pi * 2 * speed * 1.7 : 0) +
                          layer,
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

  /// Field of glowing blue flowers swaying under the stars (phase 4,
  /// Qur'an journey). Rows grow larger toward the viewer; each flower
  /// is five soft petals around a gold heart, on a slender stem.
  void _paintFlowerField(Canvas canvas, Size size) {
    final horizon = size.height * 0.60;
    // Meadow body deepening toward the bottom.
    final ground = Rect.fromLTWH(
      0,
      horizon,
      size.width,
      size.height - horizon,
    );
    canvas.drawRect(
      ground,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF0A2A3E), Color(0xFF04141F)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(ground),
    );
    // Distant glow where meadow meets sky.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, horizon),
        width: size.width * 1.1,
        height: size.height * 0.10,
      ),
      Paint()..color = const Color(0xFF3E7CB1).withAlpha(36),
    );
    const petalColors = [
      Color(0xFF7FB2E5),
      Color(0xFF5B8FD6),
      Color(0xFF9CC4EE),
      Color(0xFF6E7FD8),
    ];
    for (var i = 0; i < 104; i++) {
      final depth = _rand(i * 5 + 1001);
      final baseX = _rand(i * 5 + 1002) * size.width;
      final baseY = horizon + 8 + depth * depth * (size.height - horizon - 16);
      final stemH = 12 + depth * 44;
      // A breeze travelling across the field: sway phase follows x.
      final sway = animate
          ? math.sin(
                _t * math.pi * 2 * 3 +
                    (baseX / size.width) * math.pi * 3 +
                    i * 0.35,
              ) *
              (2 + depth * 5.5)
          : 0.0;
      final head = Offset(baseX + sway, baseY - stemH);
      // Stem.
      final stem = Path()
        ..moveTo(baseX, baseY)
        ..quadraticBezierTo(
          baseX + sway * 0.4,
          baseY - stemH * 0.55,
          head.dx,
          head.dy,
        );
      canvas.drawPath(
        stem,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1 + depth * 1.4
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF1E5B4A).withAlpha(150),
      );
      final r = 2.6 + depth * 6.4;
      // Glow halo.
      canvas.drawCircle(
        head,
        r * 2.3,
        Paint()
          ..color = petalColors[i % petalColors.length].withAlpha(34),
      );
      // Five petals.
      final petal = petalColors[i % petalColors.length];
      for (var p = 0; p < 5; p++) {
        final angle = p / 5 * math.pi * 2 - math.pi / 2;
        canvas.drawCircle(
          head + Offset(math.cos(angle) * r * 0.72, math.sin(angle) * r * 0.72),
          r * 0.62,
          Paint()..color = petal.withAlpha(205),
        );
      }
      // Gold heart.
      canvas.drawCircle(
        head,
        r * 0.34,
        Paint()..color = Brand.goldLight.withAlpha(235),
      );
    }
  }

  /// Night coast (phase 4, basics journey): the layered sea, dark
  /// rocks in the foreground with foam at their feet, heavier drifting
  /// clouds, and a small faceless silhouette standing facing the water.
  void _paintCoastScene(Canvas canvas, Size size) {
    _paintSeaScene(canvas, size);
    // Heavier cloud banks across the upper sky.
    for (var i = 0; i < 4; i++) {
      final drift = animate
          ? ((_rand(i + 1200) + _t * 0.02 * (i.isEven ? 1 : -1)) % 1.3) - 0.15
          : _rand(i + 1200) - 0.1;
      final cx = drift * size.width;
      final cy = size.height * (0.10 + i * 0.07);
      final w = size.width * (0.65 + _rand(i + 1210) * 0.4);
      final rect = Rect.fromCenter(
        center: Offset(cx, cy),
        width: w,
        height: size.height * 0.09,
      );
      canvas.drawOval(
        rect,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFF0B2237).withAlpha(150),
              const Color(0xFF0B2237).withAlpha(0),
            ],
          ).createShader(rect),
      );
    }
    // Rocks: angular dark silhouettes left and right.
    final rockPaint = Paint()..color = const Color(0xFF020A13);
    final leftRock = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.86)
      ..lineTo(size.width * 0.10, size.height * 0.80)
      ..lineTo(size.width * 0.22, size.height * 0.845)
      ..lineTo(size.width * 0.30, size.height * 0.92)
      ..lineTo(size.width * 0.34, size.height)
      ..close();
    canvas.drawPath(leftRock, rockPaint);
    final rightRock = Path()
      ..moveTo(size.width, size.height)
      ..lineTo(size.width, size.height * 0.82)
      ..lineTo(size.width * 0.90, size.height * 0.775)
      ..lineTo(size.width * 0.79, size.height * 0.815)
      ..lineTo(size.width * 0.70, size.height * 0.90)
      ..lineTo(size.width * 0.66, size.height)
      ..close();
    canvas.drawPath(rightRock, rockPaint);
    // Moonlit rock edges.
    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = Brand.cream.withAlpha(70);
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.86)
        ..lineTo(size.width * 0.10, size.height * 0.80)
        ..lineTo(size.width * 0.22, size.height * 0.845),
      edgePaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(size.width, size.height * 0.82)
        ..lineTo(size.width * 0.90, size.height * 0.775)
        ..lineTo(size.width * 0.79, size.height * 0.815),
      edgePaint,
    );
    // Foam lapping at the rocks, breathing in and out.
    for (var i = 0; i < 10; i++) {
      final breathe = animate
          ? 0.5 + 0.5 * math.sin(_t * math.pi * 2 * 4 + i * 1.1)
          : 0.5;
      final onLeft = i.isEven;
      final cx = size.width *
          (onLeft ? 0.30 + _rand(i + 1300) * 0.10 : 0.60 + _rand(i + 1300) * 0.10);
      final cy = size.height * (0.90 + _rand(i + 1310) * 0.07);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width: size.width * (0.10 + breathe * 0.06),
          height: 5,
        ),
        Paint()..color = Brand.cream.withAlpha((36 + breathe * 60).round()),
      );
    }
    // Small faceless silhouette standing on the right rock, facing
    // the sea. Stillness only — no face, no detail.
    final feet = Offset(size.width * 0.845, size.height * 0.788);
    final figureH = size.height * 0.085;
    final sway = animate ? math.sin(_t * math.pi * 2 * 2) * 1.2 : 0.0;
    final headCenter = Offset(feet.dx + sway, feet.dy - figureH);
    final silhouette = Paint()..color = const Color(0xFF01060D);
    canvas.drawCircle(headCenter, figureH * 0.16, silhouette);
    final body = Path()
      ..moveTo(headCenter.dx - figureH * 0.20, feet.dy)
      ..quadraticBezierTo(
        headCenter.dx - figureH * 0.16,
        feet.dy - figureH * 0.72,
        headCenter.dx,
        feet.dy - figureH * 0.80,
      )
      ..quadraticBezierTo(
        headCenter.dx + figureH * 0.16,
        feet.dy - figureH * 0.72,
        headCenter.dx + figureH * 0.20,
        feet.dy,
      )
      ..close();
    canvas.drawPath(body, silhouette);
    // Faint rim of moonlight on the figure's shoulder.
    canvas.drawArc(
      Rect.fromCircle(center: headCenter, radius: figureH * 0.17),
      -2.4,
      1.5,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = Brand.goldLight.withAlpha(150),
    );
  }

  /// Green night hill (phase 4, ethics journey): layered grassy
  /// slopes under the deep blue sky, grass blades swaying with light
  /// catching their tips, and a soft path of light dots climbing.
  void _paintHillScene(Canvas canvas, Size size) {
    const shades = [0xFF0E3A34, 0xFF0A2C2C, 0xFF061E22];
    for (var layer = 0; layer < shades.length; layer++) {
      final base = 0.66 + layer * 0.11;
      final path = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width; x += 8) {
        final y = size.height * base +
            size.height *
                0.045 *
                math.sin((x / size.width) * math.pi * 1.6 + layer * 1.8);
        path.lineTo(x, y);
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = Color(shades[layer]).withAlpha(215 + layer * 20),
      );
      // Moonlit crest.
      final crest = Path();
      for (var x = 0.0; x <= size.width; x += 8) {
        final y = size.height * base +
            size.height *
                0.045 *
                math.sin((x / size.width) * math.pi * 1.6 + layer * 1.8);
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
          ..strokeWidth = 1.3
          ..color = Brand.goldLight.withAlpha(46 + layer * 20),
      );
    }
    // Swaying grass with glowing tips.
    for (var i = 0; i < 120; i++) {
      final depth = _rand(i * 5 + 1401);
      final baseX = _rand(i * 5 + 1402) * size.width;
      final baseY = size.height * (0.72 + depth * 0.26);
      final bladeH = 8 + depth * 26;
      final sway = animate
          ? math.sin(
                _t * math.pi * 2 * 3 +
                    (baseX / size.width) * math.pi * 3.4 +
                    i * 0.3,
              ) *
              (1.5 + depth * 4.5)
          : 0.0;
      final tip = Offset(baseX + sway, baseY - bladeH);
      canvas.drawPath(
        Path()
          ..moveTo(baseX, baseY)
          ..quadraticBezierTo(
            baseX + sway * 0.3,
            baseY - bladeH * 0.6,
            tip.dx,
            tip.dy,
          ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1 + depth
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF2E7D5B).withAlpha(140),
      );
      if (i % 3 == 0) {
        canvas.drawCircle(
          tip,
          1.1 + depth * 1.4,
          Paint()..color = Brand.goldLight.withAlpha(150),
        );
      }
    }
    // A quiet path of light dots climbing the hill.
    for (var i = 0; i < 9; i++) {
      final t = i / 8;
      final x = size.width * (0.30 + t * 0.38) +
          math.sin(t * math.pi * 2) * size.width * 0.03;
      final y = size.height * (0.96 - t * 0.26);
      final pulse = animate
          ? 0.6 + 0.4 * math.sin(_t * math.pi * 2 * 4 - i * 0.9)
          : 0.85;
      canvas.drawCircle(
        Offset(x, y),
        2.2 + t * 1.6,
        Paint()
          ..color =
              Brand.goldLight.withAlpha((170 * pulse).round().clamp(0, 255)),
      );
    }
  }

  /// Tiny drifting motes of light, like dust in moonlight.
  void _paintLightParticles(Canvas canvas, Size size) {
    for (var i = 0; i < 58; i++) {
      final driftX = animate
          ? math.sin(_t * math.pi * 2 * 2 + i * 1.3) * 9
          : 0.0;
      final rise = animate
          ? ((_rand(i + 600) + _t * 0.05) % 1.0)
          : _rand(i + 600);
      final x = _rand(i + 610) * size.width + driftX;
      final y = size.height * (0.92 - rise * 0.8);
      final twinkle = animate
          ? 0.55 + 0.45 * math.sin(_t * math.pi * 2 * 5 + i * 2.3)
          : 0.85;
      final alpha = ((36 + 84 * _rand(i + 620)) * twinkle).round();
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
        oldDelegate.overlayOnly != overlayOnly ||
        oldDelegate.animate != animate ||
        oldDelegate.palette.dayPhase != palette.dayPhase ||
        oldDelegate.palette.warmth != palette.warmth ||
        oldDelegate.palette.softness != palette.softness;
  }
}
