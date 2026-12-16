import 'package:flutter/material.dart';

import '../models/content.dart';
import '../theme/brand.dart';
import '../widgets/animated_visual.dart';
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
    final ui = content.ui;
    final featured = content.questions.take(4).toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            color: Brand.nightDeep,
            border: Border.all(color: Brand.gold.withAlpha(120)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(
              children: [
                // Dark luminous night-sea header, same spirit as the
                // lesson scenes: moon glow, stars, layered moving waves.
                const Positioned.fill(
                  child: AnimatedVisual(
                    variant: 'waves',
                    backdrop: 'sea',
                    fill: true,
                  ),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0x59030D18), Colors.transparent],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const BrandMark(size: 54),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ui.appName,
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                    color: Brand.cream,
                                    fontWeight: FontWeight.w800,
                                    height: 1.4,
                                  ),
                                ),
                                Text(
                                  ui.tagline,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: Brand.goldLight,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        ui.welcomeTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Brand.cream,
                          fontWeight: FontWeight.w700,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ui.welcomeBody,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: Brand.cream,
                          height: 1.9,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
            color: Brand.gold,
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
