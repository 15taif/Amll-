import 'package:flutter/material.dart';

import '../models/content.dart';
import '../theme/brand.dart';
import 'glass.dart';

/// Displays a Qur'anic verse with its surah/ayah reference, on a
/// gold-tinted frosted glass panel.
class VerseCard extends StatelessWidget {
  const VerseCard({super.key, required this.verse, required this.sourcesLabel});

  final Verse verse;
  final String sourcesLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return GlassSurface(
      radius: 38,
      tint: Brand.gold,
      borderColor: Brand.goldLight.withAlpha(150),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.menu_book_outlined,
                size: 18,
                color: dark ? Brand.goldLight : Brand.goldDark,
              ),
              const SizedBox(width: 8),
              Text(
                sourcesLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: dark ? Brand.goldLight : Brand.goldDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '﴿${verse.text}﴾',
            style: theme.textTheme.titleMedium?.copyWith(
              fontFamily: BrandFonts.verse,
              fontSize: 24,
              height: 2.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            verse.reference,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha(190),
            ),
          ),
        ],
      ),
    );
  }
}
