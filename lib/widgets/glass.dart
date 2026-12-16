import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../services/progress_service.dart';
import '../theme/brand.dart';
import 'liquid_glass.dart';

/// Glassmorphism design system (phase 6): Marco asked for the app to
/// feel «سلس ولين وهادئ وزجاجي» — smooth, soft, calm and glassy, like
/// the floating glass menus in his reference video.
///
/// Surfaces are translucent frosted panels with a thin luminous edge,
/// large soft corners and a gentle shadow, floating over the night
/// scenes and the ambient shell backdrop. Real backdrop blur is
/// expensive, so it is reserved for floating chrome (the navigation
/// capsule, sheets, scene bars); repeated list cards use layered
/// translucency and gradients that read as glass without the cost.
/// Text contrast is kept high in both themes and over dark scenes.

/// Which backdrop a glass surface sits on.
enum GlassTone {
  /// Follows the app theme (cream light / deep-teal dark).
  auto,

  /// Always over a dark luminous scene (lessons, adhkar, header).
  dark,
}

class _GlassPalette {
  const _GlassPalette({
    required this.fill,
    required this.edge,
    required this.shadow,
    required this.highlight,
  });

  final List<Color> fill;
  final Color edge;
  final Color shadow;
  final Color highlight;

  static _GlassPalette of(BuildContext context, GlassTone tone) {
    final dark =
        tone == GlassTone.dark || Theme.of(context).brightness == Brightness.dark;
    if (dark) {
      return _GlassPalette(
        fill: [
          Colors.white.withAlpha(38),
          Colors.white.withAlpha(18),
          Brand.nightDeep.withAlpha(72),
        ],
        edge: Colors.white.withAlpha(96),
        shadow: Colors.black.withAlpha(88),
        highlight: Colors.white.withAlpha(52),
      );
    }
    return _GlassPalette(
      fill: [
        Colors.white.withAlpha(178),
        Colors.white.withAlpha(118),
        Brand.cream.withAlpha(96),
      ],
      edge: Colors.white.withAlpha(205),
      shadow: Brand.tealDark.withAlpha(46),
      highlight: Colors.white.withAlpha(150),
    );
  }
}

/// A frosted glass panel. Set [blur] only for floating surfaces; list
/// cards leave it off and rely on layered translucency.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = 26,
    this.padding,
    this.blur = false,
    this.tone = GlassTone.auto,
    this.tint,
    this.borderColor,
    this.shadow = true,
    this.liquid,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;

  /// Real backdrop blur (floating chrome only — it is costly).
  final bool blur;
  final GlassTone tone;

  /// Optional colour washed through the glass (e.g. gold for verses).
  final Color? tint;
  final Color? borderColor;
  final bool shadow;

  /// Refracting rim + travelling sheen (phase 8). Defaults to [blur]:
  /// floating surfaces get the liquid edge, repeated cards do not.
  final bool? liquid;

  @override
  Widget build(BuildContext context) {
    final palette = _GlassPalette.of(context, tone);
    // Softness (phase 7) rounds corners further, deepens blur and
    // spreads the shadow; pill radii stay pills.
    final appearance = ProgressService.instance.appearancePalette;
    final effectiveRadius =
        radius >= 100 ? radius : radius + appearance.radiusBoost;
    final borderRadius = BorderRadius.circular(effectiveRadius);
    final fill = tint == null
        ? palette.fill
        : [
            Color.alphaBlend(tint!.withAlpha(46), palette.fill[0]),
            Color.alphaBlend(tint!.withAlpha(30), palette.fill[1]),
            palette.fill[2],
          ];
    Widget panel = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          colors: fill,
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        border: Border.all(color: borderColor ?? palette.edge, width: 1.1),
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: palette.shadow,
                  blurRadius: appearance.shadowBlur,
                  spreadRadius: -6,
                  offset: const Offset(0, 12),
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          // Soft light catching the top edge of the glass.
          Positioned(
            top: 0,
            left: radius,
            right: radius,
            height: 1.4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    palette.highlight.withAlpha(0),
                    palette.highlight,
                    palette.highlight.withAlpha(0),
                  ],
                ),
              ),
            ),
          ),
          if (padding == null) child else Padding(padding: padding!, child: child),
          // Liquid edge over the content, like real glass: refracting
          // rim and travelling sheen, flaring under the finger.
          if (liquid ?? blur)
            Positioned.fill(
              child: LiquidGlassEdge(
                radius: effectiveRadius,
                intensity: blur ? 1 : 0.55,
              ),
            ),
        ],
      ),
    );
    if (blur) {
      panel = ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: appearance.glassBlur,
            sigmaY: appearance.glassBlur,
          ),
          child: panel,
        ),
      );
    } else {
      panel = ClipRRect(borderRadius: borderRadius, child: panel);
    }
    return RepaintBoundary(child: panel);
  }
}

