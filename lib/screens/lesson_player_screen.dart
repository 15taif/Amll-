import 'dart:async';

import 'package:flutter/material.dart';

import '../models/content.dart';
import '../services/narration_service.dart';
import '../services/progress_service.dart';
import '../services/sound_service.dart';
import '../theme/brand.dart';
import '../widgets/animated_visual.dart';
import '../widgets/bead_arc.dart';
import '../widgets/kinetic_text.dart';
import '../widgets/opening_moments.dart';
import '../widgets/stretchy_title.dart';

/// Animated lesson player as a calm, dark, luminous video experience,
/// in the spirit of the reference Marco sent: a night nature backdrop
/// (sea, starry sky, oasis or underwater light, per journey) drawn in
/// code, large elegant words appearing one by one at the top, a glowing
/// pearl bead arc filling bead by bead with the words and scenes, a
/// simple circular counter in the middle, and small information at the
/// bottom. Few elements, soft light on darkness. Scenes stay dark in
/// both app themes, like a video.
///
/// - Optional auto-play: scenes advance on a reading-time estimate, or
///   right after the voice-over finishes when narration is on.
///   Interactions pause auto-play until the user answers.
/// - Optional Arabic voice-over (device TTS) and calm nature sound
///   (never music), each with a clear toggle; reduced-motion support.
/// - Tapping the scene completes the words, then advances.
class LessonPlayerScreen extends StatefulWidget {
  const LessonPlayerScreen({
    super.key,
    required this.journey,
    required this.ui,
    this.initialIndex = 0,
  });

  final Journey journey;
  final UiStrings ui;

  /// Scene to open at (used by «continue where you left off»).
  final int initialIndex;

  @override
  State<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  int _index = 0;
  bool _forward = true;
  bool _autoPlay = false;
  bool _paused = false;
  bool _narration = false;
  bool _motion = true;
  bool _motionInitialised = false;
  int _replay = 0;
  int _sceneToken = 0;
  bool _textDone = false;
  bool _showCompletion = false;
  bool _interactionDone = false;
  double _wordProgress = 0;
  Timer? _advanceTimer;
  final GlobalKey<KineticTextState> _kineticKey =
      GlobalKey<KineticTextState>();

  List<LessonScene> get _scenes => widget.journey.scenes;
  bool get _isFirst => _index == 0;
  bool get _isLast => _index >= _scenes.length - 1;
  LessonScene get _scene => _scenes[_index];

  /// Overall lesson progress: finished scenes plus the words revealed in
  /// the current scene, driving the glowing bead arc.
  double get _lessonProgress {
    if (_scenes.isEmpty) return 0;
    return ((_index + _wordProgress) / _scenes.length).clamp(0, 1);
  }

  /// Natural backdrop per journey, in our own identity. Phase 4:
  /// basics walks the night coast, ethics climbs the green hill, and
  /// the Qur'an journey rests in the glowing flower field.
  String get _backdrop {
    switch (widget.journey.id) {
      case 'jesus-mary':
        return 'sky';
      case 'ethics':
        return 'hill';
      case 'quran-journey':
        return 'flowers';
      case 'prayer-journey':
      case 'muhammad-mercy':
        return 'sky';
      case 'basics':
      default:
        return 'coast';
    }
  }

  /// Reading-time estimate for auto-play when narration is off.
  Duration get _sceneDuration {
    final words = _scene.body.trim().split(RegExp(r'\s+')).length +
        (_scene.verse?.text.trim().split(RegExp(r'\s+')).length ?? 0);
    final millis = 3500 + words * 430;
    return Duration(milliseconds: millis.clamp(6000, 16000));
  }

  @override
  void initState() {
    super.initState();
    if (_scenes.isNotEmpty) {
      _index = widget.initialIndex.clamp(0, _scenes.length - 1);
      ProgressService.instance.recordSceneReached(widget.journey.id, _index);
    }
    if (SoundService.instance.enabled.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        SoundService.instance.turnOn();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_motionInitialised) {
      _motionInitialised = true;
      // Respect the system reduced-motion setting from the start.
      _motion = !MediaQuery.of(context).disableAnimations;
    }
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
    NarrationService.instance.stop();
    SoundService.instance.stopAmbient();
    super.dispose();
  }

