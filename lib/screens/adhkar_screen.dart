import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/content.dart';
import '../services/progress_service.dart';
import '../theme/brand.dart';
import '../widgets/animated_visual.dart';
import '../widgets/bead_arc.dart';
import '../widgets/glass.dart';
import '../widgets/jelly_slider.dart';
import '../widgets/stretchy_title.dart';

/// «أذكار ومسبحة»: a calm glowing misbaha in the same dark luminous
/// spirit as the lesson scenes — night-sea backdrop, large elegant dhikr
/// text at the top with its sourced virtue in small type, a pearl bead
/// arc filling bead by bead with every tap anywhere on the screen, and a
/// simple circular counter in the middle. Few elements, soft light.
///
/// Counts for today, the selected dhikr and the target are saved locally
/// only (see ProgressService). A gentle haptic marks each completed
/// round. No music, no sound at all here.
class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key, required this.content});

  final AppContent content;

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  final ProgressService _progress = ProgressService.instance;
  int _count = 0;
  int _rounds = 0;

  List<DhikrItem> get _adhkar => widget.content.adhkar;

  DhikrItem get _dhikr {
    final selectedId = _progress.selectedDhikrId;
    for (final item in _adhkar) {
      if (item.id == selectedId) return item;
    }
    return _adhkar.first;
  }

  int get _target => _progress.dhikrTarget;

  double get _arcProgress {
    if (_target > 0) return (_count / _target).clamp(0, 1);
    // Open-ended: the arc fills over each 33, like a real misbaha loop.
    return ((_count % 33) / 33).clamp(0, 1);
  }

  bool get _roundComplete => _target > 0 && _count >= _target;

  void _tap() {
    if (_roundComplete) {
      // First tap after a completed round starts the next round.
      setState(() {
        _rounds++;
        _count = 0;
      });
    }
    setState(() => _count++);
    _progress.incrementDhikr(_dhikr.id);
    if (_roundComplete || (_target == 0 && _count % 33 == 0)) {
      HapticFeedback.mediumImpact();
    }
  }

  void _reset() {
    HapticFeedback.selectionClick();
    setState(() {
      _count = 0;
      _rounds = 0;
    });
  }

  void _selectDhikr(DhikrItem item) {
    _progress.selectDhikr(item.id);
    setState(() {
      _count = 0;
      _rounds = 0;
    });
  }

  void _setTarget(int target) {
    _progress.setDhikrTarget(target);
    setState(() {
      _count = 0;
      _rounds = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ui = widget.content.ui;
    if (_adhkar.isEmpty) {
      return Scaffold(
        backgroundColor: Brand.gallery,
        body: Center(
          child: Text(
            ui.adhkarTitle,
            style: const TextStyle(color: Brand.textInk),
          ),
        ),
      );
    }
    final animate = !MediaQuery.of(context).disableAnimations;
    final theme = Theme.of(context);
    const textShadow = [Shadow(color: Color(0xB3000000), blurRadius: 12)];
    final dhikr = _dhikr;
    final arcSize =
        (MediaQuery.of(context).size.width * 0.86).clamp(280.0, 360.0);

    // Gallery frame (phase 10): white canvas, night scene as the
    // central image inside 28px corners, liquid controls over it
    // in the thumb zone; bottom margin clears the floating nav.
    return Scaffold(
      backgroundColor: Brand.gallery,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Brand.cardRadius),
          child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedVisual(
            variant: 'waves',
            backdrop: 'sea',
            fill: true,
            animate: animate,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0x66030D18),
                  Colors.transparent,
                  Colors.transparent,
                  Color(0x99030D18),
                ],
                stops: [0, 0.2, 0.7, 1],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                  child: Text(
                    ui.adhkarTitle,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 40,
                      color: Brand.cream,
                      fontWeight: FontWeight.w600,
                      shadows: textShadow,
                    ),
                  ),
                ),
                // Tap anywhere in the main area to count.
                Expanded(
                  child: Semantics(
                    button: true,
                    label: '${ui.tapToCount}. ${dhikr.text}. $_count',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _tap,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(28, 18, 28, 8),
                        child: Column(
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 750),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, animation) =>
                                  FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 0.06),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: ScaleTransition(
                                    scale: Tween<double>(begin: 0.96, end: 1)
                                        .animate(animation),
                                    child: child,
                                  ),
                                ),
                              ),
                              // Stretches elastically while pressed;
                              // tap-anywhere counting still fires.
                              child: StretchyTitle(
                                key: ValueKey<String>(dhikr.id),
                                text: dhikr.text,
                                textAlign: TextAlign.center,
                                style:
                                    theme.textTheme.displaySmall?.copyWith(
                                  fontFamily: BrandFonts.verse,
                                  fontSize: 56,
                                  color: Brand.cream,
                                  fontWeight: FontWeight.w700,
                                  height: 1.7,
                                  shadows: textShadow,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              width: 44,
                              height: 1.4,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Brand.gold.withAlpha(0),
                                    Brand.goldLight.withAlpha(200),
                                    Brand.gold.withAlpha(0),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 650),
                              switchInCurve: Curves.easeOutCubic,
                              child: Column(
                                key: ValueKey<String>('virtue-${dhikr.id}'),
                                children: [
                            Text(
                              dhikr.virtue,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Brand.cream.withAlpha(210),
                                height: 1.9,
                                shadows: textShadow,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              dhikr.source,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Brand.goldLight.withAlpha(200),
                                letterSpacing: 0.4,
                                shadows: textShadow,
                              ),
                            ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 22),
                            SizedBox(
                              width: arcSize,
                              height: arcSize,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  BeadArc(
                                    progress: _arcProgress,
                                    animate: animate,
                                    size: arcSize,
                                  ),
                                  _CircularCounter(
                                    count: _count,
                                    target: _target,
                                    complete: _roundComplete,
                                    size: arcSize * 0.52,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              ui.tapToCount,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Brand.cream.withAlpha(150),
                                shadows: textShadow,
                              ),
                            ),
                            if (ui.adhkarNote.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Text(
                                ui.adhkarNote,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Brand.cream.withAlpha(140),
                                  height: 1.9,
                                  shadows: textShadow,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                _bottomInfo(ui),
                _controls(context, ui),
              ],
            ),
          ),
        ],
          ),
        ),
      ),
    );
  }

  Widget _bottomInfo(UiStrings ui) {
    return ValueListenableBuilder<int>(
      valueListenable: _progress.revision,
      builder: (context, _, __) {
        final today = _progress.dhikrCountToday(_dhikr.id);
        final parts = <String>[
          '${ui.todayCount}: $today',
          if (_rounds > 0) '${ui.roundsLabel}: $_rounds',
        ];
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
          child: GlassSurface(
            radius: 999,
            blur: true,
            tone: GlassTone.dark,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            child: Text(
            parts.join('  •  '),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Brand.cream.withAlpha(160),
              fontSize: 12.5,
              letterSpacing: 0.6,
              shadows: const [
                Shadow(color: Color(0xAA000000), blurRadius: 6),
              ],
            ),
            ),
          ),
        );
      },
    );
  }

  Widget _controls(BuildContext context, UiStrings ui) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: GlassSurface(
        radius: 999,
        blur: true,
        tone: GlassTone.dark,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GlassPillButton(
            icon: Icons.refresh,
            label: ui.resetCount,
            onPressed: _reset,
          ),
          const SizedBox(width: 10),
          GlassPillButton(
            icon: Icons.list_alt_outlined,
            label: ui.chooseDhikr,
            onPressed: () => _showDhikrPicker(context, ui),
          ),
          const SizedBox(width: 10),
          GlassPillButton(
            icon: Icons.flag_outlined,
            label:
                '${ui.targetLabel}: ${_target == 0 ? ui.openEnded : _target}',
            onPressed: () => _showTargetPicker(context, ui),
          ),
        ],
        ),
        ),
      ),
    );
  }

  void _showDhikrPicker(BuildContext context, UiStrings ui) {
    showGlassSheet(
      context: context,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ui.chooseDhikr,
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                      color: Brand.cream,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              for (final item in _adhkar) ...[
                GlassPressable(
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _selectDhikr(item);
                  },
                  semanticLabel: item.text,
                  selected: item.id == _dhikr.id,
                  child: GlassSurface(
                    radius: 22,
                    tone: GlassTone.dark,
                    tint: item.id == _dhikr.id ? Brand.gold : null,
                    borderColor: Brand.goldLight
                        .withAlpha(item.id == _dhikr.id ? 190 : 70),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.text,
                                style: TextStyle(
                                  color: Brand.cream,
                                  fontWeight: item.id == _dhikr.id
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  height: 1.6,
                                ),
                              ),
                              Text(
                                '${ui.todayCount}: ${_progress.dhikrCountToday(item.id)}',
                                style: TextStyle(
                                    color: Brand.cream.withAlpha(160)),
                              ),
                            ],
                          ),
                        ),
                        if (item.id == _dhikr.id)
                          const Icon(Icons.check_circle,
                              color: Brand.goldLight),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showTargetPicker(BuildContext context, UiStrings ui) {
    final options = <(int, String)>[
      (33, '33'),
      (100, '100'),
      (0, ui.openEnded),
    ];
    showGlassSheet(
      context: context,
      builder: (sheetContext) {
        var stopIndex = options.indexWhere((o) => o.$1 == _target);
        if (stopIndex < 0) stopIndex = 0;
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ui.targetLabel,
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                      color: Brand.cream,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 10),
              // Jelly slider across the same three stops; chips below
              // remain for exact choice.
              JellySlider(
                value: stopIndex / (options.length - 1),
                semanticLabel: ui.targetLabel,
                valueLabel: options[stopIndex].$2,
                onChanged: (value) {
                  final next =
                      (value * (options.length - 1)).round().clamp(
                            0,
                            options.length - 1,
                          );
                  if (next != stopIndex) {
                    setSheetState(() => stopIndex = next);
                    _setTarget(options[next].$1);
                  }
                },
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final (value, label) in options) ...[
                    GlassChip(
                      label: label,
                      selected: _target == value,
                      tone: GlassTone.dark,
                      onSelected: (_) {
                        Navigator.of(sheetContext).pop();
                        _setTarget(value);
                      },
                    ),
                    const SizedBox(width: 10),
                  ],
                ],
              ),
            ],
          ),
          ),
        );
      },
    );
  }
}

