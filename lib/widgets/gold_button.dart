import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/brand.dart';
import 'glass.dart';
import 'liquid_glass.dart';

/// Reflective metallic gold buttons (phase 7), after Marco's
/// reference: a calm brushed-gold surface whose sheen band drifts
/// slowly across it and sweeps faster under the finger, as if
/// reflecting the scene behind. Reserved for primary actions
/// («أكمل من حيث توقفت», lesson play) so it stays special, with
/// deep-teal text that always reads clearly. Phase 8 adds the liquid
/// edge layer (refracting rim + travelling sheen) over the metal.
class MetallicGoldButton extends StatefulWidget {
  const MetallicGoldButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  State<MetallicGoldButton> createState() => _MetallicGoldButtonState();
}

class _MetallicGoldButtonState extends State<MetallicGoldButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sheen = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.of(context).disableAnimations;
    if (reduced) {
      _sheen.stop();
      _sheen.value = 0.35;
    } else if (!_sheen.isAnimating) {
      _sheen.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _sheen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: GlassPressable(
        onTap: enabled
            ? () {
                HapticFeedback.selectionClick();
                widget.onPressed!();
              }
            : null,
        semanticLabel: widget.label,
        pressedScale: 0.965,
        child: AnimatedBuilder(
          animation: _sheen,
          builder: (context, child) => _GoldSurface(
            sheen: _sheen.value,
            radius: 999,
            child: child!,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisSize:
                  widget.expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 20, color: Brand.tealDark),
                  const SizedBox(width: 9),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: BrandFonts.ui,
                      color: Brand.tealDark,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular metallic gold icon button (lesson play/pause).
class MetallicGoldIconButton extends StatefulWidget {
  const MetallicGoldIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 58,
    this.iconSize = 30,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;

  @override
  State<MetallicGoldIconButton> createState() =>
      _MetallicGoldIconButtonState();
}

class _MetallicGoldIconButtonState extends State<MetallicGoldIconButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sheen = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.of(context).disableAnimations;
    if (reduced) {
      _sheen.stop();
      _sheen.value = 0.35;
    } else if (!_sheen.isAnimating) {
      _sheen.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _sheen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassPressable(
      onTap: widget.onPressed == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              widget.onPressed!();
            },
      semanticLabel: widget.tooltip,
      pressedScale: 0.94,
      child: AnimatedBuilder(
        animation: _sheen,
        builder: (context, child) => _GoldSurface(
          sheen: _sheen.value,
          radius: widget.size / 2,
          child: child!,
        ),
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Icon(widget.icon, size: widget.iconSize, color: Brand.tealDark),
        ),
      ),
    );
  }
}

/// Brushed-gold surface: multi-stop metallic gradient whose bright
/// band position follows [sheen] 0..1, a soft top highlight and a
/// warm shadow. Tasteful, never garish.
class _GoldSurface extends StatelessWidget {
  const _GoldSurface({
    required this.sheen,
    required this.radius,
    required this.child,
  });

  final double sheen;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Sheen band centre travels across the surface.
    final band = 0.18 + sheen * 0.64;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          colors: const [
            Color(0xFF9A742F),
            Color(0xFFC9A24B),
            Color(0xFFF3DFA7),
            Color(0xFFD4A853),
            Color(0xFFA87F36),
          ],
          stops: [
            0,
            (band - 0.22).clamp(0.01, 0.98),
            band.clamp(0.02, 0.99),
            (band + 0.24).clamp(0.03, 1),
            1,
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        border: Border.all(
          color: const Color(0xFFF7E7BC).withAlpha(210),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Brand.gold.withAlpha(130),
            blurRadius: 20,
            spreadRadius: -5,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withAlpha(70),
            blurRadius: 12,
            spreadRadius: -6,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          children: [
            // Light catching the top edge, like polished metal.
            Positioned(
              top: 0,
              left: radius * 0.7,
              right: radius * 0.7,
              height: 1.6,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withAlpha(0),
                      Colors.white.withAlpha(215),
                      Colors.white.withAlpha(0),
                    ],
                  ),
                ),
              ),
            ),
            child,
            // Liquid rim over the metal: sheen sweeps and flares
            // under the finger, like light on a polished edge.
            Positioned.fill(
              child: LiquidGlassEdge(
                radius: radius,
                intensity: 0.85,
                tint: const Color(0xFFFFE9B8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
