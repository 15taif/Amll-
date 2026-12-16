import 'package:flutter/material.dart';

import '../models/content.dart';
import '../services/progress_service.dart';
import '../theme/brand.dart';
import '../widgets/animated_visual.dart';
import '../widgets/glass.dart';
import '../widgets/motion.dart';
import '../widgets/stretchy_title.dart';
import '../widgets/verse_card.dart';

/// Question detail (phase 9): no app bar — an immersive visual hero
/// with floating glass back/favourite orbs, the huge question over
/// it, and the answer sheet overlapping the hero's lower edge.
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
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          SizedBox(
            height: 380,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedVisual(
                  variant: question.visual,
                  backdrop: switch (question.visual) {
                    'moon' || 'star' => 'sky',
                    'sun' || 'hands' || 'heart' => 'oasis',
                    'book' => 'underwater',
                    _ => 'sea',
                  },
                  fill: true,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0x5904101E),
                        Colors.transparent,
                        Color(0xCC04101E),
                      ],
                      stops: [0, 0.4, 1],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 54),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            GlassIconButton(
                              icon: Icons.arrow_back,
                              tooltip: MaterialLocalizations.of(context)
                                  .backButtonTooltip,
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                            const Spacer(),
                            ValueListenableBuilder<int>(
                              valueListenable:
                                  ProgressService.instance.revision,
                              builder: (context, _, __) {
                                final favourite = ProgressService.instance
                                    .isFavourite(question.id);
                                return GlassIconButton(
                                  icon: favourite
                                      ? Icons.star
                                      : Icons.star_outline,
                                  tooltip: favourite
                                      ? unfavouriteLabel
                                      : favouriteLabel,
                                  active: favourite,
                                  onPressed: () => ProgressService.instance
                                      .toggleFavourite(question.id),
                                );
                              },
                            ),
                          ],
                        ),
                        const Spacer(),
                        StretchyTitle(
                          text: question.title,
                          alignment: Alignment.centerRight,
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontSize: 40,
                            color: Brand.cream,
                            fontWeight: FontWeight.w700,
                            height: 1.45,
                            shadows: const [
                              Shadow(color: Color(0x99000000), blurRadius: 16),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -36),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FadeSlideIn(
                    child: GlassSurface(
                      radius: 38,
                      blur: true,
                      tint: Brand.aurora,
                      borderColor: Brand.aurora.withAlpha(150),
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        question.shortAnswer,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 24,
                          height: 1.85,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  for (var i = 0; i < question.body.length; i++) ...[
                    FadeSlideIn(
                      index: i + 1,
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                          end: i.isEven ? 0 : 24,
                          start: i.isEven ? 24 : 0,
                        ),
                        child: Text(
                          question.body[i],
                          style:
                              theme.textTheme.bodyLarge?.copyWith(height: 2.0),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                  for (var i = 0; i < question.verses.length; i++) ...[
                    FadeSlideIn(
                      index: i + 2,
                      child: VerseCard(
                        verse: question.verses[i],
                        sourcesLabel: sourcesLabel,
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
