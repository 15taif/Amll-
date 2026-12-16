import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/brand.dart';

/// Kinetic typography: words appear one by one like a calm video caption,
/// with the current word highlighted in brand gold.
///
/// Tapping completes the reveal instantly. When [animate] is false (reduced
/// motion) the full text is shown immediately. [onCompleted] fires once the
/// whole text is visible, whether by timing or by tap.
class KineticText extends StatefulWidget {
  const KineticText({
    super.key,
    required this.text,
    required this.style,
    this.animate = true,
    this.wordInterval = const Duration(milliseconds: 300),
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

  /// Reports reveal progress in [0, 1] as words appear, so the glowing
  /// bead arc can fill in step with the words.
  final ValueChanged<double>? onProgress;

  /// Colour of the current word; defaults to brand gold-dark. Dark scenes
  /// pass a luminous gold instead.
  final Color? highlightColor;
  final TextAlign textAlign;

  @override
  State<KineticText> createState() => KineticTextState();
}

class KineticTextState extends State<KineticText> {
  late final List<String> _words;
  int _visible = 0;
  Timer? _timer;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _words = widget.text.trim().split(RegExp(r'\s+'));
    if (widget.animate && _words.length > 1) {
      _visible = 1;
      _timer = Timer.periodic(widget.wordInterval, (_) => _advance());
    } else {
      _visible = _words.length;
      WidgetsBinding.instance.addPostFrameCallback((_) => _complete());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _reportProgress());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _reportProgress() {
    if (_words.isEmpty) return;
    widget.onProgress?.call((_visible / _words.length).clamp(0, 1));
  }

  void _advance() {
    if (!mounted) return;
    if (_visible >= _words.length) {
      _timer?.cancel();
      _complete();
      return;
    }
    setState(() => _visible++);
    _reportProgress();
    if (_visible >= _words.length) {
      _timer?.cancel();
      // Keep the last word highlighted briefly, then settle.
      Timer(const Duration(milliseconds: 650), () {
        if (mounted) {
          setState(() {});
          _complete();
        }
      });
    }
  }

  void _complete() {
    if (_completed) return;
    _completed = true;
    widget.onCompleted?.call();
  }

  /// Reveal the whole text now (tap / accessibility shortcut).
  void completeNow() {
    _timer?.cancel();
    if (_visible < _words.length) {
      setState(() => _visible = _words.length);
    }
    _reportProgress();
    _complete();
  }

  bool get isComplete => _visible >= _words.length;

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.style.color ?? Theme.of(context).colorScheme.onSurface;
    final spans = <TextSpan>[];
    for (var i = 0; i < _words.length; i++) {
      final shown = i < _visible;
      final current = shown && i == _visible - 1 && !isComplete;
      spans.add(
        TextSpan(
          text: i == 0 ? _words[i] : ' ${_words[i]}',
          style: widget.style.copyWith(
            color: !shown
                ? baseColor.withAlpha(0)
                : current
                    ? (widget.highlightColor ?? Brand.goldDark)
                    : baseColor,
            fontWeight: current ? FontWeight.w800 : widget.style.fontWeight,
          ),
        ),
      );
    }
    return Semantics(
      label: widget.text,
      child: GestureDetector(
        onTap: completeNow,
        child: RichText(
          textAlign: widget.textAlign,
          text: TextSpan(children: spans),
        ),
      ),
    );
  }
}
