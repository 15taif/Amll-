import 'package:flutter/material.dart';

import '../models/content.dart';
import '../services/progress_service.dart';
import '../theme/brand.dart';
import '../widgets/content_card.dart';
import '../widgets/glass.dart';
import '../widgets/mesh_backdrop.dart';
import '../widgets/motion.dart';
import 'detail_screen.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key, required this.content});

  final AppContent content;

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';
  bool _favouritesOnly = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = widget.content.ui;
    final normalized = normalizeArabic(_query.trim());
    final progress = ProgressService.instance;
    final results = widget.content.questions
        .where((question) => question.matches(normalized))
        .where(
          (question) =>
              !_favouritesOnly || progress.isFavourite(question.id),
        )
        .toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 140),
      children: [
        ModernHeader(title: ui.navFaq, count: '${results.length}'),
        const SizedBox(height: 22),
        SearchBar(
          controller: _controller,
          hintText: ui.searchHint,
          leading: const Icon(Icons.search),
          trailing: _query.isEmpty
              ? null
              : [
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _controller.clear();
                      setState(() => _query = '');
                    },
                  ),
                ],
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: GlassChip(
            icon: _favouritesOnly ? Icons.star : Icons.star_outline,
            label: ui.favouriteLabel,
            selected: _favouritesOnly,
            onSelected: (value) => setState(() => _favouritesOnly = value),
          ),
        ),
        const SizedBox(height: 16),
        if (results.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              ui.noResults,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    height: 1.8,
                  ),
            ),
          )
        else
          for (var i = 0; i < results.length; i++) ...[
            FadeSlideIn(
              index: i,
              child: Padding(
              padding: EdgeInsetsDirectional.only(
                end: i.isEven ? 0 : 30,
                start: i.isEven ? 30 : 0,
              ),
              child: ContentCard(
              accent: Brand.tileGradient(i + 1).$1,
              flip: i.isOdd,
              title: results[i].title,
              subtitle: results[i].shortAnswer,
              trailingAction: ValueListenableBuilder<int>(
                valueListenable: progress.revision,
                builder: (context, _, __) {
                  final favourite = progress.isFavourite(results[i].id);
                  return IconButton(
                    icon: Icon(
                      favourite ? Icons.star : Icons.star_outline,
                      color: Brand.goldDark,
                    ),
                    tooltip:
                        favourite ? ui.removeFavourite : ui.addFavourite,
                    onPressed: () {
                      progress.toggleFavourite(results[i].id);
                      if (_favouritesOnly) setState(() {});
                    },
                  );
                },
              ),
              onTap: () {
                Navigator.of(context).push(
                  SmoothPageRoute<void>(
                    builder: (_) => QuestionDetailScreen(
                      question: results[i],
                      sourcesLabel: ui.sources,
                      favouriteLabel: ui.addFavourite,
                      unfavouriteLabel: ui.removeFavourite,
                    ),
                  ),
                );
              },
              ),
              ),
            ),
            const SizedBox(height: 14),
          ],
      ],
    );
  }
}
