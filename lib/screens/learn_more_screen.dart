import 'package:flutter/material.dart';

import '../models/content.dart';
import '../theme/brand.dart';
import '../widgets/glass.dart';
import '../widgets/mesh_backdrop.dart';
import '../widgets/motion.dart';

/// Learn more (phase 9): mesh hero, numbered gradient steps.
class LearnMoreScreen extends StatelessWidget {
  const LearnMoreScreen({super.key, required this.content});

  final AppContent content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final learnMore = content.learnMore;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 140),
      children: [
        ModernHeader(title: learnMore.title),
        const SizedBox(height: 22),
        FadeSlideIn(
          child: ClipRRect(
            borderRadius: Brand.organicRadius(big: 44),
            child: Stack(
              children: [
                const Positioned.fill(child: MeshBackdrop(dark: true)),
                Padding(
                  padding: const EdgeInsets.all(26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const BrandMark(size: 64),
                      const SizedBox(height: 18),
                      for (var i = 0; i < learnMore.body.length; i++) ...[
                        Text(
                          learnMore.body[i],
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: Brand.cream,
                            height: 1.95,
                          ),
                        ),
                        if (i < learnMore.body.length - 1)
                          const SizedBox(height: 14),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 26),
        for (var i = 0; i < learnMore.suggestions.length; i++) ...[
          FadeSlideIn(
            index: i + 1,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                end: i.isEven ? 0 : 26,
                start: i.isEven ? 26 : 0,
              ),
              child: GlassSurface(
                radius: 36,
                tint: Brand.tileGradient(i).$1,
                borderColor: Brand.tileGradient(i).$1.withAlpha(110),
                padding: const EdgeInsets.all(20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius:
                            Brand.organicRadius(big: 20, flip: i.isOdd),
                        gradient: LinearGradient(
                          colors: [
                            Brand.tileGradient(i).$1,
                            Brand.tileGradient(i).$2,
                          ],
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            fontFamily: BrandFonts.ui,
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        learnMore.suggestions[i],
                        style:
                            theme.textTheme.bodyLarge?.copyWith(height: 1.9),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (learnMore.note.isNotEmpty) ...[
          const SizedBox(height: 8),
          GlassSurface(
            radius: 36,
            tint: Brand.gold,
            borderColor: Brand.goldLight.withAlpha(140),
            padding: const EdgeInsets.all(22),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline,
                    color: Brand.goldDark, size: 26),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    learnMore.note,
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.9),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (content.ui.languagesNote.isNotEmpty) ...[
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.language_outlined,
                  color: theme.colorScheme.primary, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  content.ui.languagesNote,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.9),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
