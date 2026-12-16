import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Liquid-glass edge layer (phase 8): Marco asked why the glass does
/// not move like iPhone glass. Native iOS glass refracts the backdrop
/// at its rim; Flutter 3.24 cannot run a fragment shader over the
/// backdrop, so this layer paints the recognisable part — a bright
/// refracting rim with faint chromatic fringing and a travelling
/// specular sweep (shaders/liquid_glass.frag) — over the existing
/// BackdropFilter blur. It is a close visual approximation, not
/// native iOS Liquid Glass.
///
/// Cost control: only floating surfaces (nav capsule and lens, pill
/// and icon buttons, sheets, gold buttons) carry this layer; list
/// cards keep layered translucency plus jelly press deformation.
/// One shared clock drives every sweep at ~30 fps. If the shader
/// fails to load, or reduced motion is on, a static gradient rim is
/// painted instead — the surface never breaks.

/// Press intensity (0..1) shared from [GlassPressable] to the edge
/// layer inside it, so the rim flares under the finger.
class LiquidPressScope extends InheritedWidget {
  const LiquidPressScope({
    super.key,
    required this.intensity,
    required super.child,
  });

  final ValueNotifier<double> intensity;

  static ValueNotifier<double>? of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<LiquidPressScope>()
          ?.intensity;

  @override
  bool updateShouldNotify(LiquidPressScope oldWidget) =>
      intensity != oldWidget.intensity;
}

/// Single shared clock (seconds) for every specular sweep.
class _LiquidClock {
  static final ValueNotifier<double> seconds = ValueNotifier<double>(0);
  static Ticker? _ticker;
  static Duration _last = Duration.zero;

  static void ensureRunning() {
    if (_ticker != null) return;
    _ticker = Ticker((elapsed) {
      // ~30 fps is plenty for a slow sheen and halves repaint cost.
      if (elapsed - _last < const Duration(milliseconds: 33)) return;
      _last = elapsed;
      seconds.value = elapsed.inMilliseconds / 1000.0;
    })
      ..start();
  }
}

/// Refracting rim + travelling sheen overlay. Place as
/// `Positioned.fill` inside a clipped rounded surface; it ignores
/// touches and semantics.
class LiquidGlassEdge extends StatefulWidget {
  const LiquidGlassEdge({
    super.key,
    required this.radius,
    this.intensity = 1,
    this.tint = Colors.white,
  });

  final double radius;

  /// 1 for floating chrome, lower for quieter surfaces.
  final double intensity;
  final Color tint;

  @override
  State<LiquidGlassEdge> createState() => _LiquidGlassEdgeState();
}

class _LiquidGlassEdgeState extends State<LiquidGlassEdge> {
  static Future<ui.FragmentProgram>? _programFuture;
  ui.FragmentShader? _shader;
  bool _shaderFailed = false;

  @override
  void initState() {
    super.initState();
    _programFuture ??=
        ui.FragmentProgram.fromAsset('shaders/liquid_glass.frag');
    _programFuture!.then((program) {
      if (!mounted) return;
      setState(() => _shader = program.fragmentShader());
    }).catchError((Object _) {
      if (mounted) setState(() => _shaderFailed = true);
    });
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    final press = LiquidPressScope.of(context);
    if (!reducedMotion) _LiquidClock.ensureRunning();
    final listenable = Listenable.merge([
      if (!reducedMotion) _LiquidClock.seconds,
      if (press != null) press,
    ]);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _LiquidEdgePainter(
              shader: _shaderFailed ? null : _shader,
              radius: widget.radius,
              intensity: widget.intensity,
              tint: widget.tint,
              time: reducedMotion ? 2.5 : _LiquidClock.seconds.value,
              press: press?.value ?? 0,
              repaint: listenable,
              clock: _LiquidClock.seconds,
              pressNotifier: press,
              reducedMotion: reducedMotion,
            ),
          ),
        ),
      ),
    );
  }
}

class _LiquidEdgePainter extends CustomPainter {
  _LiquidEdgePainter({
    required this.shader,
    required this.radius,
    required this.intensity,
    required this.tint,
    required this.time,
    required this.press,
    required this.clock,
    required this.pressNotifier,
    required this.reducedMotion,
    super.repaint,
  });

  final ui.FragmentShader? shader;
  final double radius;
  final double intensity;
  final Color tint;
  final double time;
  final double press;
  final ValueNotifier<double> clock;
  final ValueNotifier<double>? pressNotifier;
  final bool reducedMotion;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final effectiveRadius =
        radius.clamp(0, size.shortestSide / 2).toDouble();
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(effectiveRadius),
    );
    final liveTime = reducedMotion ? time : clock.value;
    final livePress = pressNotifier?.value ?? press;
    final fragmentShader = shader;
    if (fragmentShader != null) {
      fragmentShader
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, liveTime)
        ..setFloat(3, effectiveRadius)
        ..setFloat(4, intensity)
        ..setFloat(5, livePress.clamp(0, 1).toDouble())
        ..setFloat(6, tint.red / 255)
        ..setFloat(7, tint.green / 255)
        ..setFloat(8, tint.blue / 255)
        ..setFloat(9, tint.alpha / 255);
      canvas.drawRRect(
        rrect,
        Paint()..shader = fragmentShader,
      );
      return;
    }
    // Fallback rim (shader unavailable / still loading): layered
    // luminous edges with a soft top-left specular arc. Static and
    // cheap; the surface still reads as glass.
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(size.width, size.height),
        [
          Colors.white.withAlpha((170 * intensity).round()),
          tint.withAlpha((70 * intensity).round()),
          Colors.white.withAlpha((120 * intensity).round()),
        ],
        const [0, 0.55, 1],
      );
    canvas.drawRRect(rrect.deflate(0.8), rimPaint);
    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = Colors.white.withAlpha((26 * intensity).round());
    canvas.drawRRect(rrect.deflate(3.5), innerPaint);
  }

  @override
  bool shouldRepaint(_LiquidEdgePainter oldDelegate) =>
      shader != oldDelegate.shader ||
      radius != oldDelegate.radius ||
      intensity != oldDelegate.intensity ||
      tint != oldDelegate.tint ||
      reducedMotion != oldDelegate.reducedMotion;
}
