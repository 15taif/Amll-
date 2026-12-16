import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../theme/brand.dart';

/// Jelly slider (phase 7): a glass track with a soft blob thumb that
/// stretches and squashes while dragged, then wobbles back with a
/// calm spring on release — like the elastic sliders in Marco's
/// reference videos, tuned quiet for this app.
///
/// RTL aware (minimum at the right in Arabic, like Material sliders),
/// tap-to-jump, drag with velocity-aware stretch, haptic ticks at
/// the ends, full slider semantics for screen readers, and no wobble
/// under reduced motion.
class JellySlider extends StatefulWidget {
  const JellySlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
    this.semanticLabel,
    this.valueLabel,
    this.activeColor,
    this.height = 46,
  });

  /// 0..1.
  final double value;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;
  final String? semanticLabel;

  /// Spoken value for screen readers (e.g. «٦٠٪» or a phase name).
  final String? valueLabel;
  final Color? activeColor;
  final double height;

  @override
  State<JellySlider> createState() => _JellySliderState();
}

class _JellySliderState extends State<JellySlider>
    with SingleTickerProviderStateMixin {
  /// Blob deformation: 1 = rest, >1 stretched wide, <1 squashed.
  late final AnimationController _blob = AnimationController(
    vsync: this,
    lowerBound: 0.72,
    upperBound: 1.45,
    value: 1,
  );

  bool _dragging = false;
  double _lastFraction = 0;
  bool _atEnd = false;

  @override
  void dispose() {
    _blob.dispose();
    super.dispose();
  }

  double _fractionAt(double dx, double width, bool rtl) {
    final raw = (dx / width).clamp(0.0, 1.0);
    return rtl ? 1 - raw : raw;
  }

  void _update(double fraction, {required bool fromDrag}) {
    final reduced = MediaQuery.of(context).disableAnimations;
    final velocity = (fraction - _lastFraction).abs();
    _lastFraction = fraction;
    if (!reduced) {
      // Faster drags stretch the blob more, capped for calm.
      final stretch = 1.14 + math.min(velocity * 2.4, 0.26);
      _blob.animateTo(
        stretch,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutCubic,
      );
    }
    final atEnd = fraction <= 0.001 || fraction >= 0.999;
    if (atEnd && !_atEnd && fromDrag) {
      HapticFeedback.selectionClick();
    }
    _atEnd = atEnd;
    widget.onChanged(fraction);
  }

  void _release() {
    _dragging = false;
    final reduced = MediaQuery.of(context).disableAnimations;
    if (reduced) {
      _blob.value = 1;
    } else {
      // Jelly wobble: under-damped spring overshoots and settles.
      final simulation = SpringSimulation(
        const SpringDescription(mass: 1, stiffness: 210, damping: 9.5),
        _blob.value,
        1,
        0,
      );
      _blob.animateWith(simulation);
    }
    widget.onChangeEnd?.call(widget.value);
  }

  void _step(double delta) {
    final next = (widget.value + delta).clamp(0.0, 1.0);
    HapticFeedback.selectionClick();
    widget.onChanged(next);
    widget.onChangeEnd?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final active = widget.activeColor ?? Brand.gold;
    final fraction = widget.value.clamp(0.0, 1.0);
    final percent = '${(fraction * 100).round()}%';

    return Semantics(
      slider: true,
      label: widget.semanticLabel,
      value: widget.valueLabel ?? percent,
      increasedValue:
          '${((fraction + 0.1).clamp(0, 1) * 100).round()}%',
      decreasedValue:
          '${((fraction - 0.1).clamp(0, 1) * 100).round()}%',
      onIncrease: () => _step(0.1),
      onDecrease: () => _step(-0.1),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          const thumbRest = 34.0;
          final travel = math.max(0.0, width - thumbRest);
          final thumbCenter = thumbRest / 2 + fraction * travel;
          // Physical left edge of the thumb centre, RTL mirrored.
          final physicalCenter = rtl ? width - thumbCenter : thumbCenter;
          final fillWidth = thumbRest / 2 + fraction * travel;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) {
              _dragging = true;
              _lastFraction = fraction;
              _update(
                _fractionAt(details.localPosition.dx, width, rtl),
                fromDrag: false,
              );
            },
            onTapUp: (_) => _release(),
            onTapCancel: _release,
            onHorizontalDragStart: (details) {
              _dragging = true;
              _lastFraction = fraction;
            },
            onHorizontalDragUpdate: (details) => _update(
              _fractionAt(details.localPosition.dx, width, rtl),
              fromDrag: true,
            ),
            onHorizontalDragEnd: (_) => _release(),
            onHorizontalDragCancel: _release,
            child: SizedBox(
              height: widget.height,
              width: width,
              child: AnimatedBuilder(
                animation: _blob,
                builder: (context, _) {
                  final stretch = _blob.value;
                  final thumbWidth = thumbRest * stretch;
                  final thumbHeight = 26 / math.sqrt(stretch);
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Glass track.
                      Positioned(
                        left: 0,
                        right: 0,
                        top: (widget.height - 12) / 2,
                        height: 12,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            color: dark
                                ? Colors.white.withAlpha(30)
                                : Brand.tealDark.withAlpha(24),
                            border: Border.all(
                              color: Colors.white.withAlpha(dark ? 52 : 110),
                              width: 0.8,
                            ),
                          ),
                        ),
                      ),
                      // Luminous fill from the start edge.
                      Positioned(
                        left: rtl ? null : 0,
                        right: rtl ? 0 : null,
                        top: (widget.height - 12) / 2,
                        width: fillWidth,
                        height: 12,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: LinearGradient(
                              colors: [
                                active.withAlpha(190),
                                Brand.goldLight.withAlpha(235),
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: active.withAlpha(120),
                                blurRadius: 10,
                                spreadRadius: -2,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Jelly blob thumb: glassy, luminous edge, soft
                      // highlight, stretches with drag velocity.
                      Positioned(
                        left: physicalCenter - thumbWidth / 2,
                        top: (widget.height - thumbHeight) / 2,
                        width: thumbWidth,
                        height: thumbHeight,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withAlpha(_dragging ? 235 : 215),
                                Brand.goldLight.withAlpha(225),
                                active.withAlpha(215),
                              ],
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                            ),
                            border: Border.all(
                              color: Colors.white.withAlpha(220),
                              width: 1.1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: active.withAlpha(_dragging ? 150 : 100),
                                blurRadius: _dragging ? 18 : 12,
                                spreadRadius: -3,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Align(
                            alignment: const Alignment(0, -0.55),
                            child: Container(
                              width: thumbWidth * 0.42,
                              height: 3.5,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                color: Colors.white.withAlpha(190),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
