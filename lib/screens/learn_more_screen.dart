import 'package:flutter/material.dart';

import '../models/content.dart';
import '../theme/brand.dart';
import '../widgets/glass.dart';
import '../widgets/animated_visual.dart';
import '../widgets/mesh_backdrop.dart';
import '../widgets/motion.dart';

/// Learn more (phase 10 gallery): framed night scene, flat white
/// numbered steps with link-blue numerals, band note card.
class LearnMoreScreen extends StatelessWidget {
  const LearnMoreScreen({super.key, required this.content});

  final AppContent content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final learnMore = content.learnMore;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 36, 20, 140),
      children: [
        ModernHeader(title: learnMore.title),
        const SizedBox(height: 22),
        FadeSlideIn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(Brand.cardRadius),
                child: const SizedBox(
                  height: 300,
                  width: double.infinity,
                  child: AnimatedVisual(
                    variant: 'star',
                    backdrop: 'sky',
                    fill: true,
                  ),
                ),
              ),
              const SizedBox(height: 36),
              const BrandMark(size: 64),
              const SizedBox(height: 20),
              for (var i = 0; i < learnMore.body.length; i++) ...[
                Text(
                  learnMore.body[i],
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Brand.textInk,
                    height: 1.85,
                  ),
                ),
                if (i < learnMore.body.length - 1)
                  const SizedBox(height: 16),
              ],
            ],
          ),
        ),
        const SizedBox(height: 56),
        for (var i = 0; i < learnMore.suggestions.length; i++) ...[
          FadeSlideIn(
            index: i + 1,
            child: GlassSurface(
                radius: Brand.cardRadius,
                padding: const EdgeInsets.all(24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Brand.band,
                      ),
                      child: Center(
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            fontFamily: BrandFonts.ui,
                            color: Brand.linkBlue,
                            fontWeight: FontWeight.w600,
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
          const SizedBox(height: Brand.itemGap),
        ],
        if (learnMore.note.isNotEmpty) ...[
          const SizedBox(height: 8),
          GlassSurface(
            radius: Brand.cardRadius,
            tint: Brand.band,
            borderColor: Brand.band,
            padding: const EdgeInsets.all(24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline,
                    color: Brand.linkBlue, size: 26),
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
                  color: Brand.linkBlue, size: 24),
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
