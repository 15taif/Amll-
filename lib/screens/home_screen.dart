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

/// Home, rebuilt from zero (phase 9): a tall living hero, an
/// overlapping continue card, an asymmetric bento of quick entries,
/// journeys as a horizontal poster carousel and questions as wide
/// staggered cards. No more identical stacked list.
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
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 140),
      children: [
        _hero(context),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Transform.translate(
                offset: const Offset(0, -34),
                child: ValueListenableBuilder<int>(
                  valueListenable: ProgressService.instance.revision,
                  builder: (context, _, __) => _continueCard(context),
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -18),
                child: _bento(context),
              ),
              const SizedBox(height: 26),
              ModernHeader(
                title: ui.shortJourneys,
                count: '${content.journeys.length}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _journeyCarousel(context),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 34, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ModernHeader(
                title: ui.startFromQuestion,
                count: '${content.questions.length}',
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < featured.length; i++) ...[
                FadeSlideIn(
                  index: i,
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      end: i.isEven ? 0 : 34,
                      start: i.isEven ? 34 : 0,
                    ),
                    child: ContentCard(
                      title: featured[i].title,
                      subtitle: featured[i].shortAnswer,
                      accent: Brand.tileGradient(i + 2).$1,
                      flip: i.isOdd,
                      onTap: () => _openQuestion(context, featured[i]),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _hero(BuildContext context) {
    final theme = Theme.of(context);
    final ui = content.ui;
    return SizedBox(
      height: 460,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedVisual(variant: 'waves', backdrop: 'sea', fill: true),
          const MeshBackdrop(dark: true, intensity: 0.55),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0x4004101E), Colors.transparent, Color(0xB304101E)],
                stops: [0, 0.45, 1],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 64),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const BrandMark(size: 58),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          ui.tagline,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: Brand.goldLight,
                            letterSpacing: 2.4,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      GlassIconButton(
                        icon: Icons.wb_twilight_outlined,
                        tooltip: ui.appearanceTitle,
                        onPressed: () => Navigator.of(context).push(
                          SmoothPageRoute<void>(
                            builder: (_) => AppearanceScreen(ui: ui),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  StretchyTitle(
                    text: ui.appName,
                    alignment: Alignment.centerRight,
                    stretch: 1.08,
                    style: theme.textTheme.displayLarge?.copyWith(
                      fontSize: 62,
                      color: Brand.cream,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                      shadows: const [
                        Shadow(color: Color(0x99000000), blurRadius: 18),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ui.welcomeTitle,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Brand.aurora,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ui.welcomeBody,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Brand.cream.withAlpha(225),
                      height: 1.85,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      GlassPillButton(
                        icon: Icons.blur_circular,
                        label: ui.navAdhkar,
                        onPressed: onOpenAdhkar,
                      ),
                      GlassPillButton(
                        icon: Icons.route,
                        label: ui.navJourneys,
                        onPressed: () {
                          if (content.journeys.isNotEmpty) {
                            _openJourney(context, content.journeys.first);
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bento(BuildContext context) {
    final ui = content.ui;
    return SizedBox(
      height: 228,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: ValueListenableBuilder<int>(
              valueListenable: ProgressService.instance.revision,
              builder: (context, _, __) {
                final today = ProgressService.instance.dhikrTotalToday;
                return _BentoTile(
                  gradient: Brand.tileGradient(0),
                  icon: Icons.blur_circular,
                  title: ui.adhkarTitle,
                  subtitle: today > 0
                      ? '${ui.todayCount}: $today'
                      : ui.adhkarSubtitle,
                  big: true,
                  onTap: onOpenAdhkar,
                );
              },
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _BentoTile(
                    gradient: Brand.tileGradient(1),
                    icon: Icons.wb_twilight_outlined,
                    title: ui.appearanceTitle,
                    subtitle: ui.appearanceSubtitle,
                    flip: true,
                    onTap: () => Navigator.of(context).push(
                      SmoothPageRoute<void>(
                        builder: (_) => AppearanceScreen(ui: ui),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: _BentoTile(
                    gradient: Brand.tileGradient(2),
                    icon: Icons.explore_outlined,
                    title: content.learnMore.title,
                    subtitle: ui.languagesNote,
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
      height: 252,
      child: ValueListenableBuilder<int>(
        valueListenable: ProgressService.instance.revision,
        builder: (context, _, __) => ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: content.journeys.length,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (context, i) {
            final journey = content.journeys[i];
            final (a, b) = Brand.tileGradient(i);
            final theme = Theme.of(context);
            return FadeSlideIn(
              index: i,
              child: GlassPressable(
                onTap: () => _openJourney(context, journey),
                semanticLabel: journey.title,
                child: Container(
                  width: 218,
                  decoration: BoxDecoration(
                    borderRadius: Brand.organicRadius(big: 40, flip: i.isOdd),
                    gradient: LinearGradient(
                      colors: [a, b, Brand.ink],
                      stops: const [0, 0.55, 1],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    border: Border.all(color: Colors.white.withAlpha(90)),
                    boxShadow: [
                      BoxShadow(
                        color: a.withAlpha(90),
                        blurRadius: 26,
                        offset: const Offset(0, 14),
                        spreadRadius: -8,
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      PositionedDirectional(
                        end: 6,
                        top: -18,
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontFamily: BrandFonts.ui,
                            fontSize: 118,
                            fontWeight: FontWeight.w700,
                            height: 1,
                            color: Colors.white.withAlpha(52),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.route,
                                color: Colors.white, size: 26),
                            const Spacer(),
                            StretchyTitle(
                              text: journey.title,
                              alignment: Alignment.centerRight,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _journeySubtitle(journey),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withAlpha(225),
                                height: 1.65,
                              ),
                            ),
                            const SizedBox(height: 12),
                            GlassProgressBar(
                              value: _journeyProgress(journey) ?? 0,
                              tone: GlassTone.dark,
                            ),
                          ],
                        ),
                      ),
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
      return const SizedBox(height: 34);
    }
    final target = journey;
    final resuming = progress.hasContinue;
    final sceneIndex =
        progress.lastSceneIndex.clamp(0, target.scenes.length - 1);
    return GlassSurface(
      radius: 36,
      blur: true,
      tone: GlassTone.dark,
      tint: Brand.aurora,
      borderColor: Brand.aurora.withAlpha(150),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Brand.aurora, Brand.sky],
                  ),
                ),
                child: const Icon(Icons.play_arrow,
                    color: Brand.ink, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resuming ? ui.continueJourney : target.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Brand.cream,
                        fontWeight: FontWeight.w700,
                        height: 1.45,
                      ),
                    ),
                    Text(
                      resuming
                          ? '${target.title} • ${ui.sceneOf} '
                              '${sceneIndex + 1} / ${target.scenes.length}'
                          : target.subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Brand.cream.withAlpha(205),
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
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

class _BentoTile extends StatelessWidget {
  const _BentoTile({
    required this.gradient,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.big = false,
    this.flip = false,
  });

  final (Color, Color) gradient;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool big;
  final bool flip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassPressable(
      onTap: onTap,
      semanticLabel: title,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: Brand.organicRadius(big: 36, flip: flip),
          gradient: LinearGradient(
            colors: [gradient.$1, gradient.$2],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          border: Border.all(color: Colors.white.withAlpha(80)),
          boxShadow: [
            BoxShadow(
              color: gradient.$1.withAlpha(80),
              blurRadius: 24,
              offset: const Offset(0, 12),
              spreadRadius: -8,
            ),
          ],
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: big ? 40 : 28),
            const Spacer(),
            StretchyTitle(
              text: title,
              alignment: Alignment.centerRight,
              style: theme.textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontSize: big ? 28 : 22,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: big ? 3 : 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white.withAlpha(228),
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
