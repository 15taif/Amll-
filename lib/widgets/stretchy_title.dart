import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A title that stretches elastically while pressed, as Marco asked:
/// «الخطوط في العناوين تكون تتفاعل مع الضغط مثلا تتمدد».
///
/// Pressing scales the text horizontally (up to [stretch], ~1.15) with
/// a slight vertical squash; releasing lets it spring back with a
/// gentle elastic overshoot. The stretch is a paint-time transform
/// only — layout never moves, and no letter-spacing is applied
/// because letter-spacing would disconnect Arabic letterforms.
///
/// Interaction details:
/// - Uses a [Listener], not a gesture recognizer, so it never steals
///   the tap from an ancestor (lesson tap-to-advance, dhikr
///   tap-anywhere-to-count, card InkWell all still fire).
/// - [onTap], when given, fires on pointer-up, optionally after
///   [tapDelay] so the stretch is visible before navigation.
/// - Reduced motion (`MediaQuery.disableAnimations`) disables the
///   stretch and the delay entirely; the title is then plain text.
/// - Semantics: with [onTap] the title is a button with its text as
///   label; without it, it stays ordinary readable text.
class StretchyTitle extends StatefulWidget {
  const StretchyTitle({
    super.key,
    required this.text,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.onTap,
    this.tapDelay = Duration.zero,
    this.stretch = 1.15,
    this.alignment = Alignment.center,
    this.haptic = true,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  /// Optional action on release (e.g. open the journey). Ancestor
  /// gestures still fire independently of this callback.
  final VoidCallback? onTap;

  /// Pause before [onTap] so the stretch can be seen; skipped under
  /// reduced motion.
  final Duration tapDelay;

  /// Horizontal scale while fully pressed.
  final double stretch;

  /// Anchor the stretch grows from. In RTL, start-aligned titles
  /// usually want [Alignment.centerRight] so they expand into the
  /// empty space instead of over the screen edge.
  final Alignment alignment;

  /// Light haptic tick when the press begins.
  final bool haptic;

  @override
  State<StretchyTitle> createState() => _StretchyTitleState();
}

class _StretchyTitleState extends State<StretchyTitle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  Timer? _tapTimer;
  bool _pressed = false;

  @override
  void dispose() {
    _tapTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  bool get _reducedMotion => MediaQuery.of(context).disableAnimations;

  void _pressDown() {
    if (_reducedMotion) return;
    _pressed = true;
    if (widget.haptic) HapticFeedback.selectionClick();
    _controller.animateTo(
      1,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
    );
  }

  void _pressEnd({required bool completed}) {
    if (!_reducedMotion && _pressed) {
      _pressed = false;
      // Spring back with a calm elastic overshoot past rest.
      _controller.animateBack(
        0,
        duration: const Duration(milliseconds: 520),
        curve: Curves.elasticOut,
      );
    }
    if (!completed || widget.onTap == null) return;
    if (_reducedMotion || widget.tapDelay == Duration.zero) {
      widget.onTap!();
    } else {
      _tapTimer?.cancel();
      _tapTimer = Timer(widget.tapDelay, () {
        if (mounted) widget.onTap?.call();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final scaleX = 1 + (widget.stretch - 1) * t;
        final scaleY = 1 - 0.035 * t;
        return Transform(
          alignment: widget.alignment,
          transform: Matrix4.diagonal3Values(scaleX, scaleY, 1),
          child: child,
        );
      },
      child: Text(
        widget.text,
        style: widget.style,
        textAlign: widget.textAlign,
        maxLines: widget.maxLines,
        overflow: widget.overflow,
      ),
    );

    final interactive = Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _pressDown(),
      onPointerUp: (_) => _pressEnd(completed: true),
      onPointerCancel: (_) => _pressEnd(completed: false),
      child: title,
    );

    if (widget.onTap == null) return interactive;
    return Semantics(
      button: true,
      label: widget.text,
      onTap: widget.onTap,
      child: ExcludeSemantics(child: interactive),
    );
  }
}