/// Soft glass press: the surface compresses gently under the finger
/// and rebounds with a calm spring. Paint-time only; layout is still.
/// Honours reduced motion (no scale) and exposes button semantics
/// when [semanticLabel] is given.
class GlassPressable extends StatefulWidget {
  const GlassPressable({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.selected,
    this.pressedScale = 0.972,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final bool? selected;
  final double pressedScale;

  @override
  State<GlassPressable> createState() => _GlassPressableState();
}

class _GlassPressableState extends State<GlassPressable>
    with SingleTickerProviderStateMixin {
  /// Jelly deformation amount: 0 at rest, 1 fully pressed; the spring
  /// overshoots slightly negative on release, like soft glass.
  late final AnimationController _deform = AnimationController(
    vsync: this,
    lowerBound: -0.6,
    upperBound: 1.2,
    value: 0,
  );

  /// Press intensity shared with the liquid edge layer inside.
  final ValueNotifier<double> _pressIntensity = ValueNotifier<double>(0);

  /// Where the finger presses, normalised -1..1 from the centre; the
  /// surface squashes toward it and skews a little, as liquid does.
  Offset _pressPoint = Offset.zero;
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    _deform.addListener(() {
      _pressIntensity.value = _deform.value.clamp(0, 1).toDouble();
    });
  }

  void _updatePoint(Offset local) {
    final box = context.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize) _size = box.size;
    if (_size.isEmpty) return;
    _pressPoint = Offset(
      ((local.dx / _size.width) * 2 - 1).clamp(-1, 1).toDouble(),
      ((local.dy / _size.height) * 2 - 1).clamp(-1, 1).toDouble(),
    );
  }

  void _press(Offset local) {
    if (MediaQuery.of(context).disableAnimations) return;
    _updatePoint(local);
    _deform.animateTo(
      1,
      duration: const Duration(milliseconds: 170),
      curve: Curves.easeOutCubic,
    );
  }

  void _move(Offset local) {
    if (MediaQuery.of(context).disableAnimations) return;
    if (_deform.value > 0.05) {
      setState(() => _updatePoint(local));
    }
  }

  void _release() {
    if (MediaQuery.of(context).disableAnimations) {
      _deform.value = 0;
      return;
    }
    // Under-damped spring: the surface wobbles once, then rests.
    final simulation = SpringSimulation(
      const SpringDescription(mass: 1, stiffness: 300, damping: 15),
      _deform.value,
      0,
      0,
    );
    _deform.animateWith(simulation);
  }

