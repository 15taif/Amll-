import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/content.dart';
import '../services/sound_service.dart';
import '../widgets/animated_visual.dart';
import '../widgets/verse_card.dart';

/// Reusable animated lesson player: a journey is a sequence of short scenes,
/// each with an animated visual, short text, an optional verse with its
/// reference, and an optional interaction (reveal / quiz / counter).
///
/// Navigation: next/previous buttons, swipe, progress segments, and a sound
/// toggle (calm nature sound, off by default, never music).
class LessonPlayerScreen extends StatefulWidget {
  const LessonPlayerScreen({
    super.key,
    required this.journey,
    required this.ui,
  });

  final Journey journey;
  final UiStrings ui;

  @override
  State<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  int _index = 0;
  bool _forward = true;

  List<LessonScene> get _scenes => widget.journey.scenes;
  bool get _isFirst => _index == 0;
  bool get _isLast => _index >= _scenes.length - 1;

  @override
  void initState() {
    super.initState();
    // Resume ambient sound only if the user previously opted in.
    if (SoundService.instance.enabled.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        SoundService.instance.turnOn();
      });
    }
  }

  @override
  void dispose() {
    SoundService.instance.stopAmbient();
    super.dispose();
  }

  void _goNext() {
    SoundService.instance.playClick();
    if (_isLast) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _forward = true;
      _index++;
    });
  }

  void _goPrevious() {
    if (_isFirst) return;
    SoundService.instance.playClick();
    setState(() {
      _forward = false;
      _index--;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ui = widget.ui;
    if (_scenes.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.journey.title)),
        body: const Center(child: Text('—')),
      );
    }
    final scene = _scenes[_index];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.journey.title),
        actions: [
          ValueListenableBuilder<bool>(
            valueListenable: SoundService.instance.enabled,
            builder: (context, enabled, _) {
              return IconButton(
                tooltip: enabled ? ui.soundOff : ui.soundOn,
                icon: Icon(enabled ? Icons.volume_up : Icons.volume_off),
                onPressed: () => SoundService.instance.toggle(),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _ProgressSegments(total: _scenes.length, current: _index),
          Expanded(
            child: GestureDetector(
              // RTL: swipe right = forward, swipe left = back.
              onHorizontalDragEnd: (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity > 300) {
                  _goNext();
                } else if (velocity < -300) {
                  _goPrevious();
                }
              },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 450),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final begin = Offset(_forward ? -0.08 : 0.08, 0);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(begin: begin, end: Offset.zero)
                          .animate(animation),
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.98, end: 1)
                            .animate(animation),
                        child: child,
                      ),
                    ),
                  );
                },
                child: _SceneView(
                  key: ValueKey<String>(scene.id),
                  scene: scene,
                  ui: ui,
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: _isFirst ? null : _goPrevious,
                    icon: const Icon(Icons.arrow_back),
                    label: Text(ui.previous),
                  ),
                  const Spacer(),
                  Text('${_index + 1} / ${_scenes.length}'),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: _goNext,
                    icon: Icon(_isLast ? Icons.check : Icons.arrow_forward),
                    label: Text(_isLast ? ui.finish : ui.next),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressSegments extends StatelessWidget {
  const _ProgressSegments({required this.total, required this.current});

  final int total;
  final int current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                height: 5,
                decoration: BoxDecoration(
                  color: i <= current
                      ? scheme.primary
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            if (i < total - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _SceneView extends StatelessWidget {
  const _SceneView({super.key, required this.scene, required this.ui});

  final LessonScene scene;
  final UiStrings ui;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var order = 0;
    Widget staggered(Widget child) => _FadeSlideIn(order: order++, child: child);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        staggered(AnimatedVisual(variant: scene.visual)),
        const SizedBox(height: 24),
        staggered(
          Text(
            scene.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 12),
        staggered(
          Text(
            scene.body,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.95),
          ),
        ),
        if (scene.verse != null) ...[
          const SizedBox(height: 18),
          staggered(VerseCard(verse: scene.verse!, sourcesLabel: ui.sources)),
        ],
        if (scene.interaction != null) ...[
          const SizedBox(height: 18),
          staggered(
            _InteractionView(
              key: ValueKey<String>('interaction-${scene.id}'),
              interaction: scene.interaction!,
              ui: ui,
            ),
          ),
        ],
      ],
    );
  }
}

