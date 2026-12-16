import 'package:flutter/material.dart';

import '../theme/brand.dart';
import 'stretchy_title.dart';

/// A tappable list card used for questions and journeys.
class ContentCard extends StatefulWidget {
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

  /// Optional quiet progress in [0, 1], shown as a thin gold line.
  final double? progress;

  /// Optional small action (e.g. favourite star) before the chevron.
  final Widget? trailingAction;

  @override
  State<ContentCard> createState() => _ContentCardState();
}

class _ContentCardState extends State<ContentCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = widget.title;
    final subtitle = widget.subtitle;
    final onTap = widget.onTap;
    final icon = widget.icon;
    final progress = widget.progress;
    final trailingAction = widget.trailingAction;
    // The card title stretches elastically while pressed (Marco's
    // request); navigation waits a beat so the stretch is visible,
    // unless reduced motion is on. Tapping anywhere else on the card
    // opens it the same way.
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    void open() {
      if (reducedMotion) {
        onTap();
      } else {
        Future<void>.delayed(const Duration(milliseconds: 170), onTap);
      }
    }

    // Gentle press compression (phase 5), paint-time only.
    return AnimatedScale(
      scale: _pressed && !reducedMotion ? 0.978 : 1,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      child: Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: open,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.primaryContainer,
              border: Border.all(color: Brand.gold.withAlpha(160), width: 1.4),
            ),
            child: Icon(
              icon,
              size: 21,
              color: theme.colorScheme.onPrimaryContainer,
            ),
        ),
        // Stretchy on press; the surrounding InkWell owns the tap
        // (and its short delay), so no onTap here.
        title: StretchyTitle(
          text: title,
          alignment: Alignment.centerRight,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            height: 1.5,
          ),
        ),
        subtitle: subtitle.isEmpty && progress == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style:
                            theme.textTheme.bodyMedium?.copyWith(height: 1.6),
                      ),
                    if (progress != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(end: progress!.clamp(0, 1)),
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) =>
                              LinearProgressIndicator(
                            value: value,
                          minHeight: 3,
                          color: Brand.gold,
                            backgroundColor:
                                theme.colorScheme.surfaceContainerHighest,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
        // In RTL this chevron points to the left (forward direction).
        trailing: trailingAction == null
            ? const Icon(Icons.chevron_right, color: Brand.goldDark)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  trailingAction!,
                  const Icon(Icons.chevron_right, color: Brand.goldDark),
                ],
              ),
        ),
      ),
      ),
    );
  }
}
