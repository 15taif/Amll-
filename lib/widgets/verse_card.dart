import 'package:flutter/material.dart';

import '../models/content.dart';
import '../theme/brand.dart';

/// Displays a Qur'anic verse with its surah/ayah reference.
class VerseCard extends StatelessWidget {
  const VerseCard({super.key, required this.verse, required this.sourcesLabel});

  final Verse verse;
  final String sourcesLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      elevation: 0,
      color: scheme.primaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Brand.gold.withAlpha(140)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.menu_book_outlined, size: 18, color: scheme.primary),
                const SizedBox(width: 8),
                Text(
                  sourcesLabel,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '﴿${verse.text}﴾',
              style: theme.textTheme.titleMedium?.copyWith(
                fontFamily: BrandFonts.verse,
                fontSize: 20,
                height: 2.0,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              verse.reference,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
