import 'package:flutter/material.dart';

import '../theme/brand.dart';

/// Kinetic typography (phase 5, smoother): words flow in one by one
/// like a calm video caption — each word fades, rises a few pixels
/// and settles from a slight scale, while a soft gold glow travels
/// from word to word without jumping: the current word glows, then
/// the glow hands over smoothly as the next word arrives.
///
/// Driven by one continuous [AnimationController], so the reveal is
/// frame-smooth rather than timer-stepped. Tapping completes the
/// reveal instantly. When [animate] is false (reduced motion) the
/// full text is shown immediately. [onCompleted] fires once the
/// whole text is visible, whether by timing or by tap.
class KineticText extends StatefulWidget {
  const KineticText({
    super.key,
    required this.text,
    required this.style,
    this.animate = true,
    this.wordInterval = const Duration(milliseconds: 280),
    this.onCompleted,
    this.onProgress,
    this.highlightColor,
    this.textAlign = TextAlign.start,
  });

  final String text;
  final TextStyle style;
  final bool animate;
  final Duration wordInterval;
  final VoidCallback? onCompleted;

  /// Reports reveal progress in [0, 1] as words appear, so the fine
  /// thread of light can advance in step with the words.
  final ValueChanged<double>? onProgress;

  /// Colour of the glowing current word; defaults to brand gold-dark.
  /// Dark scenes pass a luminous gold instead.
  final Color? highlightColor;
  final TextAlign textAlign;

  @override
  State<KineticText> createState() => KineticTextState();
}

class KineticTextState extends State<KineticText>
    with SingleTickerProviderStateMixin {
  late final List<String> _words;
  late final AnimationController _controller;
  bool _completed = false;
  double _lastReported = -1;

  @override
  void initState() {
    super.initState();
    _words = widget.text.trim().split(RegExp(r'\s+'));
    final total = widget.wordInterval * _words.length +
        const Duration(milliseconds: 520);
    _controller = AnimationController(vsync: this, duration: total)
      ..addListener(_reportProgress)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _complete();
      });
    if (widget.animate && _words.length > 1) {
      _controller.forward();
    } else {
      _controller.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _reportProgress();
        _complete();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _reportProgress() {
    final progress = _controller.value.clamp(0.0, 1.0);
    if ((progress - _lastReported).abs() < 0.01 && progress < 1) return;
    _lastReported = progress;
    widget.onProgress?.call(progress);
  }

  void _complete() {
    if (_completed) return;
    _completed = true;
    widget.onCompleted?.call();
  }

  /// Reveal the whole text now (tap / accessibility shortcut).
  void completeNow() {
    if (_controller.value < 1) {
      // A quick settle instead of a hard cut, unless reduced motion.
      if (widget.animate) {
        _controller.animateTo(
          1,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        );
      } else {
        _controller.value = 1;
      }
    }
    _reportProgress();
    if (!widget.animate) _complete();
  }

  bool get isComplete => _controller.value >= 1;

  @override
  Widget build(BuildContext context) {
    final baseColor =
        widget.style.color ?? Theme.of(context).colorScheme.onSurface;
    final highlight = widget.highlightColor ?? Brand.goldDark;
    return Semantics(
      label: widget.text,
      child: GestureDetector(
        onTap: completeNow,
        child: ExcludeSemantics(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final flow = _controller.value * _words.length;
              return Wrap(
                alignment: widget.textAlign == TextAlign.center
                    ? WrapAlignment.center
                    : WrapAlignment.start,
                spacing: 7,
                runSpacing: 2,
                children: [
                  for (var i = 0; i < _words.length; i++)
                    _word(i, flow, baseColor, highlight),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _word(int index, double flow, Color baseColor, Color highlight) {
    // This word's own entrance: 0 before its turn, 1 once settled.
    final entrance = Curves.easeOutCubic.transform(
      (flow - index).clamp(0.0, 1.0),
    );
    // Glow handover: strongest just after the word lands, fading as
    // the following words arrive — no colour jump between words.
    final glow = entrance <= 0
        ? 0.0
        : (1.6 - (flow - index)).clamp(0.0, 1.0) * entrance;
    final color = Color.lerp(baseColor, highlight, glow)!;
    return Opacity(
      opacity: entrance,
      child: Transform.translate(
        offset: Offset(0, 12 * (1 - entrance)),
        child: Transform.scale(
          scale: 0.92 + 0.08 * entrance + 0.03 * glow,
          child: Text(
            _words[index],
            style: widget.style.copyWith(
              color: color,
              fontWeight:
                  glow > 0.45 ? FontWeight.w800 : widget.style.fontWeight,
              shadows: [
                ...?widget.style.shadows,
                if (glow > 0.05)
                  Shadow(
                    color: highlight.withAlpha((150 * glow).round()),
                    blurRadius: 16 * glow,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
