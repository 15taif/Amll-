import 'package:flutter/material.dart';

import '../services/progress_service.dart';
import '../theme/brand.dart';
import 'stretchy_title.dart';

/// Calm night backdrop (phase 11): one very subtle vertical
/// gradient over deep ink, gently warmed/cooled by the appearance
/// phase (dawn→night tints the background a little, never a bright
/// wash). No mesh blobs, no motion. The old class name/API is kept
/// so call sites stay stable; [dark] and [intensity] are ignored.
class MeshBackdrop extends StatelessWidget {
  const MeshBackdrop({super.key, this.dark = true, this.intensity = 1});

  final bool dark;
  final double intensity;

  @override
  Widget build(BuildContext context) {
    final palette = ProgressService.instance.appearancePalette;
    // Blend only a whisper of the phase colour into the ink so the
    // background breathes with dawn→night without ever brightening.
    final top = Color.lerp(Brand.gallery, palette.ambientDark.first, 0.38)!;
    final bottom =
        Color.lerp(Brand.gallery, palette.ambientDark.last, 0.25)!;
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [top, Brand.gallery, bottom],
            stops: const [0, 0.55, 1],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ),
    );
  }
}

/// Balanced section header (phase 11): clear Markazi title at a
/// moderate size, quiet mint count, comfortable air. Arabic keeps
/// natural letter joining — no letter-spacing.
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
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: StretchyTitle(
              text: title,
              alignment: Alignment.centerRight,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 32,
                fontWeight: FontWeight.w600,
                height: 1.35,
                color: Brand.textInk,
              ),
            ),
          ),
          if (count != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                count!,
                style: const TextStyle(
                  fontFamily: BrandFonts.ui,
                  color: Brand.linkBlue,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
            ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