  void _beginScene() {
    _sceneToken++;
    _textDone = false;
    _wordProgress = _motion ? 0 : 1;
    _interactionDone = _scene.interaction == null;
    _advanceTimer?.cancel();
    if (_narration && !_paused) {
      _speakCurrent();
    } else if (_autoPlay && !_paused) {
      _scheduleAdvance(_sceneDuration);
    }
  }

  void _speakCurrent() {
    final token = _sceneToken;
    NarrationService.instance.speakScene(_scene).then((_) {
      if (!mounted || token != _sceneToken || _paused) return;
      if (_autoPlay && _interactionDone) {
        _scheduleAdvance(const Duration(milliseconds: 1400));
      }
    });
  }

  void _scheduleAdvance(Duration delay) {
    _advanceTimer?.cancel();
    if (!_autoPlay || _paused) return;
    _advanceTimer = Timer(delay, () {
      if (mounted && _autoPlay && !_paused) _goNext(auto: true);
    });
  }

  void _onWordProgress(double progress) {
    if (!mounted) return;
    if ((progress - _wordProgress).abs() < 0.001) return;
    setState(() => _wordProgress = progress);
  }

  void _onTextCompleted() {
    if (_textDone) return;
    _textDone = true;
    _wordProgress = 1;
    if (mounted) setState(() {});
    // With narration, advancement waits for the voice to finish instead.
    if (_autoPlay && !_narration && _interactionDone) {
      _scheduleAdvance(const Duration(milliseconds: 2600));
    }
  }

  void _onInteractionCompleted() {
    if (_interactionDone) return;
    _interactionDone = true;
    if (_autoPlay && !_paused && !NarrationService.instance.speaking.value) {
      _scheduleAdvance(const Duration(milliseconds: 2800));
    }
  }

  /// Tap anywhere on the scene: first complete the words, then advance
  /// once any interaction has been answered.
  void _tapAdvance() {
    if (_showCompletion) return;
    if (!_textDone) {
      _kineticKey.currentState?.completeNow();
      return;
    }
    if (!_interactionDone) return;
    _goNext();
  }

  void _goNext({bool auto = false}) {
    if (!auto) SoundService.instance.playClick();
    _advanceTimer?.cancel();
    NarrationService.instance.stop();
    if (_isLast) {
      ProgressService.instance
          .markJourneyCompleted(widget.journey.id, _scenes.length);
      // Phase 4: geometric shards gather and burst softly around
      // «الله» before leaving; tap to skip. Auto-play and narration
      // are already stopped above.
      setState(() {
        _autoPlay = false;
        _showCompletion = true;
      });
      return;
    }
    setState(() {
      _forward = true;
      _index++;
    });
    ProgressService.instance.recordSceneReached(widget.journey.id, _index);
    _beginScene();
  }

  void _goPrevious() {
    if (_isFirst) return;
    SoundService.instance.playClick();
    _advanceTimer?.cancel();
    NarrationService.instance.stop();
    setState(() {
      _forward = false;
      _index--;
    });
    _beginScene();
  }

  void _togglePlay() {
    SoundService.instance.playClick();
    if (!_autoPlay) {
      setState(() {
        _autoPlay = true;
        _paused = false;
      });
      _beginScene();
    } else if (_paused) {
      setState(() => _paused = false);
      if (_narration) {
        _speakCurrent();
      } else {
        _scheduleAdvance(const Duration(seconds: 4));
      }
    } else {
      setState(() => _paused = true);
      _advanceTimer?.cancel();
      NarrationService.instance.stop();
    }
  }

  void _toggleNarration() {
    setState(() => _narration = !_narration);
    if (_narration) {
      _paused = false;
      _speakCurrent();
    } else {
      NarrationService.instance.stop();
      if (_autoPlay && !_paused && _interactionDone) {
        _scheduleAdvance(const Duration(seconds: 4));
      }
    }
  }

