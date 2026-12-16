import 'package:flutter/material.dart';

import '../models/content.dart';
import '../widgets/motion.dart';
import '../widgets/stretchy_title.dart';

class LearnMoreScreen extends StatelessWidget {
  const LearnMoreScreen({super.key, required this.content});

  final AppContent content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final learnMore = content.learnMore;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        StretchyTitle(
          text: learnMore.title,
          alignment: Alignment.centerRight,
          style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.6,
              ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < learnMore.body.length; i++) ...[
          FadeSlideIn(
            index: i,
            child: Text(
              learnMore.body[i],
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.9),
            ),
          ),
          const SizedBox(height: 14),
        ],
        const SizedBox(height: 6),
        for (var i = 0; i < learnMore.suggestions.length; i++) ...[
          FadeSlideIn(
            index: i + 1,
            child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.check_circle_outline,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  learnMore.suggestions[i],
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.9),
                ),
              ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (learnMore.note.isNotEmpty) ...[
          const SizedBox(height: 10),
          Card(
            elevation: 0,
            color: theme.colorScheme.secondaryContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                learnMore.note,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.9),
              ),
            ),
          ),
        ],
        if (content.ui.languagesNote.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.language_outlined,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 10),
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