/// Simple circular counter at the centre of the bead arc.
class _CircularCounter extends StatelessWidget {
  const _CircularCounter({
    required this.count,
    required this.target,
    required this.complete,
    required this.size,
  });

  final int count;
  final int target;
  final bool complete;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress =
        target > 0 ? (count / target).clamp(0.0, 1.0) : (count % 33) / 33;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          GlassSurface(
            radius: size / 2,
            blur: true,
            tone: GlassTone.dark,
            child: SizedBox(width: size, height: size),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: progress),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => CircularProgressIndicator(
              value: value,
              strokeWidth: 2.4,
              color: Brand.goldLight.withAlpha(complete ? 255 : 230),
              backgroundColor: Brand.cream.withAlpha(36),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 380),
                switchInCurve: Curves.easeOutBack,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.72, end: 1).animate(animation),
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.22),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                ),
                child: Text(
                  complete ? '✓' : '$count',
                  key: ValueKey<String>(complete ? 'done' : '$count'),
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontSize: 76,
                    fontFamily: BrandFonts.ui,
                    color: complete ? Brand.goldLight : Brand.cream,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    shadows: const [
                      Shadow(color: Color(0xB3000000), blurRadius: 10),
                    ],
                  ),
                ),
              ),
              if (target > 0)
                Text(
                  '/ $target',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Brand.cream.withAlpha(170),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