  void _replayScene() {
    SoundService.instance.playClick();
    NarrationService.instance.stop();
    setState(() => _replay++);
    _beginScene();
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
    final scene = _scene;

    return Scaffold(
      backgroundColor: Brand.nightDeep,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _tapAdvance,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Dark luminous nature backdrop, cross-fading between scenes.
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 1150),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final begin = Offset(_forward ? -0.025 : 0.025, 0);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: begin, end: Offset.zero)
                        .animate(animation),
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 1.015, end: 1)
                          .animate(animation),
                      child: child,
                    ),
                  ),
                );
              },
              child: AnimatedVisual(
                key: ValueKey<String>('visual-${scene.id}'),
                variant: scene.visual,
                backdrop: _backdrop,
                fill: true,
                animate: _motion,
              ),
            ),
            // Gentle darkening at the very top and bottom for the bars.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0x66030D18),
                    Colors.transparent,
                    Colors.transparent,
                    Color(0x99030D18),
                  ],
                  stops: [0, 0.18, 0.72, 1],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  _topBar(context, ui),
                  if (_autoPlay && !_paused)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 2, 24, 0),
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey<int>(_sceneToken),
                        tween: Tween<double>(begin: 0, end: 1),
                        duration: _narration
                            ? _sceneDuration + const Duration(seconds: 6)
                            : _sceneDuration,
                        builder: (context, value, _) =>
                            LinearProgressIndicator(
                          value: value,
                          minHeight: 2,
                          color: Brand.goldLight.withAlpha(200),
                          backgroundColor: Brand.cream.withAlpha(36),
                        ),
                      ),
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(28, 10, 28, 6),
                      child: _SceneView(
                        key: ValueKey<String>('${scene.id}-$_replay'),
                        scene: scene,
                        ui: ui,
                        animateText: _motion,
                        textDone: _textDone,
                        kineticKey: _kineticKey,
                        lessonProgress: _lessonProgress,
                        sceneNumber: _index + 1,
                        sceneTotal: _scenes.length,
                        onWordProgress: _onWordProgress,
                        onTextCompleted: _onTextCompleted,
                        onInteractionCompleted: _onInteractionCompleted,
                      ),
                    ),
                  ),
                  _bottomInfo(),
                  _controls(context, ui),
                ],
              ),
            ),
            if (_showCompletion)
              JourneyCompletionBurst(
                journeyTitle: widget.journey.title,
                onDone: () {
                  if (mounted) Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context, UiStrings ui) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Row(
        children: [
          _roundButton(
            icon: Icons.arrow_back,
            tooltip: ui.previous,
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              widget.journey.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Brand.cream.withAlpha(220),
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                shadows: const [
                  Shadow(color: Color(0xAA000000), blurRadius: 8),
                ],
              ),
            ),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: NarrationService.instance.speaking,
            builder: (context, speaking, _) => _roundButton(
              icon: _narration
                  ? (speaking ? Icons.record_voice_over : Icons.voice_over_off)
                  : Icons.record_voice_over_outlined,
              tooltip: _narration ? ui.narrationOff : ui.narrationOn,
              active: _narration,
              onPressed: _toggleNarration,
            ),
          ),
          const SizedBox(width: 6),
          ValueListenableBuilder<bool>(
            valueListenable: SoundService.instance.enabled,
            builder: (context, enabled, _) => _roundButton(
              icon: enabled ? Icons.volume_up : Icons.volume_off,
              tooltip: enabled ? ui.soundOff : ui.soundOn,
              active: enabled,
              onPressed: () => SoundService.instance.toggle(),
            ),
          ),
          const SizedBox(width: 6),
          _roundButton(
            icon: _motion ? Icons.animation : Icons.motion_photos_off_outlined,
            tooltip: _motion ? ui.motionOff : ui.motionOn,
            active: _motion,
            onPressed: () => setState(() => _motion = !_motion),
          ),
        ],
      ),
    );
  }

  Widget _roundButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    bool active = false,
  }) {
    return Material(
      color: active ? Brand.gold : const Color(0x4D030D18),
      shape: CircleBorder(
        side: BorderSide(color: Brand.goldLight.withAlpha(70)),
      ),
      child: IconButton(
        icon: Icon(icon, size: 20),
        color: active ? Brand.tealDark : Brand.cream,
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }

  /// Small quiet information at the bottom, like the reference video.
  Widget _bottomInfo() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 2, 24, 0),
      child: Text(
        '${widget.journey.title}  •  ${_index + 1} / ${_scenes.length}',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Brand.cream.withAlpha(150),
          fontSize: 12.5,
          letterSpacing: 0.6,
          shadows: const [Shadow(color: Color(0xAA000000), blurRadius: 6)],
        ),
      ),
    );
  }

  Widget _controls(BuildContext context, UiStrings ui) {
    final playing = _autoPlay && !_paused;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
      child: Row(
        children: [
          TextButton.icon(
            onPressed: _isFirst ? null : _goPrevious,
            icon: const Icon(Icons.arrow_back),
            label: Text(ui.previous),
            style: TextButton.styleFrom(
              foregroundColor: Brand.cream,
              disabledForegroundColor: Brand.cream.withAlpha(80),
            ),
          ),
          const Spacer(),
          _roundButton(
            icon: Icons.replay,
            tooltip: ui.replayScene,
            onPressed: _replayScene,
          ),
          const SizedBox(width: 12),
          Material(
            color: Brand.gold,
            shape: const CircleBorder(),
            elevation: 6,
            shadowColor: Brand.gold.withAlpha(140),
            child: IconButton(
              iconSize: 30,
              icon: Icon(playing ? Icons.pause : Icons.play_arrow),
              color: Brand.tealDark,
              tooltip: playing ? ui.pauseLesson : ui.playLesson,
              onPressed: _togglePlay,
            ),
          ),
          const Spacer(),
          FilledButton.icon(
            onPressed: () => _goNext(),
            icon: Icon(_isLast ? Icons.check : Icons.arrow_forward),
            label: Text(_isLast ? ui.finish : ui.next),
            style: FilledButton.styleFrom(
              backgroundColor: Brand.cream.withAlpha(28),
              foregroundColor: Brand.cream,
              side: BorderSide(color: Brand.goldLight.withAlpha(110)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SceneView extends StatelessWidget {
  const _SceneView({
    super.key,
    required this.scene,
    required this.ui,
    required this.animateText,
    required this.textDone,
    required this.kineticKey,
    required this.lessonProgress,
    required this.sceneNumber,
    required this.sceneTotal,
    required this.onWordProgress,
    required this.onTextCompleted,
    required this.onInteractionCompleted,
  });

  final LessonScene scene;
  final UiStrings ui;
  final bool animateText;
  final bool textDone;
  final GlobalKey<KineticTextState> kineticKey;
  final double lessonProgress;
  final int sceneNumber;
  final int sceneTotal;
  final ValueChanged<double> onWordProgress;
  final VoidCallback onTextCompleted;
  final VoidCallback onInteractionCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const textShadow = [Shadow(color: Color(0xB3000000), blurRadius: 12)];
    return Column(
      children: [
        const SizedBox(height: 14),
        // Large elegant scene title, like the dhikr text in the
        // reference. It stretches elastically while pressed; the
        // ancestor tap-to-advance gesture still fires.
        StretchyTitle(
          text: scene.title,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontFamily: BrandFonts.heading,
            fontSize: 33,
            color: Brand.cream,
            fontWeight: FontWeight.w700,
            height: 1.6,
            shadows: textShadow,
          ),
        ),
        const SizedBox(height: 16),
        // Words appearing gradually, current word glowing gold.
        KineticText(
          key: kineticKey,
          text: scene.body,
          animate: animateText,
          onProgress: onWordProgress,
          onCompleted: onTextCompleted,
          highlightColor: Brand.goldLight,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
                color: Brand.cream,
                fontWeight: FontWeight.w600,
                height: 2.0,
                shadows: textShadow,
              ) ??
              const TextStyle(
                fontSize: 21,
                height: 2.0,
                color: Brand.cream,
                shadows: textShadow,
              ),
        ),
        if (!textDone && animateText)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              ui.showFullText,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Brand.cream.withAlpha(150),
                shadows: textShadow,
              ),
            ),
          ),
        if (scene.verse != null && textDone) ...[
          const SizedBox(height: 20),
          _FadeSlideIn(child: _VerseLine(verse: scene.verse!, ui: ui)),
        ],
        const SizedBox(height: 26),
        // Glowing bead arc with the simple circular counter in its middle.
        _BeadCounter(
          progress: lessonProgress,
          animate: animateText,
          sceneNumber: sceneNumber,
          sceneTotal: sceneTotal,
        ),
        if (scene.interaction != null && textDone) ...[
          const SizedBox(height: 24),
          _FadeSlideIn(
            child: _InteractionView(
              key: ValueKey<String>('interaction-${scene.id}'),
              interaction: scene.interaction!,
              ui: ui,
              onCompleted: onInteractionCompleted,
            ),
          ),
        ],
        const SizedBox(height: 10),
      ],
    );
  }
}

