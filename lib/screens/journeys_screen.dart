import 'package:flutter/material.dart';

import '../models/content.dart';
import '../widgets/content_card.dart';
import 'detail_screen.dart';
import 'lesson_player_screen.dart';

class JourneysScreen extends StatelessWidget {
  const JourneysScreen({super.key, required this.content});

  final AppContent content;

  @override
  Widget build(BuildContext context) {
    final ui = content.ui;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Text(
          ui.shortJourneys,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 16),
        for (final journey in content.journeys) ...[
          ContentCard(
            title: journey.title,
            subtitle:
                '${journey.subtitle}\n${journey.minutes} ${ui.minutesRead}',
            icon: Icons.route_outlined,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => LessonPlayerScreen(journey: journey, ui: ui),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
