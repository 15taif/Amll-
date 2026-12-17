import 'package:flutter/material.dart';

import '../theme/brand.dart';
import 'stretchy_title.dart';

/// Apple gallery backdrop (phase 12): flat white canvas with a
/// whisper of #F5F5F7 toward the bottom so the floating liquid
/// glass has something to refract. Appearance dawn→night never
/// tints the gallery — it lives in the framed scenes and glass.
/// The old class name/API is kept so call sites stay stable.
class MeshBackdrop extends StatelessWidget {
  const MeshBackdrop({super.key, this.dark = false, this.intensity = 1});

  final bool dark;
  final double intensity;

  @override
  Widget build(BuildContext context) {
    return const RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Brand.gallery, Brand.gallery, Brand.band],
            stops: [0, 0.62, 1],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ),
    );
  }
}

/// Apple section header (phase 12): big quiet Markazi title,
/// small blue count, generous air. Arabic keeps natural letter
/// joining — no letter-spacing.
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
                fontSize: 40,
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
                  color: Brand.primaryBlue,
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
