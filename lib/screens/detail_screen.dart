import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/content.dart';
import '../services/progress_service.dart';
import '../theme/brand.dart';
import '../widgets/animated_visual.dart';
import '../widgets/glass.dart';
import '../widgets/motion.dart';
import '../widgets/verse_card.dart';

/// Full answer page for one question.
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withAlpha(
                        theme.brightness == Brightness.dark ? 26 : 120),
                    Colors.white.withAlpha(
                        theme.brightness == Brightness.dark ? 12 : 70),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                border: Border(
                  bottom: BorderSide(
                    color: Brand.goldLight.withAlpha(90),
                    width: 0.9,
                  ),
                ),
              ),
            ),
          ),
        ),
        title: Text(question.title),
        actions: [
          ValueListenableBuilder<int>(
            valueListenable: ProgressService.instance.revision,
            builder: (context, _, __) {
              final favourite =
                  ProgressService.instance.isFavourite(question.id);
              return IconButton(
                icon: Icon(
                  favourite ? Icons.star : Icons.star_outline,
                  color: Brand.goldDark,
                ),
                tooltip: favourite ? unfavouriteLabel : favouriteLabel,
                onPressed: () =>
                    ProgressService.instance.toggleFavourite(question.id),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          FadeSlideIn(
            child: AnimatedVisual(
            variant: question.visual,
            backdrop: switch (question.visual) {
              'moon' || 'star' => 'sky',
              'sun' || 'hands' || 'heart' => 'oasis',
              'book' => 'underwater',
              _ => 'sea',
            },
              height: 180,
            ),
          ),
          const SizedBox(height: 20),
          GlassSurface(
            radius: 26,
            tint: Brand.teal,
            padding: const EdgeInsets.all(18),
            child: Text(
              question.shortAnswer,
              style: theme.textTheme.titleMedium?.copyWith(
                height: 1.8,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < question.body.length; i++) ...[
            FadeSlideIn(
              index: i + 1,
              child: Text(
                question.body[i],
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.9),
              ),
            ),
            const SizedBox(height: 14),
          ],
          for (var i = 0; i < question.verses.length; i++) ...[
            FadeSlideIn(
              index: i + 2,
              child: VerseCard(
                verse: question.verses[i],
                sourcesLabel: sourcesLabel,
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
