import 'package:flutter/material.dart';

import '../theme/brand.dart';
import 'glass.dart';
import 'stretchy_title.dart';

/// A tappable frosted-glass list card for questions and journeys.
/// Layered translucency instead of real blur (many cards on screen),
/// soft luminous edge, gentle press compression, stretchy title.
class ContentCard extends StatelessWidget {
  const ContentCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.icon = Icons.help_outline,
    this.progress,
    this.trailingAction,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final IconData icon;

  /// Optional quiet progress in [0, 1], shown as a glowing glass line.
  final double? progress;

  /// Optional small action (e.g. favourite star) before the chevron.
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    // Local copies so null checks promote (no redundant `!` needed).
    final progress = this.progress;
    final trailingAction = this.trailingAction;
    // The card title stretches elastically while pressed (Marco's
    // request); navigation waits a beat so the stretch is visible,
    // unless reduced motion is on.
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
        radius: 28,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassSurface(
                radius: 22,
                tint: Brand.teal,
                shadow: false,
                child: SizedBox(
                  width: 46,
                  height: 46,
                  child: Icon(
                    icon,
                    size: 21,
                    color: dark ? Brand.goldLight : Brand.tealDark,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stretchy on press; the surrounding pressable owns
                    // the tap (and its short delay), so no onTap here.
                    StretchyTitle(
                      text: title,
                      alignment: Alignment.centerRight,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.65,
                          color: theme.colorScheme.onSurface.withAlpha(215),
                        ),
                      ),
                    ],
                    if (progress != null) ...[
                      const SizedBox(height: 10),
                      GlassProgressBar(value: progress.clamp(0, 1)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              if (trailingAction != null) trailingAction,
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Icon(
                  Icons.chevron_right,
                  color: dark ? Brand.goldLight : Brand.goldDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
