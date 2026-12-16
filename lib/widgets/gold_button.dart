import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/brand.dart';
import 'glass.dart';
import 'liquid_glass.dart';

/// Primary conversion button (phase 10, Refero): one saturated
/// blue #0071e3 pill, flat, white label, jelly press. The old
/// metallic-gold identity retired to a small light inside scenes;
/// class names kept so call sites stay stable. The circular
/// variant floats over lesson scenes and keeps its liquid rim.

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
                  Icon(widget.icon, size: 20, color: Colors.white),
                  const SizedBox(width: 9),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: BrandFonts.ui,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 17,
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

/// Circular blue icon button (lesson play/pause, over scene).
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
          child: Icon(widget.icon, size: widget.iconSize, color: Colors.white),
        ),
      ),
    );
  }
}

/// Flat blue surface; [sheen] only breathes the liquid rim
/// intensity over scenes — no metallic gradient, no shadow.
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
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: Brand.primaryBlue,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          children: [
            child,
            Positioned.fill(
              child: LiquidGlassEdge(
                radius: radius,
                intensity: 0.35 + sheen * 0.3,
                tint: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
