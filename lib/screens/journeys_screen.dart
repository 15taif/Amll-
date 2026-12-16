import 'package:flutter/material.dart';

import '../models/content.dart';
import '../services/progress_service.dart';
import '../theme/brand.dart';
import '../widgets/animated_visual.dart';
import '../widgets/glass.dart';
import '../widgets/mesh_backdrop.dart';
import '../widgets/motion.dart';
import '../widgets/stretchy_title.dart';
import 'home_screen.dart' show journeyBackdrop;
import 'lesson_player_screen.dart';

/// Journeys (phase 10 gallery): each journey is a flat white 28px
/// card whose night scene sits framed at the top like a product
/// image; near-black title, quiet metadata, blue progress and play.
class JourneysScreen extends StatelessWidget {
  const JourneysScreen({super.key, required this.content});

  final AppContent content;

  @override
  Widget build(BuildContext context) {
    final ui = content.ui;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 36, 20, 140),
      children: [
        ModernHeader(
          title: ui.shortJourneys,
          count: '${content.journeys.length}',
        ),
        const SizedBox(height: 28),
        ValueListenableBuilder<int>(
          valueListenable: ProgressService.instance.revision,
          builder: (context, _, __) => Column(
            children: [
              for (var i = 0; i < content.journeys.length; i++) ...[
                FadeSlideIn(
                  index: i,
                  child: _poster(context, content.journeys[i], i),
                ),
                const SizedBox(height: Brand.itemGap),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _poster(BuildContext context, Journey journey, int i) {
    final theme = Theme.of(context);
    return GlassPressable(
      onTap: () => Navigator.of(context).push(
        SmoothPageRoute<void>(
          builder: (_) => LessonPlayerScreen(journey: journey, ui: content.ui),
        ),
      ),
      semanticLabel: journey.title,
      child: Container(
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
              borderRadius: BorderRadius.circular(Brand.cardRadius),
              child: SizedBox(
                height: i.isEven ? 210 : 170,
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
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${journey.minutes} ${content.ui.minutesRead} • '
                    '${journey.scenes.length} ${content.ui.sceneOf}',
                    style: const TextStyle(
                      fontFamily: BrandFonts.ui,
                      color: Brand.linkBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 6),
                  StretchyTitle(
                    text: journey.title,
                    alignment: Alignment.centerRight,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 34,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                      color: Brand.textInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _subtitle(journey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Brand.textSecondary,
                      height: 1.65,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: GlassProgressBar(value: _progress(journey) ?? 0),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        width: 50,
                        height: 50,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Brand.primaryBlue,
                        ),
                        child: const Icon(Icons.play_arrow,
                            color: Colors.white, size: 27),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _subtitle(Journey journey) {
    final ui = content.ui;
    final progress = ProgressService.instance;
    if (progress.isJourneyCompleted(journey.id)) {
      return '${journey.subtitle} • ${ui.completedLabel}';
    }
    final furthest = progress.furthestScene(journey.id);
    if (furthest > 0) {
      return '${journey.subtitle} • ${ui.yourProgress}: ${ui.sceneOf} '
          '${furthest + 1} / ${journey.scenes.length}';
    }
    return journey.subtitle;
  }

  double? _progress(Journey journey) {
    final progress = ProgressService.instance;
    if (journey.scenes.isEmpty) return null;
    if (progress.isJourneyCompleted(journey.id)) return 1;
    final furthest = progress.furthestScene(journey.id);
    if (furthest < 0) return null;
    return ((furthest + 1) / journey.scenes.length).clamp(0, 1);
  }
}
