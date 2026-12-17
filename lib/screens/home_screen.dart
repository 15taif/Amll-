import 'package:flutter/material.dart';

import '../models/content.dart';
import '../services/progress_service.dart';
import '../theme/brand.dart';
import '../widgets/animated_visual.dart';
import '../widgets/content_card.dart';
import '../widgets/glass.dart';
import '../widgets/gold_button.dart';
import '../widgets/mesh_backdrop.dart';
import '../widgets/motion.dart';
import '../widgets/stretchy_title.dart';
import 'appearance_screen.dart';
import 'detail_screen.dart';
import 'lesson_player_screen.dart';

/// Home (phase 12, Apple gallery, new order at Marco's request):
/// a large real-nature hero scene first with floating liquid-glass
/// controls, then the huge title and one blue primary action,
/// then the continue card, quick liquid capsules, horizontal
/// journey posters and featured questions — generous white air
/// between every step, one clear primary action.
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
    final ui = content.ui;
    final featured = content.questions.take(4).toList(growable: false);
    return ListView(
      padding: const EdgeInsets.only(bottom: 140),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _topBar(context),
              const SizedBox(height: 24),
              // 1) Big nature scene first, liquid-glass controls on it.
              _heroScene(context),
              const SizedBox(height: 40),
              // 2) Huge title + one blue primary action.
              _heroCopy(context),
            ],
          ),
        ),
        const SizedBox(height: 44),
        // 3) Continue where you left off.
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: ValueListenableBuilder<int>(
            valueListenable: ProgressService.instance.revision,
            builder: (context, _, __) => _continueCard(context),
          ),
        ),
        const SizedBox(height: 28),
        // 4) Quick liquid capsules.
        _quickCapsules(context),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 52, 20, 0),
          child: ModernHeader(
            title: ui.shortJourneys,
            count: '${content.journeys.length}',
          ),
        ),
        const SizedBox(height: 22),
        // 5) Journeys, horizontal posters.
        _journeyCarousel(context),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 52, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ModernHeader(
                title: ui.startFromQuestion,
                count: '${content.questions.length}',
              ),
              const SizedBox(height: 22),
              // 6) Featured questions.
              for (var i = 0; i < featured.length; i++) ...[
                FadeSlideIn(
                  index: i,
                  child: ContentCard(
                    title: featured[i].title,
                    subtitle: featured[i].shortAnswer,
                    onTap: () => _openQuestion(context, featured[i]),
                  ),
                ),
                const SizedBox(height: Brand.itemGap),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _topBar(BuildContext context) {
    final ui = content.ui;
    return Row(
      children: [
        const BrandMark(size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            ui.tagline,
            style: const TextStyle(
              fontFamily: BrandFonts.ui,
              fontSize: 17,
              fontWeight: FontWeight.w600,
              height: 1.45,
              color: Brand.textSecondary,
            ),
          ),
        ),
        GlassIconButton(
          icon: Icons.wb_twilight_outlined,
          tooltip: ui.appearanceTitle,
          tone: GlassTone.auto,
          onPressed: () => Navigator.of(context).push(
            SmoothPageRoute<void>(
              builder: (_) => AppearanceScreen(ui: ui),
            ),
          ),
        ),
      ],
    );
  }

  Widget _heroCopy(BuildContext context) {
    final theme = Theme.of(context);
    final ui = content.ui;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StretchyTitle(
          text: ui.appName,
          alignment: Alignment.centerRight,
          stretch: 1.08,
          style: theme.textTheme.displayLarge?.copyWith(
            fontSize: 64,
            fontWeight: FontWeight.w600,
            height: 1.12,
            color: Brand.textInk,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          ui.welcomeTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            height: 1.45,
            color: Brand.textInk,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          ui.welcomeBody,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: Brand.textSecondary,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 18,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            MetallicGoldButton(
              label: ui.navJourneys,
              icon: Icons.route,
              onPressed: () {
                if (content.journeys.isNotEmpty) {
                  _openJourney(context, content.journeys.first);
                }
              },
            ),
            TextButton.icon(
              onPressed: onOpenAdhkar,
              icon: const Icon(Icons.arrow_back, size: 18),
              label: Text(ui.navAdhkar),
              style: TextButton.styleFrom(
                foregroundColor: Brand.linkBlue,
                textStyle: const TextStyle(
                  fontFamily: BrandFonts.ui,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Large real-nature hero scene (28px frame) with liquid-glass
  /// controls floating in the thumb zone over it.
  Widget _heroScene(BuildContext context) {
    final ui = content.ui;
    return ClipRRect(
      borderRadius: BorderRadius.circular(Brand.cardRadius),
      child: SizedBox(
        height: 384,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const AnimatedVisual(
              variant: 'waves',
              backdrop: 'sea',
              fill: true,
              showLightThread: true,
              threadBottom: 82,
            ),
            PositionedDirectional(
              start: 20,
              bottom: 20,
              child: GlassPillButton(
                icon: Icons.blur_circular,
                label: ui.adhkarTitle,
                onPressed: onOpenAdhkar,
              ),
            ),
            PositionedDirectional(
              end: 20,
              bottom: 20,
              child: GlassIconButton(
                icon: Icons.wb_twilight_outlined,
                tooltip: ui.appearanceTitle,
                onPressed: () => Navigator.of(context).push(
                  SmoothPageRoute<void>(
                    builder: (_) => AppearanceScreen(ui: ui),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Quick entries as floating liquid-glass capsules over the
  /// white gallery — adhkar (with today's count), appearance and
  /// learn-more, in one swipeable row.
  Widget _quickCapsules(BuildContext context) {
    final ui = content.ui;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          ValueListenableBuilder<int>(
            valueListenable: ProgressService.instance.revision,
            builder: (context, _, __) {
              final today = ProgressService.instance.dhikrTotalToday;
              return GlassPillButton(
                icon: Icons.blur_circular,
                label: today > 0
                    ? '${ui.adhkarTitle} • $today'
                    : ui.adhkarTitle,
                tone: GlassTone.auto,
                onPressed: onOpenAdhkar,
              );
            },
          ),
          const SizedBox(width: 12),
          GlassPillButton(
            icon: Icons.wb_twilight_outlined,
            label: ui.appearanceTitle,
            tone: GlassTone.auto,
            onPressed: () => Navigator.of(context).push(
              SmoothPageRoute<void>(
                builder: (_) => AppearanceScreen(ui: ui),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GlassPillButton(
            icon: Icons.explore_outlined,
            label: content.learnMore.title,
            tone: GlassTone.auto,
            onPressed: onOpenLearnMore,
          ),
        ],
      ),
    );
  }

  Widget _journeyCarousel(BuildContext context) {
    return SizedBox(
      height: 332,
      child: ValueListenableBuilder<int>(
        valueListenable: ProgressService.instance.revision,
        builder: (context, _, __) => ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: content.journeys.length,
          separatorBuilder: (_, __) => const SizedBox(width: Brand.itemGap),
          itemBuilder: (context, i) {
            final journey = content.journeys[i];
            final theme = Theme.of(context);
            return FadeSlideIn(
              index: i,
              child: GlassPressable(
                onTap: () => _openJourney(context, journey),
                semanticLabel: journey.title,
                child: Container(
                  width: 264,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Brand.cardRadius),
                    color: Brand.gallery,
                    border: Border.all(color: Brand.hairline),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(Brand.cardRadius),
                        child: SizedBox(
                          height: 152,
                          width: double.infinity,
                          child: AnimatedVisual(
                            variant: journey.scenes.isEmpty
                                ? 'star'
                                : journey.scenes.first.visual,
                            backdrop: journeyBackdrop(journey.id),
                            fill: true,
                            showLightThread: true,
                            threadProgress: _journeyProgress(journey),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      StretchyTitle(
                        text: journey.title,
                        alignment: Alignment.centerRight,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                          color: Brand.textInk,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _journeySubtitle(journey),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Brand.textSecondary,
                          height: 1.6,
                        ),
                      ),
                      const Spacer(),
                      GlassProgressBar(value: _journeyProgress(journey) ?? 0),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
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

  Widget _continueCard(BuildContext context) {
    final progress = ProgressService.instance;
    final ui = content.ui;
    final theme = Theme.of(context);
    Journey? journey;
    if (progress.hasContinue) {
      for (final candidate in content.journeys) {
        if (candidate.id == progress.lastJourneyId) journey = candidate;
      }
    }
    journey ??= content.journeys.isEmpty ? null : content.journeys.first;
    if (journey == null || journey.scenes.isEmpty) {
      return const SizedBox.shrink();
    }
    final target = journey;
    final resuming = progress.hasContinue;
    final sceneIndex =
        progress.lastSceneIndex.clamp(0, target.scenes.length - 1);
    return GlassSurface(
      radius: Brand.cardRadius,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Brand.gallery,
                ),
                child: const Icon(Icons.play_arrow,
                    color: Brand.primaryBlue, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resuming ? ui.continueJourney : target.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                        color: Brand.textInk,
                      ),
                    ),
                    Text(
                      resuming
                          ? '${target.title} • ${ui.sceneOf} '
                              '${sceneIndex + 1} / ${target.scenes.length}'
                          : target.subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Brand.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          MetallicGoldButton(
            label: resuming ? ui.continueJourney : ui.playLesson,
            icon: Icons.play_arrow,
            expand: true,
            onPressed: () => _openJourney(
              context,
              target,
              initialIndex: resuming ? sceneIndex : 0,
            ),
          ),
        ],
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

/// Scene backdrop per journey — same mapping as the lesson player,
/// so a journey's card scene matches its lesson scene.
String journeyBackdrop(String journeyId) {
  switch (journeyId) {
    case 'jesus-mary':
    case 'prayer-journey':
    case 'muhammad-mercy':
      return 'sky';
    case 'ethics':
      return 'hill';
    case 'quran-journey':
      return 'flowers';
    case 'basics':
    default:
      return 'coast';
  }
}