/// Verse and its source in small quiet type under the scene words,
/// like the source line under the dhikr in the reference.
class _VerseLine extends StatelessWidget {
  const _VerseLine({required this.verse, required this.ui});

  final Verse verse;
  final UiStrings ui;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const textShadow = [Shadow(color: Color(0xB3000000), blurRadius: 10)];
    return Column(
      children: [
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
        Text(
          '﴿${verse.text}﴾',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            fontFamily: BrandFonts.verse,
            fontSize: 21,
            color: Brand.goldLight,
            fontWeight: FontWeight.w700,
            height: 2.05,
            shadows: textShadow,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${ui.sources} • ${verse.reference}',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: Brand.cream.withAlpha(165),
            letterSpacing: 0.4,
            shadows: textShadow,
          ),
        ),
      ],
    );
  }
}

/// Bead arc plus the simple circular counter at its centre.
class _BeadCounter extends StatelessWidget {
  const _BeadCounter({
    required this.progress,
    required this.animate,
    required this.sceneNumber,
    required this.sceneTotal,
  });

  final double progress;
  final bool animate;
  final int sceneNumber;
  final int sceneTotal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = (MediaQuery.of(context).size.width * 0.62).clamp(200.0, 260.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          BeadArc(progress: progress, animate: animate, size: size),
          // Circular counter: thin glowing ring, scene number inside.
          SizedBox(
            width: size * 0.46,
            height: size * 0.46,
            child: Stack(
              alignment: Alignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: progress.clamp(0, 1)),
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => CircularProgressIndicator(
                    value: value,
                    strokeWidth: 2.4,
                    color: Brand.goldLight.withAlpha(230),
                    backgroundColor: Brand.cream.withAlpha(36),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$sceneNumber',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontFamily: BrandFonts.ui,
                        color: Brand.cream,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                        shadows: const [
                          Shadow(color: Color(0xB3000000), blurRadius: 10),
                        ],
                      ),
                    ),
                    Text(
                      '/ $sceneTotal',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Brand.cream.withAlpha(170),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Gentle fade/slide entrance for verse and interaction blocks.
class _FadeSlideIn extends StatelessWidget {
  const _FadeSlideIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Dark glass surface for interactions, so they sit quietly on the scene.
BoxDecoration _glassDecoration({Color? border}) {
  return BoxDecoration(
    color: const Color(0x59030D18),
    borderRadius: BorderRadius.circular(22),
    border: Border.all(color: border ?? Brand.goldLight.withAlpha(80)),
  );
}

class _InteractionView extends StatelessWidget {
  const _InteractionView({
    super.key,
    required this.interaction,
    required this.ui,
    required this.onCompleted,
  });

  final Interaction interaction;
  final UiStrings ui;
  final VoidCallback onCompleted;

  @override
  Widget build(BuildContext context) {
    switch (interaction.type) {
      case 'quiz':
        return _QuizView(interaction: interaction, onCompleted: onCompleted);
      case 'counter':
        return _CounterView(interaction: interaction, onCompleted: onCompleted);
      case 'reveal':
      default:
        return _RevealView(interaction: interaction, ui: ui, onCompleted: onCompleted);
    }
  }
}

class _RevealView extends StatefulWidget {
  const _RevealView({required this.interaction, required this.ui, required this.onCompleted});

  final Interaction interaction;
  final UiStrings ui;
  final VoidCallback onCompleted;

  @override
  State<_RevealView> createState() => _RevealViewState();
}

class _RevealViewState extends State<_RevealView> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: _glassDecoration(),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          SoundService.instance.playClick();
          setState(() => _revealed = !_revealed);
          if (_revealed) widget.onCompleted();
        },
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.touch_app_outlined, color: Brand.goldLight),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.interaction.prompt,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Brand.cream,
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
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: Brand.cream,
                            height: 1.95,
                          ),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          widget.ui.tapToReveal,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Brand.cream.withAlpha(170),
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
  const _QuizView({required this.interaction, required this.onCompleted});

