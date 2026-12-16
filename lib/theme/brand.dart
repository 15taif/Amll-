import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Visual identity of «اكتشف الإسلام» (phase 9 redesign): a luminous
/// night reborn as a living mesh of aurora mint, violet, coral and
/// gold over deep ink — Marco called the old teal-and-cream look
/// «كلاسيكي قديم مو عصري», so the palette, shapes and type scale all
/// broke with it. Organic oversized corners, huge Markazi headlines,
/// generous air; gold remains the thread of light through it.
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

  /// Phase 9 vivid accents over the luminous night.
  static const Color ink = Color(0xFF04101E);
  static const Color aurora = Color(0xFF1FD6A4);
  static const Color violet = Color(0xFF7C6CF0);
  static const Color coral = Color(0xFFFF8A66);
  static const Color sky = Color(0xFF3EC6E0);
  static const Color rose = Color(0xFFF26D9D);

  /// Per-journey / per-tile gradient pairs, cycled by index so no two
  /// neighbouring cards share a colour story.
  static const List<(Color, Color)> tileGradients = [
    (aurora, teal),
    (violet, Color(0xFF3D348B)),
    (coral, amber),
    (sky, Color(0xFF1D6FA5)),
    (rose, violet),
    (gold, amber),
  ];

  static (Color, Color) tileGradient(int index) =>
      tileGradients[index.abs() % tileGradients.length];

  /// Organic corner language: three huge corners, one tight — cards
  /// feel grown, not machined. [flip] mirrors for alternating rows.
  static BorderRadius organicRadius({double big = 38, bool flip = false}) {
    return BorderRadius.only(
      topRight: Radius.circular(big),
      topLeft: Radius.circular(flip ? 14 : big),
      bottomRight: Radius.circular(flip ? big : 14),
      bottomLeft: Radius.circular(big),
    );
  }
}

/// Type system (phase 4): «مركزي» Markazi Text everywhere — Marco
/// rejected two full sample sets, then chose Markazi (no. 4 of the
/// third set). One family carries verses, dhikr, headings,
/// explanation, buttons and counters, differentiated by weight
/// (400/500/600/700) and size rather than by family. Open-licensed
/// (SIL OFL 1.1, google/fonts ofl/markazitext); upstream is a
/// variable font, so CI instantiates static weights into
/// assets/fonts/ via scripts/download_fonts.sh because font files
/// are binary and never committed. Markazi covers Arabic, Latin and
/// both digit sets; the ﷺ ligature is absent and falls back to the
/// system font automatically.
abstract final class BrandFonts {
  static const String family = 'MarkaziText';

  /// Qur'anic verses and large dhikr text (bold weight at call site).
  static const String verse = family;

  /// Journey and screen headings (bold weight at call site).
  static const String heading = family;

  /// Interface, explanation, buttons and counters.
  static const String ui = family;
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

/// The brand mark: gradient eight-point star in an aurora orbit ring —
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
    // Orbit ring with a satellite dot: the mark now reads as a small
    // glowing system, matching the redesigned app icon.
    canvas.drawCircle(
      center,
      half * 0.94,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, size.width * 0.022)
        ..color = Brand.aurora.withAlpha(150),
    );
    canvas.drawCircle(
      Offset(center.dx + half * 0.66, center.dy - half * 0.66),
      half * 0.09,
      Paint()..color = Brand.coral,
    );
    final starRect = Rect.fromCircle(center: center, radius: half * 0.78);
    canvas.drawPath(
      eightPointStarPath(center, half * 0.72),
      Paint()
        ..shader = const LinearGradient(
          colors: [Brand.goldLight, Brand.gold, Brand.coral],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ).createShader(starRect),
    );
    canvas.drawCircle(center, half * 0.42, Paint()..color = Brand.ink);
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
