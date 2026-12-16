import 'package:flutter/material.dart';

import '../models/content.dart';
import '../widgets/content_card.dart';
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

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = widget.content.ui;
    final normalized = normalizeArabic(_query.trim());
    final results = widget.content.questions
        .where((question) => question.matches(normalized))
        .toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Text(
          ui.navFaq,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 16),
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
          for (final question in results) ...[
            ContentCard(
              title: question.title,
              subtitle: question.shortAnswer,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => QuestionDetailScreen(
                      question: question,
                      sourcesLabel: ui.sources,
                    ),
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
