import 'package:flutter/material.dart';

import '../models/content.dart';
import '../theme/brand.dart';
import '../widgets/glass.dart';
import '../widgets/mesh_backdrop.dart';
import '../widgets/motion.dart';
import '../widgets/stretchy_title.dart';

/// Glossary (phase 9): expandable organic tiles — the term huge,
/// transliteration as a pill, definition unfolding on tap.
class GlossaryScreen extends StatelessWidget {
  const GlossaryScreen({super.key, required this.content});

  final AppContent content;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 140),
      children: [
        ModernHeader(
          title: content.ui.navGlossary,
          count: '${content.glossary.length}',
        ),
        const SizedBox(height: 22),
        for (var i = 0; i < content.glossary.length; i++) ...[
          FadeSlideIn(
            index: i,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                end: i.isEven ? 0 : 26,
                start: i.isEven ? 26 : 0,
              ),
              child: _TermTile(item: content.glossary[i], index: i),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _TermTile extends StatefulWidget {
  const _TermTile({required this.item, required this.index});

  final GlossaryTerm item;
  final int index;

  @override
  State<_TermTile> createState() => _TermTileState();
}

class _TermTileState extends State<_TermTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = Brand.tileGradient(widget.index).$1;
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    return GlassPressable(
      onTap: () => setState(() => _open = !_open),
      semanticLabel: widget.item.term,
      selected: _open,
      child: GlassSurface(
        radius: 36,
        tint: accent,
        borderColor: accent.withAlpha(110),
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: StretchyTitle(
                    text: widget.item.term,
                    alignment: Alignment.centerRight,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: reducedMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 420),
                  curve: Curves.easeOutCubic,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withAlpha(56),
                      border: Border.all(color: accent.withAlpha(150)),
                    ),
                    child: const Icon(Icons.keyboard_arrow_down, size: 22),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: LinearGradient(colors: [accent, Brand.violet]),
              ),
              child: Text(
                widget.item.transliteration,
                style: const TextStyle(
                  fontFamily: BrandFonts.ui,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
            ),
            AnimatedCrossFade(
              duration: reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 460),
              sizeCurve: Curves.easeOutCubic,
              crossFadeState: _open
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox(width: double.infinity, height: 2),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(
                  widget.item.definition,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.95),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
