import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Visual identity of «اكتشف الإسلام»: calm deep teal with warm gold,
/// matching the generated app icon (gold eight-point star on teal).
abstract final class Brand {
  static const Color tealDark = Color(0xFF084A40);
  static const Color teal = Color(0xFF0E6B5C);
  static const Color tealLight = Color(0xFF178C75);
  static const Color goldDark = Color(0xFFB08434);
  static const Color gold = Color(0xFFD4A853);
  static const Color goldLight = Color(0xFFEECD8A);
  static const Color cream = Color(0xFFF7F3EA);

  /// Dark luminous night palette for lesson scenes and the home header:
  /// deep navy-teal darkness with pearl and amber light, in the spirit of
  /// a calm cinematic dhikr video. Lesson scenes stay dark in both themes.
  static const Color nightDeep = Color(0xFF030D18);
  static const Color night = Color(0xFF071E30);
  static const Color nightTeal = Color(0xFF0A2E3A);
  static const Color pearl = Color(0xFFF3EAD8);
  static const Color amber = Color(0xFFC97E2C);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [tealLight, teal, tealDark],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );
}

/// Eight-point star (khatam) path centred at [center] — the app's mark,
/// drawn in code so no image asset is needed.
Path eightPointStarPath(Offset center, double halfSide) {
  final path = Path();
  const points = 16;
  for (var i = 0; i < points; i++) {
    final angle = (i / points) * math.pi * 2 - math.pi / 2;
    final radius = i.isEven ? halfSide * 1.30656 : halfSide * 0.72;
    final point = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    if (i == 0) {
      path.moveTo(point.dx, point.dy);
    } else {
      path.lineTo(point.dx, point.dy);
    }
  }
  return path..close();
}

/// The brand mark: gold eight-point star, teal centre, cream dot —
/// the same motif as the generated app icon.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _BrandMarkPainter()),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final half = size.width / 2;
    canvas.drawPath(
      eightPointStarPath(center, half * 0.72),
      Paint()..color = Brand.gold,
    );
    canvas.drawCircle(center, half * 0.42, Paint()..color = Brand.tealDark);
    canvas.drawCircle(
      center,
      half * 0.42,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, size.width * 0.02)
        ..color = Brand.goldLight,
    );
    canvas.drawPath(
      eightPointStarPath(center, half * 0.24),
      Paint()..color = Brand.gold,
    );
    canvas.drawCircle(center, half * 0.09, Paint()..color = Brand.cream);
  }

  @override
  bool shouldRepaint(_BrandMarkPainter oldDelegate) => false;
}

/// Subtle lattice of eight-point stars for headers and scene backgrounds.
class StarPatternPainter extends CustomPainter {
  const StarPatternPainter({
    required this.color,
    this.step = 72,
    this.alpha = 46,
    this.phase = 0,
  });

  final Color color;
  final double step;
  final int alpha;

  /// Slow sway phase in [0, 1); 0 keeps the pattern still.
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final sway = math.sin(phase * math.pi * 2) * 0.05;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(sway);
    canvas.translate(-size.width / 2, -size.height / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = color.withAlpha(alpha);
    for (var x = -step; x < size.width + step; x += step) {
      for (var y = -step; y < size.height + step; y += step) {
        final offset = ((y / step).round().isEven) ? 0.0 : step / 2;
        canvas.drawPath(
          eightPointStarPath(Offset(x + offset, y), step * 0.26),
          paint,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(StarPatternPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.step != step ||
        oldDelegate.alpha != alpha ||
        oldDelegate.phase != phase;
  }
}
