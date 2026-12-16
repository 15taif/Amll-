import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Animated scene visual drawn entirely in code (no image/Lottie assets):
/// a slow Islamic geometric pattern (eight-point stars), arch, waves, sun or
/// crescent, with a gently pulsing Material icon in the centre.
///
/// [variant] keys come from content JSON: star, arch, waves, sun, moon,
/// book, heart, hands, balance.
class AnimatedVisual extends StatefulWidget {
  const AnimatedVisual({super.key, required this.variant, this.height = 220});

  final String variant;
  final double height;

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
      duration: const Duration(seconds: 24),
    )..repeat();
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
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [scheme.primary, scheme.tertiary],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
          ),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final pulse =
                  1 + 0.05 * math.sin(_controller.value * math.pi * 4);
              return Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: _PatternPainter(
                      progress: _controller.value,
                      variant: widget.variant,
                      color: scheme.onPrimary,
                    ),
                  ),
                  Center(
                    child: Transform.scale(
                      scale: pulse,
                      child: Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: scheme.onPrimary.withAlpha(36),
                          border: Border.all(
                            color: scheme.onPrimary.withAlpha(120),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          _icon,
                          size: 46,
                          color: scheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  const _PatternPainter({
    required this.progress,
    required this.variant,
    required this.color,
  });

  final double progress;
  final String variant;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    switch (variant) {
      case 'waves':
        _paintWaves(canvas, size);
        break;
      case 'arch':
        _paintArches(canvas, size);
        break;
      case 'sun':
        _paintSun(canvas, size);
        break;
      case 'moon':
        _paintMoon(canvas, size);
        _paintStars(canvas, size, sparse: true);
        break;
      default:
        _paintStars(canvas, size, sparse: false);
    }
  }

  Paint _stroke(int alpha, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = color.withAlpha(alpha);

  /// Slowly swaying lattice of eight-point stars.
  void _paintStars(Canvas canvas, Size size, {required bool sparse}) {
    final sway = math.sin(progress * math.pi * 2) * 0.06;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(sway);
    canvas.translate(-size.width / 2, -size.height / 2);
    final step = sparse ? 92.0 : 64.0;
    final paint = _stroke(sparse ? 55 : 70, 1.2);
    for (var x = -step; x < size.width + step; x += step) {
      for (var y = -step; y < size.height + step; y += step) {
        final offset = ((y / step).round().isEven) ? 0.0 : step / 2;
        canvas.drawPath(
          _eightPointStar(Offset(x + offset, y), step * 0.34),
          paint,
        );
      }
    }
    canvas.restore();
  }

  Path _eightPointStar(Offset center, double radius) {
    final path = Path();
    const points = 16;
    for (var i = 0; i < points; i++) {
      final angle = (i / points) * math.pi * 2 - math.pi / 2;
      final r = i.isEven ? radius : radius * 0.55;
      final point = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  void _paintWaves(Canvas canvas, Size size) {
    for (var row = 0; row < 5; row++) {
      final baseY = size.height * (0.18 + row * 0.16);
      final path = Path()..moveTo(0, baseY);
      for (var x = 0.0; x <= size.width; x += 8) {
        final y = baseY +
            10 *
                math.sin(
                  (x / size.width) * math.pi * 4 +
                      progress * math.pi * 2 +
                      row,
                );
        path.lineTo(x, y);
      }
      canvas.drawPath(path, _stroke(60 + row * 18, 1.6));
    }
  }

  void _paintArches(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    for (var i = 0; i < 4; i++) {
      final inset = 18.0 + i * 26;
      final breathe = 3 * math.sin(progress * math.pi * 2 + i);
      final width = size.width - inset * 2;
      final height = size.height - inset;
      final left = centerX - width / 2;
      final top = inset * 0.4 + breathe;
      final path = Path()
        ..moveTo(left, size.height)
        ..lineTo(left, top + height * 0.35)
        ..quadraticBezierTo(
          left,
          top,
          centerX,
          top,
        )
        ..quadraticBezierTo(
          left + width,
          top,
          left + width,
          top + height * 0.35,
        )
        ..lineTo(left + width, size.height);
      canvas.drawPath(path, _stroke(120 - i * 22, 1.6));
    }
  }

  void _paintSun(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rotation = math.sin(progress * math.pi * 2) * 0.12;
    for (var i = 0; i < 12; i++) {
      final angle = rotation + (i / 12) * math.pi * 2;
      final inner = 58.0;
      final outer = 78.0 + 8 * math.sin(progress * math.pi * 4 + i);
      canvas.drawLine(
        center + Offset(inner * math.cos(angle), inner * math.sin(angle)),
        center + Offset(outer * math.cos(angle), outer * math.sin(angle)),
        _stroke(110, 2),
      );
    }
    canvas.drawCircle(center, 52, _stroke(90, 1.5));
    canvas.drawCircle(center, 66, _stroke(55, 1.2));
  }

  void _paintMoon(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final drift = 4 * math.sin(progress * math.pi * 2);
    final outer = Path()
      ..addOval(Rect.fromCircle(center: center, radius: 54));
    final cut = Path()
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(26, -14 + drift),
          radius: 46,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, outer, cut);
    canvas.drawPath(
      crescent,
      Paint()
        ..style = PaintingStyle.fill
        ..color = color.withAlpha(70),
    );
    canvas.drawPath(crescent, _stroke(130, 1.6));
  }

  @override
  bool shouldRepaint(_PatternPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.variant != variant ||
        oldDelegate.color != color;
  }
}
