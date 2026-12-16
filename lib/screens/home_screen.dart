import 'package:flutter/material.dart';

import '../models/content.dart';
import '../widgets/content_card.dart';
import 'detail_screen.dart';
import 'lesson_player_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.content,
    required this.onOpenLearnMore,
  });

  final AppContent content;
  final VoidCallback onOpenLearnMore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ui = content.ui;
    final featured = content.questions.take(4).toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [scheme.primary, scheme.tertiary],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ui.appName,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: scheme.onPrimary,
                  fontWeight: FontWeight.w800,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ui.tagline,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.onPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                ui.welcomeTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: scheme.onPrimary,
                  fontWeight: FontWeight.w700,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                ui.welcomeBody,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onPrimary,
                  height: 1.9,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        _SectionTitle(title: ui.startFromQuestion),
        const SizedBox(height: 12),
        for (final question in featured) ...[
          ContentCard(
            title: question.title,
            subtitle: question.shortAnswer,
            onTap: () => _openQuestion(context, question),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 18),
        _SectionTitle(title: ui.shortJourneys),
        const SizedBox(height: 12),
        for (final journey in content.journeys) ...[
          ContentCard(
            title: journey.title,
            subtitle:
                '${journey.subtitle}\n${journey.minutes} ${ui.minutesRead}',
            icon: Icons.route_outlined,
            onTap: () => _openJourney(context, journey),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 18),
        ContentCard(
          title: content.learnMore.title,
          subtitle: ui.languagesNote,
          icon: Icons.explore_outlined,
          onTap: onOpenLearnMore,
        ),
      ],
    );
  }

  void _openQuestion(BuildContext context, Question question) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuestionDetailScreen(
          question: question,
          sourcesLabel: content.ui.sources,
        ),
      ),
    );
  }

  void _openJourney(BuildContext context, Journey journey) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonPlayerScreen(journey: journey, ui: content.ui),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