  @override
  void dispose() {
    _deform.dispose();
    _pressIntensity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // pressedScale kept for callers: it sets how deep the squash is.
    final depth = (1 - widget.pressedScale).clamp(0.01, 0.09).toDouble();
    Widget result = AnimatedBuilder(
      animation: _deform,
      builder: (context, child) {
        final d = _deform.value;
        // Squash vertically, bulge horizontally (volume kept, like
        // jelly), lean toward the finger, skew a whisper.
        final scaleY = 1 - depth * d;
        final scaleX = 1 + depth * 0.55 * d;
        final matrix = Matrix4.identity()
          ..setEntry(0, 1, _pressPoint.dx * 0.035 * d)
          ..scale(scaleX, scaleY);
        return Transform(
          transform: matrix,
          alignment: Alignment(
            _pressPoint.dx * 0.6,
            _pressPoint.dy * 0.6,
          ),
          child: child,
        );
      },
      child: LiquidPressScope(
        intensity: _pressIntensity,
        child: widget.child,
      ),
    );
    if (widget.onTap != null) {
      result = Listener(
        onPointerDown: (event) => _press(event.localPosition),
        onPointerMove: (event) => _move(event.localPosition),
        onPointerUp: (_) => _release(),
        onPointerCancel: (_) => _release(),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: result,
        ),
      );
    }
    if (widget.semanticLabel != null) {
      result = Semantics(
        button: widget.onTap != null,
        selected: widget.selected,
        label: widget.semanticLabel,
        child: ExcludeSemantics(child: result),
      );
    }
    return result;
  }
}

/// Round frosted icon button for floating bars over scenes.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.active = false,
    this.tone = GlassTone.dark,
    this.size = 44,
    this.iconSize = 20,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool active;
  final GlassTone tone;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final dark =
        tone == GlassTone.dark || Theme.of(context).brightness == Brightness.dark;
    final foreground = active
        ? Brand.tealDark
        : dark
            ? Brand.cream
            : Theme.of(context).colorScheme.onSurface;
    return GlassPressable(
      onTap: onPressed,
      semanticLabel: tooltip,
      selected: active,
      child: GlassSurface(
        radius: size / 2,
        blur: true,
        tone: tone,
        tint: active ? Brand.gold : null,
        borderColor: active
            ? Brand.goldLight.withAlpha(190)
            : Brand.goldLight.withAlpha(84),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: iconSize, color: foreground),
        ),
      ),
    );
  }
}

/// Capsule frosted button with icon and label.
class GlassPillButton extends StatelessWidget {
  const GlassPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.active = false,
    this.tone = GlassTone.dark,
    this.blur = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool active;
  final GlassTone tone;
  final bool blur;

