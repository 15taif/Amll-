import 'package:flutter/material.dart';

import '../models/content.dart';
import '../services/progress_service.dart';
import '../theme/brand.dart';
import '../widgets/animated_visual.dart';
import '../widgets/content_card.dart';
import '../widgets/glass.dart';
import '../widgets/gold_button.dart';
import '../widgets/motion.dart';
import '../widgets/stretchy_title.dart';
import 'appearance_screen.dart';
import 'detail_screen.dart';
import 'lesson_player_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.content,
    required this.onOpenAdhkar,
    required this.onOpenLearnMore,
  });

  final AppContent content;
  final VoidCallback onOpenAdhkar;
  final VoidCallback onOpenLearnMore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ui = content.ui;
    final featured = content.questions.take(4).toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 128),
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34),
            color: Brand.nightDeep,
            border: Border.all(color: Colors.white.withAlpha(96), width: 1.1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(34),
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
                                StretchyTitle(
                                  text: ui.appName,
                                  alignment: Alignment.centerRight,
                                  stretch: 1.1,
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                    color: Brand.cream,
                                    fontWeight: FontWeight.w700,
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
                      StretchyTitle(
                        text: ui.welcomeTitle,
                        alignment: Alignment.centerRight,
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
        ValueListenableBuilder<int>(
          valueListenable: ProgressService.instance.revision,
          builder: (context, _, __) => _continueCard(context),
        ),
        const SizedBox(height: 28),
        _SectionTitle(title: ui.startFromQuestion),
        const SizedBox(height: 12),
        for (var i = 0; i < featured.length; i++) ...[
          FadeSlideIn(
            index: i,
            child: ContentCard(
              title: featured[i].title,
              subtitle: featured[i].shortAnswer,
              onTap: () => _openQuestion(context, featured[i]),
            ),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 18),
        _SectionTitle(title: ui.shortJourneys),
        const SizedBox(height: 12),
        ValueListenableBuilder<int>(
          valueListenable: ProgressService.instance.revision,
          builder: (context, _, __) => Column(
            children: [
              for (var i = 0; i < content.journeys.length; i++) ...[
                FadeSlideIn(
                  index: i,
                  child: ContentCard(
                    title: content.journeys[i].title,
                    subtitle: _journeySubtitle(content.journeys[i]),
                    icon: Icons.route_outlined,
                    progress: _journeyProgress(content.journeys[i]),
                    onTap: () => _openJourney(context, content.journeys[i]),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        ValueListenableBuilder<int>(
          valueListenable: ProgressService.instance.revision,
          builder: (context, _, __) {
            final today = ProgressService.instance.dhikrTotalToday;
            return ContentCard(
              title: ui.adhkarTitle,
              subtitle: today > 0
                  ? '${ui.adhkarSubtitle}\n${ui.todayCount}: $today'
                  : ui.adhkarSubtitle,
              icon: Icons.blur_circular_outlined,
              onTap: onOpenAdhkar,
            );
          },
        ),
        const SizedBox(height: 10),
        ContentCard(
          title: ui.appearanceTitle,
          subtitle: ui.appearanceSubtitle,
          icon: Icons.wb_twilight_outlined,
          onTap: () => Navigator.of(context).push(
            SmoothPageRoute<void>(
              builder: (_) => AppearanceScreen(ui: ui),
            ),
          ),
        ),
        const SizedBox(height: 10),
        ContentCard(
          title: content.learnMore.title,
          subtitle: ui.languagesNote,
          icon: Icons.explore_outlined,
          onTap: onOpenLearnMore,
        ),
      ],
    );
  }

  String _journeySubtitle(Journey journey) {
    final ui = content.ui;
    final progress = ProgressService.instance;
    final base = '${journey.subtitle}\n${journey.minutes} ${ui.minutesRead}';
    if (progress.isJourneyCompleted(journey.id)) {
      return '$base • ${ui.completedLabel}';
    }
    final furthest = progress.furthestScene(journey.id);
    if (furthest > 0) {
      return '$base • ${ui.yourProgress}: ${ui.sceneOf} '
          '${furthest + 1} / ${journey.scenes.length}';
    }
    return base;
  }

  double? _journeyProgress(Journey journey) {
    final progress = ProgressService.instance;
    if (journey.scenes.isEmpty) return null;
    if (progress.isJourneyCompleted(journey.id)) return 1;
    final furthest = progress.furthestScene(journey.id);
    if (furthest < 0) return null;
    return ((furthest + 1) / journey.scenes.length).clamp(0, 1);
  }

  /// Quiet «continue where you left off» card, only when saved progress
  /// points at an unfinished journey.
  Widget _continueCard(BuildContext context) {
    final progress = ProgressService.instance;
    if (!progress.hasContinue) return const SizedBox.shrink();
    Journey? journey;
    for (final candidate in content.journeys) {
      if (candidate.id == progress.lastJourneyId) journey = candidate;
    }
    if (journey == null || journey.scenes.isEmpty) {
      return const SizedBox.shrink();
    }
    final continueJourney = journey;
    final sceneIndex =
        progress.lastSceneIndex.clamp(0, continueJourney.scenes.length - 1);
    final ui = content.ui;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: GlassSurface(
          radius: 28,
          blur: true,
          tone: GlassTone.dark,
          tint: Brand.teal,
          borderColor: Brand.goldLight.withAlpha(130),
          padding: const EdgeInsets.all(18),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
              children: [
                const Icon(Icons.play_circle_outline,
                    color: Brand.goldLight, size: 30),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ui.continueJourney,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Brand.cream,
                          fontWeight: FontWeight.w800,
                          height: 1.5,
                        ),
                      ),
                      Text(
                        '${continueJourney.title} • ${ui.sceneOf} '
                        '${sceneIndex + 1} / ${continueJourney.scenes.length}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Brand.cream.withAlpha(190),
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                ],
                ),
                const SizedBox(height: 14),
                MetallicGoldButton(
                  label: ui.continueJourney,
                  icon: Icons.play_arrow,
                  expand: true,
                  onPressed: () => _openJourney(
                    context,
                    continueJourney,
                    initialIndex: sceneIndex,
                  ),
                ),
              ],
            ),
        ),
      );
  }

  void _openQuestion(BuildContext context, Question question) {
    Navigator.of(context).push(
      SmoothPageRoute<void>(
        builder: (_) => QuestionDetailScreen(
          question: question,
          sourcesLabel: content.ui.sources,
          favouriteLabel: content.ui.addFavourite,
          unfavouriteLabel: content.ui.removeFavourite,
        ),
      ),
    );
  }

  void _openJourney(
    BuildContext context,
    Journey journey, {
    int initialIndex = 0,
  }) {
    Navigator.of(context).push(
      SmoothPageRoute<void>(
        builder: (_) => LessonPlayerScreen(
          journey: journey,
          ui: content.ui,
          initialIndex: initialIndex,
        ),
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
        StretchyTitle(
          text: title,
          alignment: Alignment.centerRight,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
