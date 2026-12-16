import 'package:flutter/material.dart';

import '../models/content.dart';
import '../services/progress_service.dart';
import '../widgets/content_card.dart';
import '../widgets/motion.dart';
import '../widgets/stretchy_title.dart';
import 'lesson_player_screen.dart';

class JourneysScreen extends StatelessWidget {
  const JourneysScreen({super.key, required this.content});

  final AppContent content;

  @override
  Widget build(BuildContext context) {
    final ui = content.ui;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 128),
      children: [
        StretchyTitle(
          text: ui.shortJourneys,
          alignment: Alignment.centerRight,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<int>(
          valueListenable: ProgressService.instance.revision,
          builder: (context, _, __) => Column(
            children: [
              for (var i = 0; i < content.journeys.length; i++) ...[
                FadeSlideIn(
                  index: i,
                  child: ContentCard(
                    title: content.journeys[i].title,
                    subtitle: _subtitle(content.journeys[i]),
                    icon: Icons.route_outlined,
                    progress: _progress(content.journeys[i]),
                    onTap: () {
                      Navigator.of(context).push(
                        SmoothPageRoute<void>(
                          builder: (_) => LessonPlayerScreen(
                            journey: content.journeys[i],
                            ui: ui,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _subtitle(Journey journey) {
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

  double? _progress(Journey journey) {
    final progress = ProgressService.instance;
    if (journey.scenes.isEmpty) return null;
    if (progress.isJourneyCompleted(journey.id)) return 1;
    final furthest = progress.furthestScene(journey.id);
    if (furthest < 0) return null;
    return ((furthest + 1) / journey.scenes.length).clamp(0, 1);
  }
}
