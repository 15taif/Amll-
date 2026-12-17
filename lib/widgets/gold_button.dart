import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/brand.dart';
import 'glass.dart';

/// Primary action button (phase 12, Apple): one compact flat blue
/// pill with a white label — no sheen, no reflection, no glow
/// («الأزرار مره لماعه» still stands); only the light jelly press
/// motion remains. Class names kept so call sites stay stable.

class MetallicGoldButton extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: GlassPressable(
        onTap: enabled
            ? () {
                HapticFeedback.selectionClick();
                onPressed!();
              }
            : null,
        semanticLabel: label,
        pressedScale: 0.97,
        child: _FlatBlueSurface(
          radius: 999,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: Colors.white),
                  const SizedBox(width: 9),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: BrandFonts.ui,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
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

/// Circular flat-blue icon button (lesson play/pause, over scene).
class MetallicGoldIconButton extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return GlassPressable(
      onTap: onPressed == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onPressed!();
            },
      semanticLabel: tooltip,
      pressedScale: 0.95,
      child: _FlatBlueSurface(
        radius: size / 2,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: iconSize, color: Colors.white),
        ),
      ),
    );
  }
}

/// Flat Apple blue: solid colour, no gradient, no sheen, no glow,
/// no shadow.
class _FlatBlueSurface extends StatelessWidget {
  const _FlatBlueSurface({required this.radius, required this.child});

  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: Brand.primaryBlue,
      ),
      child: child,
    );
  }
}
