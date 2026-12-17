import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Visual identity of «اكتشف الإسلام» (phase 12, Apple gallery +
/// tuned liquid glass): Marco settled it — «أبل احسن بس اللكود
/// جلاس مو مضبوط». So the approved identity is the phase-10 Apple
/// white gallery (white canvas, #F5F5F7 bands, one saturated blue,
/// 28px flat cards, huge quiet type, night scenes framed as the
/// central picture), and all the craft goes into the liquid glass
/// floating over it: strong backdrop blur, a thin bright rim, a
/// lens indicator that stretches and deforms, jelly press — with
/// the sheen kept thin and refined, never shiny («الأزرار مره
/// لماعه» still stands). Legacy token names are kept so call
/// sites stay stable; their values are the Apple system.
abstract final class Brand {
  /// Apple gallery tokens (phase 12). Names are legacy aliases:
  /// [gallery] is the white canvas, [band] the #F5F5F7 feature
  /// band / flat card surface, [primaryBlue] the one saturated
  /// blue for compact filled actions, [linkBlue] the link blue.
  static const Color gallery = Color(0xFFFFFFFF);
  static const Color band = Color(0xFFF5F5F7);
  static const Color textInk = Color(0xFF1D1D1F);
  static const Color textSecondary = Color(0xFF6E6E73);
  static const Color primaryBlue = Color(0xFF0071E3);
  static const Color linkBlue = Color(0xFF0066CC);
  static const double cardRadius = 28;
  static const double sectionGap = 56;
  static const double itemGap = 16;

  /// Semantic aliases for new code.
  static const Color background = gallery;
  static const Color surface = band;
  static const Color accent = primaryBlue;
  static const Color accentLight = Color(0xFF4DA3FF);
  static const Color hairline = Color(0xFFE8E8ED);

  static const Color tealDark = Color(0xFF084A40);
  static const Color teal = Color(0xFF0E6B5C);
  static const Color tealLight = Color(0xFF178C75);
  static const Color goldDark = Color(0xFF9A7A42);
  static const Color gold = Color(0xFFC8A15E);
  static const Color goldLight = Color(0xFFE3C98F);
  static const Color cream = Color(0xFFF5F5F7);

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

  /// Muted scene accents only: desaturated so nothing shouts over
  /// the night scenes framed inside the white gallery.
  static const Color ink = Color(0xFF04101E);
  static const Color aurora = Color(0xFF7FB8A4);
  static const Color violet = Color(0xFF8A93B8);
  static const Color coral = Color(0xFFC98A6B);
  static const Color sky = Color(0xFF7FA8B8);
  static const Color rose = Color(0xFFB88A96);

  /// Legacy pair API retained for scene-adjacent accents only;
  /// browsing cards stay flat white/band with no gradients.
  static const List<(Color, Color)> tileGradients = [
    (primaryBlue, linkBlue),
    (night, nightTeal),
    (primaryBlue, linkBlue),
    (nightTeal, night),
    (primaryBlue, linkBlue),
    (night, nightTeal),
  ];

  static (Color, Color) tileGradient(int index) =>
      tileGradients[index.abs() % tileGradients.length];

  /// One Apple 28px radius for cards and media. Kept under the old
  /// name so call sites stay stable; [big]/[flip] are ignored.
  static BorderRadius organicRadius({double big = 38, bool flip = false}) {
    return BorderRadius.circular(cardRadius);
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
    // Apple mark: band disc on white, pale orbit ring, flat blue
    // star, white centre with a small blue star and one tiny gold
    // dot — the only gold left in the identity.
    canvas.drawCircle(center, half * 0.98, Paint()..color = Brand.band);
    canvas.drawCircle(
      center,
      half * 0.94,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, size.width * 0.022)
        ..color = Brand.primaryBlue.withAlpha(46),
    );
    canvas.drawPath(
      eightPointStarPath(center, half * 0.72),
      Paint()..color = Brand.primaryBlue,
    );
    canvas.drawCircle(center, half * 0.42, Paint()..color = Brand.gallery);
    canvas.drawPath(
      eightPointStarPath(center, half * 0.24),
      Paint()..color = Brand.primaryBlue,
    );
    canvas.drawCircle(center, half * 0.09, Paint()..color = Brand.gold);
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
