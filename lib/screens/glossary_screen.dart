import 'package:flutter/material.dart';

import '../models/content.dart';
import '../widgets/motion.dart';
import '../widgets/stretchy_title.dart';

class GlossaryScreen extends StatelessWidget {
  const GlossaryScreen({super.key, required this.content});

  final AppContent content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        StretchyTitle(
          text: content.ui.navGlossary,
          alignment: Alignment.centerRight,
          style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < content.glossary.length; i++) ...[
          FadeSlideIn(
            index: i,
            child: Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        content.glossary[i].term,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        content.glossary[i].transliteration,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    content.glossary[i].definition,
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.9),
                  ),
                ],
              ),
            ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