/// Staggered fade/slide entrance for scene elements.
class _FadeSlideIn extends StatelessWidget {
  const _FadeSlideIn({required this.order, required this.child});

  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final start = math.min(order * 0.16, 0.64);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 750),
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _InteractionView extends StatelessWidget {
  const _InteractionView({
    super.key,
    required this.interaction,
    required this.ui,
  });

  final Interaction interaction;
  final UiStrings ui;

  @override
  Widget build(BuildContext context) {
    switch (interaction.type) {
      case 'quiz':
        return _QuizView(interaction: interaction);
      case 'counter':
        return _CounterView(interaction: interaction);
      case 'reveal':
      default:
        return _RevealView(interaction: interaction, ui: ui);
    }
  }
}

class _RevealView extends StatefulWidget {
  const _RevealView({required this.interaction, required this.ui});

  final Interaction interaction;
  final UiStrings ui;

  @override
  State<_RevealView> createState() => _RevealViewState();
}

class _RevealViewState extends State<_RevealView> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      elevation: 0,
      color: scheme.secondaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          SoundService.instance.playClick();
          setState(() => _revealed = !_revealed);
        },
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.touch_app_outlined, color: scheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.interaction.prompt,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.7,
                      ),
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: _revealed
                    ? Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text(
                          widget.interaction.revealText,
                          style:
                              theme.textTheme.bodyLarge?.copyWith(height: 1.95),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          widget.ui.tapToReveal,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuizView extends StatefulWidget {
  const _QuizView({required this.interaction});

  final Interaction interaction;

  @override
  State<_QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<_QuizView> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final interaction = widget.interaction;
    final answered = _selected != null;
    final correct = _selected == interaction.correctIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          interaction.prompt,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < interaction.options.length; i++) ...[
          _QuizOption(
            label: interaction.options[i],
            state: !answered
                ? _OptionState.idle
                : i == interaction.correctIndex
                    ? _OptionState.correct
                    : i == _selected
                        ? _OptionState.wrong
                        : _OptionState.idle,
            onTap: () {
              SoundService.instance.playClick();
              setState(() => _selected = i);
            },
          ),
          const SizedBox(height: 10),
        ],
        AnimatedSize(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: answered
              ? Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: correct
                        ? scheme.primaryContainer
                        : scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        correct
                            ? Icons.check_circle_outline
                            : Icons.lightbulb_outline,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          correct
                              ? interaction.feedbackCorrect
                              : interaction.feedbackWrong,
                          style:
                              theme.textTheme.bodyLarge?.copyWith(height: 1.9),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

enum _OptionState { idle, correct, wrong }

class _QuizOption extends StatelessWidget {
  const _QuizOption({
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final background = switch (state) {
      _OptionState.correct => scheme.primaryContainer,
      _OptionState.wrong => scheme.errorContainer,
      _OptionState.idle => scheme.surface,
    };
    final border = switch (state) {
      _OptionState.correct => scheme.primary,
      _OptionState.wrong => scheme.error,
      _OptionState.idle => scheme.outlineVariant,
    };
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: state == _OptionState.idle ? 1 : 1.6),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.7),
                ),
              ),
              if (state == _OptionState.correct)
                Icon(Icons.check_circle, color: scheme.primary),
              if (state == _OptionState.wrong)
                Icon(Icons.refresh, color: scheme.error),
            ],
          ),
        ),
      ),
    );
  }
}

class _CounterView extends StatefulWidget {
  const _CounterView({required this.interaction});

  final Interaction interaction;

  @override
  State<_CounterView> createState() => _CounterViewState();
}

class _CounterViewState extends State<_CounterView> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final target = widget.interaction.target;
    final done = target > 0 && _count >= target;

    return Column(
      children: [
        Text(
          widget.interaction.prompt,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.8,
          ),
        ),
        const SizedBox(height: 18),
        GestureDetector(
          onTap: () {
            if (done) return;
            SoundService.instance.playClick();
            setState(() => _count++);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? scheme.primary : scheme.primaryContainer,
              border: Border.all(color: scheme.primary, width: 2),
            ),
            child: Center(
              child: Text(
                done ? '✓' : '$_count',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: done ? scheme.onPrimary : scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < target; i++) ...[
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _count
                      ? scheme.primary
                      : scheme.surfaceContainerHighest,
                ),
              ),
              if (i < target - 1) const SizedBox(width: 8),
            ],
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          child: done
              ? Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    widget.interaction.doneText,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.9),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
