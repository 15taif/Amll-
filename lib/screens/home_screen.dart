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

/// Home as a gallery (phase 10, Refero system): quiet black editorial
/// type on white, the luminous night scene framed at 28px as the
/// central «product image», one blue conversion action, flat white /
/// #f5f5f7 cards, generous section air. Colour lives in the scene.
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
              const SizedBox(height: 44),
              _heroCopy(context),
              const SizedBox(height: 28),
              _heroScene(context),
            ],
          ),
        ),
        const SizedBox(height: 56),
        // Continue band: #f5f5f7 section, white flat card inside.
        Container(
          color: Brand.band,
          padding: const EdgeInsets.fromLTRB(20, 44, 20, 44),
          child: ValueListenableBuilder<int>(
            valueListenable: ProgressService.instance.revision,
            builder: (context, _, __) => _continueCard(context),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 56, 20, 0),
          child: _bento(context),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 72, 20, 0),
          child: ModernHeader(
            title: ui.shortJourneys,
            count: '${content.journeys.length}',
          ),
        ),
        const SizedBox(height: 20),
        _journeyCarousel(context),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 72, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ModernHeader(
                title: ui.startFromQuestion,
                count: '${content.questions.length}',
              ),
              const SizedBox(height: 20),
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
        const BrandMark(size: 52),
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
            fontSize: 72,
            fontWeight: FontWeight.w600,
            height: 1.22,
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
          maxLines: 3,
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

  /// The night scene as the gallery's central image, 28px frame,
  /// liquid-glass controls floating in the thumb zone over it.
  Widget _heroScene(BuildContext context) {
    final ui = content.ui;
    return ClipRRect(
      borderRadius: BorderRadius.circular(Brand.cardRadius),
      child: SizedBox(
        height: 420,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const AnimatedVisual(variant: 'waves', backdrop: 'sea', fill: true),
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

  Widget _bento(BuildContext context) {
    final ui = content.ui;
    return SizedBox(
      height: 240,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: ValueListenableBuilder<int>(
              valueListenable: ProgressService.instance.revision,
              builder: (context, _, __) {
                final today = ProgressService.instance.dhikrTotalToday;
                return _GalleryTile(
                  icon: Icons.blur_circular,
                  title: ui.adhkarTitle,
                  subtitle: today > 0
                      ? '${ui.todayCount}: $today'
                      : ui.adhkarSubtitle,
                  big: true,
                  filled: true,
                  onTap: onOpenAdhkar,
                );
              },
            ),
          ),
          const SizedBox(width: Brand.itemGap),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _GalleryTile(
                    icon: Icons.wb_twilight_outlined,
                    title: ui.appearanceTitle,
                    subtitle: ui.appearanceSubtitle,
                    onTap: () => Navigator.of(context).push(
                      SmoothPageRoute<void>(
                        builder: (_) => AppearanceScreen(ui: ui),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Brand.itemGap),
                Expanded(
                  child: _GalleryTile(
                    icon: Icons.explore_outlined,
                    title: content.learnMore.title,
                    subtitle: ui.languagesNote,
                    filled: true,
                    onTap: onOpenLearnMore,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _journeyCarousel(BuildContext context) {
    return SizedBox(
      height: 330,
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
                    border: Border.all(color: const Color(0xFFE8E8ED)),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(Brand.cardRadius),
                        child: SizedBox(
                          height: 132,
                          width: double.infinity,
                          child: AnimatedVisual(
                            variant: journey.scenes.isEmpty
                                ? 'star'
                                : journey.scenes.first.visual,
                            backdrop: journeyBackdrop(journey.id),
                            fill: true,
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
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Brand.band,
                ),
                child: const Icon(Icons.play_arrow,
                    color: Brand.linkBlue, size: 28),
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
/// so a journey's gallery frame matches its lesson scene.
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

class _GalleryTile extends StatelessWidget {
  const _GalleryTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.big = false,
    this.filled = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool big;

  /// #f5f5f7 fill vs white with hairline border — alternating bands.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassPressable(
      onTap: onTap,
      semanticLabel: title,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Brand.cardRadius),
          color: filled ? Brand.band : Brand.gallery,
          border: filled
              ? null
              : Border.all(color: const Color(0xFFE8E8ED)),
        ),
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Brand.linkBlue, size: big ? 40 : 28),
            const Spacer(),
            StretchyTitle(
              text: title,
              alignment: Alignment.centerRight,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: big ? 30 : 23,
                fontWeight: FontWeight.w600,
                height: 1.35,
                color: Brand.textInk,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: big ? 3 : 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Brand.textSecondary,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
