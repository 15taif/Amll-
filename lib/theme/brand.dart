import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Visual identity of «اكتشف الإسلام» (phase 11, balanced modern):
/// Marco rejected the phase-10 white gallery («سيئ جدا خليه عصري مو
/// مبالغ فيه») and then asked for matte buttons («الأزرار مره
/// لماعه»). So: a deep calm night-ink canvas with one very subtle
/// gradient, dark soft-glass cards, a small refined matte-gold
/// touch and one muted mint accent. No bright white, no saturated
/// blue, no vivid mesh blobs, no glossy buttons. Modern through
/// order and spacing, not exaggeration. Legacy token names are
/// kept so call sites stay stable; their values are the new system.
abstract final class Brand {
  /// Balanced night tokens (phase 11). Names are legacy aliases:
  /// [gallery] is the page background, [band] the card surface,
  /// [primaryBlue] the matte-gold primary action, [linkBlue] the
  /// muted mint accent for links and quiet icons.
  static const Color gallery = Color(0xFF0A151D);
  static const Color band = Color(0xFF15242F);
  static const Color textInk = Color(0xFFF0EADD);
  static const Color textSecondary = Color(0xFFA9B8BC);
  static const Color primaryBlue = Color(0xFFC8A15E);
  static const Color linkBlue = Color(0xFF93C9B8);
  static const double cardRadius = 24;
  static const double sectionGap = 44;
  static const double itemGap = 16;

  /// Semantic aliases for new code.
  static const Color background = gallery;
  static const Color surface = band;
  static const Color matteGold = primaryBlue;
  static const Color mint = linkBlue;
  static const Color hairline = Color(0xFF263845);

  static const Color tealDark = Color(0xFF084A40);
  static const Color teal = Color(0xFF0E6B5C);
  static const Color tealLight = Color(0xFF178C75);
  static const Color goldDark = Color(0xFF9A7A42);
  static const Color gold = Color(0xFFC8A15E);
  static const Color goldLight = Color(0xFFE3C98F);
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

  /// Muted scene accents only (phase 11): desaturated so nothing
  /// shouts over the calm night.
  static const Color ink = Color(0xFF04101E);
  static const Color aurora = Color(0xFF7FB8A4);
  static const Color violet = Color(0xFF8A93B8);
  static const Color coral = Color(0xFFC98A6B);
  static const Color sky = Color(0xFF7FA8B8);
  static const Color rose = Color(0xFFB88A96);

  /// Legacy pair API retained for scene-adjacent accents only;
  /// browsing cards stay matte and near-flat (phase 11).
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

  /// One calm 24px radius for cards and media. Kept under the old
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
    // Calm night mark: deep disc, faint mint orbit ring, matte
    // gold star, dark centre with a small mint star and gold dot.
    canvas.drawCircle(center, half * 0.98, Paint()..color = Brand.band);
    canvas.drawCircle(
      center,
      half * 0.94,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, size.width * 0.022)
        ..color = Brand.linkBlue.withAlpha(70),
    );
    canvas.drawPath(
      eightPointStarPath(center, half * 0.72),
      Paint()..color = Brand.gold,
    );
    canvas.drawCircle(center, half * 0.42, Paint()..color = Brand.gallery);
    canvas.drawPath(
      eightPointStarPath(center, half * 0.24),
      Paint()..color = Brand.linkBlue,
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