  @override
  Widget build(BuildContext context) {
    final dark =
        tone == GlassTone.dark || Theme.of(context).brightness == Brightness.dark;
    final foreground = active
        ? Brand.tealDark
        : dark
            ? Brand.cream
            : Theme.of(context).colorScheme.onSurface;
    final enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: GlassPressable(
        onTap: onPressed,
        semanticLabel: label,
        selected: active,
        child: GlassSurface(
          radius: 999,
          blur: blur,
          tone: tone,
          tint: active ? Brand.gold : null,
          borderColor: Brand.goldLight.withAlpha(active ? 190 : 96),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: foreground),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  fontFamily: BrandFonts.ui,
                  color: foreground,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Frosted selectable chip (filters, dhikr targets).
class GlassChip extends StatelessWidget {
  const GlassChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.tone = GlassTone.auto,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final IconData? icon;
  final GlassTone tone;

  @override
  Widget build(BuildContext context) {
    final dark =
        tone == GlassTone.dark || Theme.of(context).brightness == Brightness.dark;
    final foreground = selected
        ? Brand.tealDark
        : dark
            ? Brand.cream
            : Theme.of(context).colorScheme.onSurface;
    return GlassPressable(
      onTap: () {
        HapticFeedback.selectionClick();
        onSelected(!selected);
      },
      semanticLabel: label,
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        child: GlassSurface(
          radius: 999,
          liquid: true,
          tone: tone,
          tint: selected ? Brand.gold : null,
          borderColor: Brand.goldLight.withAlpha(selected ? 200 : 90),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 17, color: foreground),
                const SizedBox(width: 7),
              ],
              Text(
                label,
                style: TextStyle(
                  fontFamily: BrandFonts.ui,
                  color: foreground,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Glowing glass progress line: translucent track, luminous gold fill.
class GlassProgressBar extends StatelessWidget {
  const GlassProgressBar({
    super.key,
    required this.value,
    this.tone = GlassTone.auto,
    this.height = 5,
    this.animate = true,
  });

  final double value;
  final GlassTone tone;
  final double height;

  /// False when an outer animation already drives [value] per frame.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final dark =
        tone == GlassTone.dark || Theme.of(context).brightness == Brightness.dark;
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    return Semantics(
      value: '${(value.clamp(0, 1) * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: dark
                ? Colors.white.withAlpha(34)
                : Brand.tealDark.withAlpha(26),
            borderRadius: BorderRadius.circular(height),
            border: Border.all(
              color: Colors.white.withAlpha(dark ? 44 : 90),
              width: 0.7,
            ),
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: value.clamp(0, 1)),
              duration: reducedMotion || !animate
                  ? Duration.zero
                  : const Duration(milliseconds: 850),
              curve: Curves.easeOutCubic,
              builder: (context, animated, _) => FractionallySizedBox(
                widthFactor: animated,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Brand.gold, Brand.goldLight],
                    ),
                    borderRadius: BorderRadius.circular(height),
                    boxShadow: [
                      BoxShadow(
                        color: Brand.goldLight.withAlpha(150),
                        blurRadius: 9,
                        spreadRadius: 0.5,
                      ),
                    ],
                  ),
                  child: SizedBox(height: height),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GlassNavDestination {
  const GlassNavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Floating liquid-glass navigation capsule (phase 7 upgrade):
/// frosted capsule with a glass lens indicator that glides and
/// stretches with a spring between tabs, elastic icon pulse on
/// selection, and drag/swipe across the capsule to move between
/// tabs. Taps and screen-reader semantics are unchanged.
class GlassNavBar extends StatefulWidget {
  const GlassNavBar({
    super.key,
    required this.index,
    required this.onSelected,
    required this.destinations,
  });

  final int index;
  final ValueChanged<int> onSelected;
  final List<GlassNavDestination> destinations;

  @override
  State<GlassNavBar> createState() => _GlassNavBarState();
}

class _GlassNavBarState extends State<GlassNavBar>
    with SingleTickerProviderStateMixin {
  /// Fractional lens position in tab units.
  late final AnimationController _lens = AnimationController(
    vsync: this,
    lowerBound: -0.6,
    upperBound: 12,
    value: widget.index.toDouble(),
  );

  double? _dragFraction;
  double _lastDragFraction = 0;

  /// Lens speed in tabs/second while dragging; drives how far the
  /// lens stretches and squashes, like a droplet pulled along.
  double _dragVelocity = 0;
  DateTime? _lastDragTime;

  @override
  void didUpdateWidget(GlassNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index && _dragFraction == null) {
      _springTo(widget.index.toDouble());
    }
  }

  void _springTo(double target) {
    if (MediaQuery.of(context).disableAnimations) {
      _lens.value = target;
      return;
    }
    final simulation = SpringSimulation(
      const SpringDescription(mass: 1, stiffness: 190, damping: 17),
      _lens.value,
      target,
      0,
    );
    _lens.animateWith(simulation);
  }

  @override
  void dispose() {
    _lens.dispose();
    super.dispose();
  }

  double _fractionAt(double dx, double width, bool rtl) {
    final raw = (dx / width).clamp(0.0, 1.0);
    final logical = rtl ? 1 - raw : raw;
    return logical * widget.destinations.length - 0.5;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final appearance = ProgressService.instance.appearancePalette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: GlassSurface(
        radius: 38,
        blur: true,
        child: SizedBox(
          height: 74,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.maxWidth / widget.destinations.length;
              const inset = 5.0;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragStart: (details) {
                  _dragFraction = _fractionAt(
                    details.localPosition.dx,
                    constraints.maxWidth,
                    rtl,
                  );
                  _lastDragFraction = _dragFraction!;
                  _dragVelocity = 0;
                  _lastDragTime = DateTime.now();
                  _lens.stop();
                  setState(() {});
                },
                onHorizontalDragUpdate: (details) {
                  final now = DateTime.now();
                  final next = _fractionAt(
                    details.localPosition.dx,
                    constraints.maxWidth,
                    rtl,
                  );
                  final last = _lastDragTime;
                  if (last != null) {
                    final dt = now.difference(last).inMilliseconds / 1000;
                    if (dt > 0.004) {
                      final instant = (next - _lastDragFraction) / dt;
                      // Smooth so the stretch does not jitter.
                      _dragVelocity = _dragVelocity * 0.55 + instant * 0.45;
                    }
                  }
                  _lastDragFraction = next;
                  _lastDragTime = now;
                  setState(() => _dragFraction = next);
                },
                onHorizontalDragEnd: (_) {
                  final target = (_dragFraction ?? widget.index.toDouble())
                      .round()
                      .clamp(0, widget.destinations.length - 1);
                  _lens.value =
                      _dragFraction ?? widget.index.toDouble();
                  _dragFraction = null;
                  if (target != widget.index) {
                    HapticFeedback.selectionClick();
                    widget.onSelected(target);
                  }
                  // Carry the finger's speed into the spring so the
                  // lens overshoots and wobbles into place.
                  if (reducedMotion) {
                    _lens.value = target.toDouble();
                  } else {
                    _lens.animateWith(SpringSimulation(
                      const SpringDescription(
                          mass: 1, stiffness: 190, damping: 15),
                      _lens.value,
                      target.toDouble(),
                      _dragVelocity.clamp(-6, 6).toDouble(),
                    ));
                  }
                  _dragVelocity = 0;
                  setState(() {});
                },
                onHorizontalDragCancel: () {
                  _dragFraction = null;
                  _springTo(widget.index.toDouble());
                  setState(() {});
                },
                child: Stack(
                  children: [
                    AnimatedBuilder(
                      animation: _lens,
                      builder: (context, _) {
                        final fraction =
                            _dragFraction ?? _lens.value;
                        final clamped = fraction.clamp(
                          -0.35,
                          widget.destinations.length - 0.65,
                        );
                        // Liquid lens: stretches along its motion by
                        // speed (spring velocity or finger velocity),
                        // squashes vertically to keep its volume, and
                        // skews a whisper in the direction of travel.
                        final speed = reducedMotion
                            ? 0.0
                            : _dragFraction != null
                                ? _dragVelocity.abs()
                                : _lens.velocity.abs();
                        final stretch =
                            1 + (speed * 0.16).clamp(0, 0.5).toDouble();
                        final squash =
                            1 - (speed * 0.045).clamp(0, 0.14).toDouble();
                        final direction = _dragFraction != null
                            ? _dragVelocity.sign
                            : _lens.velocity.sign;
                        final lensWidth =
                            (itemWidth - inset * 2) * stretch;
                        final lensHeight = (74 - inset * 2) * squash;
                        final logicalLeft =
                            clamped * itemWidth + inset -
                                (lensWidth - (itemWidth - inset * 2)) / 2;
                        final left = rtl
                            ? constraints.maxWidth - logicalLeft - lensWidth
                            : logicalLeft;
                        return Positioned(
                          left: left,
                          top: inset + (74 - inset * 2 - lensHeight) / 2,
                          width: lensWidth,
                          height: lensHeight,
                          child: Transform(
                            transform: Matrix4.identity()
                              ..setEntry(
                                  0,
                                  1,
                                  reducedMotion
                                      ? 0
                                      : direction *
                                          (speed * 0.02)
                                              .clamp(0, 0.09)
                                              .toDouble()),
                            alignment: Alignment.center,
                            child: ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(
                                sigmaX: 5 + appearance.softness * 5,
                                sigmaY: 5 + appearance.softness * 5,
                              ),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(28),
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.white.withAlpha(dark ? 62 : 130),
                                      appearance.accent
                                          .withAlpha(dark ? 128 : 158),
                                      appearance.accentLight
                                          .withAlpha(dark ? 82 : 112),
                                    ],
                                    begin: Alignment.topRight,
                                    end: Alignment.bottomLeft,
                                  ),
                                  border: Border.all(
                                    color: Colors.white.withAlpha(205),
                                    width: 1.1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: appearance.accent.withAlpha(105),
                                      blurRadius: 18,
                                      spreadRadius: -4,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Stack(
                                  children: [
                                    Align(
                                      alignment: const Alignment(0, -0.72),
                                      child: Container(
                                        width: lensWidth * 0.46,
                                        height: 3,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          color: Colors.white.withAlpha(185),
                                        ),
                                      ),
                                    ),
                                    // Refracting rim over the lens.
                                    const Positioned.fill(
                                      child: LiquidGlassEdge(
                                        radius: 28,
                                        intensity: 1.15,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            ),
                          ),
                        );
                      },
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < widget.destinations.length; i++)
                          Expanded(
                            child: _GlassNavItem(
                              destination: widget.destinations[i],
                              selected: i == widget.index,
                              dark: dark,
                              reducedMotion: reducedMotion,
                              onTap: () {
                                if (i != widget.index) {
                                  HapticFeedback.selectionClick();
                                  widget.onSelected(i);
                                }
                              },
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GlassNavItem extends StatelessWidget {
  const _GlassNavItem({
    required this.destination,
    required this.selected,
    required this.dark,
    required this.reducedMotion,
    required this.onTap,
  });

  final GlassNavDestination destination;
  final bool selected;
  final bool dark;
  final bool reducedMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? (dark ? Brand.cream : Brand.tealDark)
        : (dark
            ? Brand.cream.withAlpha(168)
            : Brand.tealDark.withAlpha(178));
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: ExcludeSemantics(
        child: InkWell(
        borderRadius: BorderRadius.circular(28),
        splashColor: Brand.goldLight.withAlpha(36),
        highlightColor: Colors.transparent,
        onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected && !reducedMotion ? 1.18 : 1,
                duration: const Duration(milliseconds: 460),
                curve: Curves.easeOutBack,
                child: AnimatedSwitcher(
                  duration: reducedMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale:
                          Tween<double>(begin: 0.82, end: 1).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Icon(
                    selected ? destination.selectedIcon : destination.icon,
                    key: ValueKey<bool>(selected),
                    size: 24,
                    color: foreground,
                  ),
                ),
              ),
              // Modern expanding pill: only the selected tab carries
              // its label; the rest are calm icons.
              AnimatedSize(
                duration: reducedMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 460),
                curve: Curves.easeOutCubic,
                child: selected
                    ? Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          destination.label,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontFamily: BrandFonts.ui,
                            fontSize: 12.5,
                            height: 1.25,
                            fontWeight: FontWeight.w800,
                            color: foreground,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Frosted modal sheet with real blur and a soft grab handle.
Future<void> showGlassSheet({
  required BuildContext context,
  required WidgetBuilder builder,
  GlassTone tone = GlassTone.dark,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withAlpha(110),
    isScrollControlled: true,
    builder: (sheetContext) {
      final reducedMotion = MediaQuery.of(sheetContext).disableAnimations;
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: GlassSurface(
          radius: 34,
          blur: true,
          tone: tone,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 44,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(120),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                AnimatedSize(
                  duration: reducedMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 420),
                  curve: Curves.easeOutCubic,
                  child: builder(sheetContext),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