  final Interaction interaction;
  final VoidCallback onCompleted;

  @override
  State<_QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<_QuizView> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final interaction = widget.interaction;
    final answered = _selected != null;
    final correct = _selected == interaction.correctIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          interaction.prompt,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            color: Brand.cream,
            fontWeight: FontWeight.w700,
            height: 1.7,
            shadows: const [Shadow(color: Color(0xB3000000), blurRadius: 10)],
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
              widget.onCompleted();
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
                  decoration: _glassDecoration(
                    border: correct
                        ? Brand.goldLight.withAlpha(170)
                        : Brand.cream.withAlpha(80),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        correct
                            ? Icons.check_circle_outline
                            : Icons.lightbulb_outline,
                        color: Brand.goldLight,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          correct
                              ? interaction.feedbackCorrect
                              : interaction.feedbackWrong,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: Brand.cream,
                            height: 1.9,
                          ),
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
    final background = switch (state) {
      _OptionState.correct => Brand.teal.withAlpha(120),
      _OptionState.wrong => const Color(0xFF5A2320).withAlpha(150),
      _OptionState.idle => const Color(0x59030D18),
    };
    final border = switch (state) {
      _OptionState.correct => Brand.goldLight,
      _OptionState.wrong => const Color(0xFFE0A39A),
      _OptionState.idle => Brand.goldLight.withAlpha(80),
    };
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: state == _OptionState.idle ? 1 : 1.6),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Brand.cream,
                    height: 1.7,
                  ),
                ),
              ),
              if (state == _OptionState.correct)
                const Icon(Icons.check_circle, color: Brand.goldLight),
              if (state == _OptionState.wrong)
                const Icon(Icons.refresh, color: Color(0xFFE0A39A)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CounterView extends StatefulWidget {
  const _CounterView({required this.interaction, required this.onCompleted});

  final Interaction interaction;
  final VoidCallback onCompleted;

  @override
  State<_CounterView> createState() => _CounterViewState();
}

class _CounterViewState extends State<_CounterView> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final target = widget.interaction.target;
    final done = target > 0 && _count >= target;

    return Column(
      children: [
        Text(
          widget.interaction.prompt,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            color: Brand.cream,
            fontWeight: FontWeight.w700,
            height: 1.8,
            shadows: const [Shadow(color: Color(0xB3000000), blurRadius: 10)],
          ),
        ),
        const SizedBox(height: 18),
        GestureDetector(
          onTap: () {
            if (done) return;
            SoundService.instance.playClick();
            setState(() => _count++);
            if (target > 0 && _count >= target) widget.onCompleted();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 116,
            height: 116,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? Brand.gold : const Color(0x59030D18),
              border: Border.all(color: Brand.goldLight, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Brand.gold.withAlpha(done ? 150 : 70),
                  blurRadius: 26,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Text(
                done ? '✓' : '$_count',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontFamily: BrandFonts.ui,
                  color: done ? Brand.tealDark : Brand.cream,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Miniature pearl beads filling with each tap, echoing the arc.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < target; i++) ...[
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: i == _count - 1 ? 13 : 10,
                height: i == _count - 1 ? 13 : 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _count
                      ? Brand.pearl
                      : Brand.cream.withAlpha(50),
                  boxShadow: i < _count
                      ? [
                          BoxShadow(
                            color: Brand.goldLight.withAlpha(140),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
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
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Brand.cream,
                      height: 1.9,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
