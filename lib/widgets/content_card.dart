import 'package:flutter/material.dart';

import '../theme/brand.dart';

/// A tappable list card used for questions and journeys.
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

  /// Optional quiet progress in [0, 1], shown as a thin gold line.
  final double? progress;

  /// Optional small action (e.g. favourite star) before the chevron.
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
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
        title: Text(
          title,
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
                        child: LinearProgressIndicator(
                          value: progress!.clamp(0, 1),
                          minHeight: 3,
                          color: Brand.gold,
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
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
        onTap: onTap,
      ),
    );
  }
}
