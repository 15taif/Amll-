import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/brand.dart';
import 'light_thread.dart';

/// Short, calm, code-drawn opening/completion moments (phase 4),
/// inspired by luminous night videos Marco approved — patterns only,
/// no copied assets:
///
/// - [FloatingQuranIntro]: an open mushaf floating above clouds under
///   stars, golden rays rising from abstract page lines (no generated
///   readable text). Shown once when the app opens.
/// - [JourneyCompletionBurst]: Islamic geometric shards gather, then
///   burst softly in gold light around the word «الله» when a journey
///   is completed.
///
/// Phase 5 enriches both: rising light motes and a breathing halo in
/// the intro, more shards and gold dust with an elastic word entrance
/// in the burst.
///
/// Both are tap-to-skip, silent, and respect reduced motion: with
/// system animations disabled they rest on a still frame briefly and
/// finish on their own. Each carries a semantics label for screen
/// readers and a visible skip hint.
class FloatingQuranIntro extends StatefulWidget {
  const FloatingQuranIntro({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<FloatingQuranIntro> createState() => _FloatingQuranIntroState();
}

class _FloatingQuranIntroState extends State<FloatingQuranIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _stillTimer;
  bool _finished = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _finish();
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.of(context).disableAnimations) {
      // Reduced motion: one calm still frame, then continue.
      _controller.value = 0.55;
      _stillTimer = Timer(const Duration(milliseconds: 900), _finish);
    } else {
      _controller.forward();
    }
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    _stillTimer?.cancel();
    widget.onDone();
  }

  @override
  void dispose() {
    _stillTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'اكتشف الإسلام. المس الشاشة للتخطي.',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _finish,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final p = _controller.value;
            final fadeIn = (p / 0.16).clamp(0.0, 1.0);
            final fadeOut = ((1 - p) / 0.18).clamp(0.0, 1.0);
            final opacity = math.min(fadeIn, fadeOut);
            return Opacity(
              opacity: opacity,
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
                  CustomPaint(painter: _FloatingQuranPainter(progress: p)),
                  Align(
                    alignment: const Alignment(0, 0.52),
                    child: Opacity(
                      opacity: Curves.easeOutCubic.transform(
                        ((p - 0.18) / 0.30).clamp(0.0, 1.0),
                      ),
                      child: Transform.translate(
                        offset: Offset(
                          0,
                          18 *
                              (1 -
                                  Curves.easeOutCubic.transform(
                                    ((p - 0.18) / 0.30).clamp(0.0, 1.0),
                                  )),
                        ),
                        child: Text(
                          'اكتشف الإسلام',
                      style: TextStyle(
                        fontFamily: BrandFonts.heading,
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                        color: Brand.cream,
                          shadows: const [
                            Shadow(color: Color(0xB3000000), blurRadius: 14),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ),
                  Align(
                    alignment: const Alignment(0, 0.72),
                    child: SizedBox(
                      width: 240,
                      child: LightThread(progress: p, animate: false),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, 0.88),
                    child: Text(
                      'المس الشاشة للتخطي',
                      style: TextStyle(
                        fontFamily: BrandFonts.ui,
                        fontSize: 13,
                        color: Brand.cream.withAlpha(160),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FloatingQuranPainter extends CustomPainter {
  const _FloatingQuranPainter({required this.progress});

  final double progress;

  double _rand(int seed) {
    final value = math.sin(seed * 127.1 + 311.7) * 43758.5453;
    return value - value.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Stars.
    for (var i = 0; i < 90; i++) {
      final x = _rand(i * 3 + 1) * size.width;
      final y = _rand(i * 3 + 2) * size.height * 0.6;
      final twinkle =
          0.65 + 0.35 * math.sin(progress * math.pi * 6 + i * 1.7);
      canvas.drawCircle(
        Offset(x, y),
        0.8 + _rand(i + 500) * 1.3,
        Paint()
          ..color = Brand.cream
              .withAlpha((150 * twinkle).round().clamp(0, 255)),
      );
    }

    final center = Offset(size.width * 0.5, size.height * 0.36);
    final bob = math.sin(progress * math.pi * 2) * size.height * 0.012;
    final bookCenter = center + Offset(0, bob);
    final bookW = size.width * 0.62;
    final bookH = bookW * 0.62;

    // Golden rays rising from the pages.
    final rayAlpha = (70 * math.sin(progress * math.pi)).round();
    for (var i = 0; i < 9; i++) {
      final spread = (i - 4) / 4;
      final sway = math.sin(progress * math.pi * 2 + i) * 10;
      final ray = Path()
        ..moveTo(bookCenter.dx + spread * bookW * 0.36, bookCenter.dy)
        ..lineTo(
          bookCenter.dx + spread * bookW * 0.85 + sway,
          bookCenter.dy - size.height * 0.34,
        )
        ..lineTo(
          bookCenter.dx + spread * bookW * 0.95 + sway,
          bookCenter.dy - size.height * 0.34,
        )
        ..lineTo(bookCenter.dx + spread * bookW * 0.44, bookCenter.dy)
        ..close();
      canvas.drawPath(
        ray,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Brand.goldLight.withAlpha(rayAlpha),
              Brand.goldLight.withAlpha(0),
            ],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ).createShader(
            Rect.fromLTWH(
              0,
              bookCenter.dy - size.height * 0.34,
              size.width,
              size.height * 0.34,
            ),
          ),
      );
    }
    // Halo behind the book.
    final haloRadius = bookW * (0.82 + 0.07 * math.sin(progress * math.pi * 2));
    canvas.drawCircle(
      bookCenter,
      haloRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Brand.goldLight.withAlpha(64),
            Brand.goldLight.withAlpha(0),
          ],
        ).createShader(
          Rect.fromCircle(center: bookCenter, radius: haloRadius),
        ),
    );

    // Light motes rising from the pages toward the stars.
    for (var i = 0; i < 42; i++) {
      final rise = (_rand(i + 700) + progress * 0.55) % 1.0;
      final x = bookCenter.dx +
          (_rand(i + 710) - 0.5) * bookW * 1.15 +
          math.sin(progress * math.pi * 4 + i * 1.9) * 8;
      final y = bookCenter.dy - rise * size.height * 0.34;
      canvas.drawCircle(
        Offset(x, y),
        1 + _rand(i + 720) * 2,
        Paint()
          ..color = Brand.goldLight
              .withAlpha((150 * (1 - rise)).round().clamp(0, 255)),
      );
    }

    _paintOpenBook(canvas, bookCenter, bookW, bookH);

    // Clouds below, drifting slowly.
    for (var i = 0; i < 7; i++) {
      final drift = ((_rand(i + 900) + progress * 0.03 * (i.isEven ? 1 : -1)) %
              1.3) -
          0.15;
      final cx = drift * size.width;
      final cy = size.height * (0.58 + _rand(i + 910) * 0.30);
      final w = size.width * (0.5 + _rand(i + 920) * 0.45);
      final h = size.height * 0.075;
      final rect = Rect.fromCenter(center: Offset(cx, cy), width: w, height: h);
      canvas.drawOval(
        rect,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Brand.cream.withAlpha(34),
              Brand.cream.withAlpha(0),
            ],
          ).createShader(rect),
      );
    }
  }

  /// Open mushaf: teal-and-gold cover, two cream pages, abstract line
  /// strokes only — never generated readable text.
  void _paintOpenBook(Canvas canvas, Offset center, double w, double h) {
    final left = center.dx - w / 2;
    final right = center.dx + w / 2;
    final top = center.dy - h / 2;
    final bottom = center.dy + h / 2;
    final curve = h * 0.16;

    // Cover, slightly larger than the pages.
    final cover = Path()
      ..moveTo(left - 8, top + curve * 0.4)
      ..quadraticBezierTo(
        center.dx - w * 0.25,
        top - curve * 0.5,
        center.dx,
        top + curve * 0.55,
      )
      ..quadraticBezierTo(
        center.dx + w * 0.25,
        top - curve * 0.5,
        right + 8,
        top + curve * 0.4,
      )
      ..lineTo(right + 8, bottom + 8)
      ..quadraticBezierTo(
        center.dx + w * 0.25,
        bottom - curve * 0.4,
        center.dx,
        bottom + curve * 0.45,
      )
      ..quadraticBezierTo(
        center.dx - w * 0.25,
        bottom - curve * 0.4,
        left - 8,
        bottom + 8,
      )
      ..close();
    canvas.drawPath(cover, Paint()..color = Brand.tealDark);
    canvas.drawPath(
      cover,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Brand.gold.withAlpha(220),
    );

    // Pages.
    for (final side in [-1, 1]) {
      final outerX = side < 0 ? left : right;
      final page = Path()
        ..moveTo(center.dx, top + curve * 0.55)
        ..quadraticBezierTo(
          center.dx + side * w * 0.25,
          top - curve * 0.45,
          outerX,
          top + curve * 0.45,
        )
        ..lineTo(outerX, bottom)
        ..quadraticBezierTo(
          center.dx + side * w * 0.25,
          bottom - curve * 0.45,
          center.dx,
          bottom + curve * 0.4,
        )
        ..close();
      canvas.drawPath(page, Paint()..color = Brand.cream);
      canvas.drawPath(
        page,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = Brand.gold.withAlpha(180),
      );
      // Abstract script lines, gently curved with the page.
      final linePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = Brand.tealDark.withAlpha(120);
      for (var row = 0; row < 6; row++) {
        final y = top + h * (0.24 + row * 0.115);
        final inset = w * (0.07 + _rand(row * 7 + (side < 0 ? 1 : 40)) * 0.05);
        final startX = side < 0 ? left + inset : center.dx + w * 0.06;
        final endX = side < 0 ? center.dx - w * 0.06 : right - inset;
        final line = Path()
          ..moveTo(startX, y)
          ..quadraticBezierTo(
            (startX + endX) / 2,
            y - curve * 0.22,
            endX,
            y,
          );
        canvas.drawPath(line, linePaint);
      }
    }
    // Spine shadow.
    canvas.drawLine(
      Offset(center.dx, top + curve * 0.55),
      Offset(center.dx, bottom + curve * 0.4),
      Paint()
        ..strokeWidth = 2.4
        ..color = Brand.tealDark.withAlpha(90),
    );
  }

  @override
  bool shouldRepaint(_FloatingQuranPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Geometric shards gather, then burst in soft gold light around
/// «الله» when a journey is completed. Calm and reverent, tap to skip.
class JourneyCompletionBurst extends StatefulWidget {
  const JourneyCompletionBurst({
    super.key,
    required this.journeyTitle,
    required this.onDone,
  });

  final String journeyTitle;
  final VoidCallback onDone;

  @override
  State<JourneyCompletionBurst> createState() =>
      _JourneyCompletionBurstState();
}

class _JourneyCompletionBurstState extends State<JourneyCompletionBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _stillTimer;
  bool _finished = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _finish();
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.of(context).disableAnimations) {
      _controller.value = 0.7;
      _stillTimer = Timer(const Duration(milliseconds: 1100), _finish);
    } else {
      _controller.forward();
    }
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    _stillTimer?.cancel();
    widget.onDone();
  }

  @override
  void dispose() {
    _stillTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'أتممت رحلة ${widget.journeyTitle}. المس الشاشة للمتابعة.',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _finish,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final p = _controller.value;
            final wordIn = Curves.easeOutCubic
                .transform(((p - 0.30) / 0.35).clamp(0.0, 1.0));
            final wordScale = Curves.easeOutBack
                .transform(((p - 0.30) / 0.45).clamp(0.0, 1.0));
            final fadeOut = ((1 - p) / 0.16).clamp(0.0, 1.0);
            return Opacity(
              opacity: fadeOut,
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
                  CustomPaint(painter: _BurstPainter(progress: p)),
                  Align(
                    alignment: const Alignment(0, -0.08),
                    child: Opacity(
                      opacity: wordIn,
                      child: Transform.scale(
                        scale: 0.80 + 0.20 * wordScale,
                        child: const Text(
                          'الله',
                          style: TextStyle(
                            fontFamily: BrandFonts.verse,
                            fontSize: 92,
                            fontWeight: FontWeight.w700,
                            height: 1.4,
                            color: Brand.goldLight,
                            shadows: [
                              Shadow(
                                color: Color(0x99D4A853),
                                blurRadius: 34,
                              ),
                              Shadow(
                                color: Color(0xB3000000),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, 0.38),
                    child: Opacity(
                      opacity: wordIn,
                      child: Text(
                        'أتممت رحلة ${widget.journeyTitle}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: BrandFonts.heading,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          height: 1.6,
                          color: Brand.cream,
                          shadows: [
                            Shadow(color: Color(0xB3000000), blurRadius: 10),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, 0.60),
                    child: SizedBox(
                      width: 240,
                      child: LightThread(progress: p, animate: false),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, 0.88),
                    child: Text(
                      'المس الشاشة للمتابعة',
                      style: TextStyle(
                        fontFamily: BrandFonts.ui,
                        fontSize: 13,
                        color: Brand.cream.withAlpha(160),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  const _BurstPainter({required this.progress});

  final double progress;

  double _rand(int seed) {
    final value = math.sin(seed * 127.1 + 311.7) * 43758.5453;
    return value - value.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.42);
    final maxRadius = size.shortestSide * 0.46;

    // Soft halo swelling as the shards burst.
    final burst = Curves.easeOutCubic
        .transform(((progress - 0.45) / 0.55).clamp(0.0, 1.0));
    final haloRadius = maxRadius * (0.35 + 0.75 * burst);
    canvas.drawCircle(
      center,
      haloRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Brand.goldLight.withAlpha(58),
            Brand.goldLight.withAlpha(0),
          ],
        ).createShader(
          Rect.fromCircle(center: center, radius: haloRadius),
        ),
    );

    // Eight-point-star shards: gather inward, then drift outward
    // fading — a gentle burst, never an explosion.
    const shardCount = 56;
    for (var i = 0; i < shardCount; i++) {
      final angle = (i / shardCount) * math.pi * 2 + _rand(i + 11) * 0.24;
      final ring = 0.55 + _rand(i + 21) * 0.45;
      final double radiusFactor;
      final double alphaFactor;
      if (progress < 0.45) {
        final gather = Curves.easeInOutCubic.transform(progress / 0.45);
        radiusFactor = ring * (1 - 0.72 * gather);
        alphaFactor = 0.25 + 0.75 * gather;
      } else {
        radiusFactor = ring * (0.28 + 0.95 * burst);
        alphaFactor = 1 - burst * 0.85;
      }
      final pos = center +
          Offset(
            math.cos(angle) * maxRadius * radiusFactor,
            math.sin(angle) * maxRadius * radiusFactor * 1.12,
          );
      final shardSize = 4 + _rand(i + 31) * 9;
      final colors = [Brand.gold, Brand.goldLight, Brand.tealLight, Brand.cream];
      final color = colors[i % colors.length];
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angle + progress * (i.isEven ? 1.6 : -1.6));
      canvas.drawPath(
        eightPointStarPath(Offset.zero, shardSize),
        Paint()
          ..color = color.withAlpha(
            (215 * alphaFactor).round().clamp(0, 255),
          ),
      );
      canvas.restore();
    }

    // Fine gold dust.
    for (var i = 0; i < 54; i++) {
      final angle = _rand(i + 51) * math.pi * 2;
      final radiusFactor = (0.2 + _rand(i + 61) * 0.8) *
          (progress < 0.45 ? 1 - progress : 0.55 + burst);
      final pos = center +
          Offset(
            math.cos(angle) * maxRadius * radiusFactor,
            math.sin(angle) * maxRadius * radiusFactor * 1.12,
          );
      canvas.drawCircle(
        pos,
        1 + _rand(i + 71) * 1.8,
        Paint()
          ..color = Brand.goldLight
              .withAlpha((140 * (1 - progress * 0.6)).round()),
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
