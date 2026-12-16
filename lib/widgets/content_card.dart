import 'package:flutter/material.dart';

import '../theme/brand.dart';
import 'glass.dart';
import 'stretchy_title.dart';

/// Modern content card (phase 9): organic corners, a saturated
/// accent blob behind the icon, huge title, and a floating arrow
/// orb in the thumb corner instead of a plain chevron row.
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
    final dark = theme.brightness == Brightness.dark;
    final progress = this.progress;
    final trailingAction = this.trailingAction;
    final accent = this.accent ?? Brand.aurora;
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
        radius: 36,
        tint: accent,
        borderColor: accent.withAlpha(dark ? 110 : 90),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      borderRadius: Brand.organicRadius(big: 24, flip: flip),
                      gradient: LinearGradient(
                        colors: [accent, Color.lerp(accent, Brand.violet, 0.45)!],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withAlpha(110),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                          spreadRadius: -6,
                        ),
                      ],
                    ),
                    child: Icon(icon, size: 25, color: Colors.white),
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
                  fontSize: 25,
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
                    color: theme.colorScheme.onSurface.withAlpha(205),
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
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withAlpha(dark ? 60 : 44),
                      border: Border.all(color: accent.withAlpha(150)),
                    ),
                    child: Icon(
                      Icons.arrow_back,
                      size: 19,
                      color: dark ? Brand.cream : Brand.tealDark,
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
