import 'package:flutter/material.dart';

import '../models/content.dart';
import '../widgets/animated_visual.dart';
import '../widgets/verse_card.dart';

/// Full answer page for one question.
class QuestionDetailScreen extends StatelessWidget {
  const QuestionDetailScreen({
    super.key,
    required this.question,
    required this.sourcesLabel,
  });

  final Question question;
  final String sourcesLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(question.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          AnimatedVisual(
            variant: question.visual,
            backdrop: switch (question.visual) {
              'moon' || 'star' => 'sky',
              'sun' || 'hands' || 'heart' => 'oasis',
              'book' => 'underwater',
              _ => 'sea',
            },
            height: 180,
          ),
          const SizedBox(height: 20),
          Text(
            question.shortAnswer,
            style: theme.textTheme.titleMedium?.copyWith(
              height: 1.8,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          for (final paragraph in question.body) ...[
            Text(
              paragraph,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.9),
            ),
            const SizedBox(height: 14),
          ],
          for (final verse in question.verses) ...[
            VerseCard(verse: verse, sourcesLabel: sourcesLabel),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
