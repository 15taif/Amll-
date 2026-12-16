import 'package:flutter/material.dart';

import '../theme/brand.dart';
import 'glass.dart';
import 'stretchy_title.dart';

/// Gallery content card (phase 10): flat white, 28px corners, no
/// shadow or gradient; quiet band icon disc in link blue and a
/// text-blue arrow in the thumb corner.
class ContentCard extends StatelessWidget {
  const ContentCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.icon = Icons.help_outline,
    this.progress,
    this.trailingAction,
    this.accent,
    this.flip = false,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final IconData icon;
  final double? progress;
  final Widget? trailingAction;

  /// Accent colour for the icon blob and arrow orb.
  final Color? accent;

  /// Mirror the organic corners for alternating rows.
  final bool flip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = this.progress;
    final trailingAction = this.trailingAction;
    final accent = Brand.linkBlue;
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    void open() {
      if (reducedMotion) {
        onTap();
      } else {
        Future<void>.delayed(const Duration(milliseconds: 170), onTap);
      }
    }

    return GlassPressable(
      onTap: open,
      semanticLabel: title,
      child: GlassSurface(
        radius: Brand.cardRadius,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Brand.band,
                    ),
                    child: Icon(icon, size: 25, color: accent),
                  ),
                  const Spacer(),
                  if (trailingAction != null) trailingAction,
                ],
              ),
              const SizedBox(height: 14),
              StretchyTitle(
                text: title,
                alignment: Alignment.centerRight,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                  height: 1.45,
                ),
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.7,
                    color: Brand.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: progress != null
                        ? GlassProgressBar(value: progress.clamp(0, 1))
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(width: 14),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Brand.band,
                    ),
                    child: Icon(
                      Icons.arrow_back,
                      size: 19,
                      color: Brand.linkBlue,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
