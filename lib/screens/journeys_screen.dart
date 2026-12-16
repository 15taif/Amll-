import 'package:flutter/material.dart';

import '../models/content.dart';
import '../services/progress_service.dart';
import '../theme/brand.dart';
import '../widgets/glass.dart';
import '../widgets/mesh_backdrop.dart';
import '../widgets/motion.dart';
import '../widgets/stretchy_title.dart';
import 'lesson_player_screen.dart';

/// Journeys (phase 9): alternating full-width posters with their own
/// gradient story and giant numerals — a gallery, not a list.
class JourneysScreen extends StatelessWidget {
  const JourneysScreen({super.key, required this.content});

  final AppContent content;

  @override
  Widget build(BuildContext context) {
    final ui = content.ui;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 140),
      children: [
        ModernHeader(
          title: ui.shortJourneys,
          count: '${content.journeys.length}',
        ),
        const SizedBox(height: 22),
        ValueListenableBuilder<int>(
          valueListenable: ProgressService.instance.revision,
          builder: (context, _, __) => Column(
            children: [
              for (var i = 0; i < content.journeys.length; i++) ...[
                FadeSlideIn(
                  index: i,
                  child: _poster(context, content.journeys[i], i),
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _poster(BuildContext context, Journey journey, int i) {
    final theme = Theme.of(context);
    final (a, b) = Brand.tileGradient(i);
    final tall = i.isEven;
    return GlassPressable(
      onTap: () => Navigator.of(context).push(
        SmoothPageRoute<void>(
          builder: (_) => LessonPlayerScreen(journey: journey, ui: content.ui),
        ),
      ),
      semanticLabel: journey.title,
      child: Container(
        height: tall ? 230 : 178,
        decoration: BoxDecoration(
          borderRadius: Brand.organicRadius(big: 44, flip: i.isOdd),
          gradient: LinearGradient(
            colors: [a, b, Brand.ink],
            stops: const [0, 0.55, 1],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          border: Border.all(color: Colors.white.withAlpha(90)),
          boxShadow: [
            BoxShadow(
              color: a.withAlpha(85),
              blurRadius: 30,
              offset: const Offset(0, 16),
              spreadRadius: -10,
            ),
          ],
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              end: 4,
              top: -26,
              child: Text(
                '${i + 1}',
                style: TextStyle(
                  fontFamily: BrandFonts.ui,
                  fontSize: 150,
                  fontWeight: FontWeight.w700,
                  height: 1,
                  color: Colors.white.withAlpha(48),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: Colors.white.withAlpha(52),
                      border: Border.all(color: Colors.white.withAlpha(110)),
                    ),
                    child: Text(
                      '${journey.minutes} ${content.ui.minutesRead} • '
                      '${journey.scenes.length} ${content.ui.sceneOf}',
                      style: const TextStyle(
                        fontFamily: BrandFonts.ui,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const Spacer(),
                  StretchyTitle(
                    text: journey.title,
                    alignment: Alignment.centerRight,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _subtitle(journey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withAlpha(228),
                      height: 1.65,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: GlassProgressBar(
                          value: _progress(journey) ?? 0,
                          tone: GlassTone.dark,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Container(
                        width: 46,
                        height: 46,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: Icon(Icons.play_arrow, color: b, size: 26),
                      ),
                    ],
                  ),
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
