import 'package:flutter/material.dart';

import '../theme/brand.dart';
import 'stretchy_title.dart';

/// Gallery backdrop (phase 10, Refero system): the browsing canvas is
/// flat white with a calm #f5f5f7 band — no mesh, no gradient, no
/// motion. Colour enters only through the framed night scenes.
/// The old class name/API is kept so call sites stay stable; [dark]
/// and [intensity] are accepted and ignored.
class MeshBackdrop extends StatelessWidget {
  const MeshBackdrop({super.key, this.dark = true, this.intensity = 1});

  final bool dark;
  final double intensity;

  @override
  Widget build(BuildContext context) {
    return const RepaintBoundary(
      child: ColoredBox(
        color: Brand.gallery,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: 0.42,
            widthFactor: 1,
            child: ColoredBox(color: Brand.band),
          ),
        ),
      ),
    );
  }
}

/// Editorial section header (phase 10): huge tight Markazi title in
/// near-black, quiet count in link blue, generous air around it.
/// Arabic keeps natural letter joining — no letter-spacing, which
/// would disconnect the script; tightness comes from size/leading.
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
      padding: const EdgeInsets.only(top: 10, bottom: 4),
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
                height: 1.3,
                color: Brand.textInk,
              ),
            ),
          ),
          if (count != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                count!,
                style: const TextStyle(
                  fontFamily: BrandFonts.ui,
                  color: Brand.linkBlue,
                  fontWeight: FontWeight.w600,
                  fontSize: 17,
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
