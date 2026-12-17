import 'package:flutter/material.dart';

import '../models/content.dart';
import '../services/progress_service.dart';
import '../theme/brand.dart';
import '../widgets/animated_visual.dart';
import '../widgets/glass.dart';
import '../widgets/motion.dart';
import '../widgets/stretchy_title.dart';
import '../widgets/verse_card.dart';

/// Question detail (phase 12, Apple): huge quiet question on
/// white, framed nature scene, liquid-glass back/favourite,
/// band answer card.
class QuestionDetailScreen extends StatelessWidget {
  const QuestionDetailScreen({
    super.key,
    required this.question,
    required this.sourcesLabel,
    this.favouriteLabel = '',
    this.unfavouriteLabel = '',
  });

  final Question question;
  final String sourcesLabel;
  final String favouriteLabel;
  final String unfavouriteLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Brand.gallery,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 48),
          children: [
            Row(
              children: [
                GlassIconButton(
                  icon: Icons.arrow_back,
                  tooltip:
                      MaterialLocalizations.of(context).backButtonTooltip,
                  tone: GlassTone.auto,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const Spacer(),
                ValueListenableBuilder<int>(
                  valueListenable: ProgressService.instance.revision,
                  builder: (context, _, __) {
                    final favourite =
                        ProgressService.instance.isFavourite(question.id);
                    return GlassIconButton(
                      icon: favourite ? Icons.star : Icons.star_outline,
                      tooltip:
                          favourite ? unfavouriteLabel : favouriteLabel,
                      active: favourite,
                      tone: GlassTone.auto,
                      onPressed: () => ProgressService.instance
                          .toggleFavourite(question.id),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 26),
            StretchyTitle(
              text: question.title,
              alignment: Alignment.centerRight,
              style: theme.textTheme.displaySmall?.copyWith(
                fontSize: 40,
                color: Brand.textInk,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 28),
            ClipRRect(
              borderRadius: BorderRadius.circular(Brand.cardRadius),
              child: SizedBox(
                height: 320,
                width: double.infinity,
                child: AnimatedVisual(
                  variant: question.visual,
                  backdrop: switch (question.visual) {
                    'moon' || 'star' => 'sky',
                    'sun' || 'hands' || 'heart' => 'oasis',
                    'book' => 'underwater',
                    _ => 'sea',
                  },
                  fill: true,
                  showLightThread: true,
                ),
              ),
            ),
            const SizedBox(height: 28),
            FadeSlideIn(
              child: GlassSurface(
                radius: Brand.cardRadius,
                padding: const EdgeInsets.all(22),
                child: Text(
                  question.shortAnswer,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 24,
                    height: 1.75,
                    fontWeight: FontWeight.w600,
                    color: Brand.textInk,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 26),
            for (var i = 0; i < question.body.length; i++) ...[
              FadeSlideIn(
                index: i + 1,
                child: Text(
                  question.body[i],
                  style: theme.textTheme.bodyLarge?.copyWith(
                    height: 1.9,
                    color: Brand.textInk,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            for (var i = 0; i < question.verses.length; i++) ...[
              FadeSlideIn(
                index: i + 2,
                child: VerseCard(
                  verse: question.verses[i],
                  sourcesLabel: sourcesLabel,
                ),
              ),
              const SizedBox(height: Brand.itemGap),
            ],
          ],
        ),
      ),
    );
  }
}
