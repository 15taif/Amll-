import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/brand.dart';
import 'glass.dart';

/// Primary action button (phase 11, matte): Marco said the buttons
/// were far too shiny («الأزرار مره لماعه»), so the metallic sheen,
/// travelling reflection and liquid rim are gone from buttons. One
/// flat matte-gold surface, a thin quiet border, dark readable
/// label, and only the light jelly press motion remains. Class
/// names kept so call sites stay stable.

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
        child: _MatteGoldSurface(
          radius: 999,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: Brand.nightDeep),
                  const SizedBox(width: 9),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: BrandFonts.ui,
                      color: Brand.nightDeep,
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

/// Circular matte-gold icon button (lesson play/pause, over scene).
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
      child: _MatteGoldSurface(
        radius: size / 2,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: iconSize, color: Brand.nightDeep),
        ),
      ),
    );
  }
}

/// Flat matte gold: solid soft colour, thin border, no gradient,
/// no sheen, no glow, only a whisper of shadow.
class _MatteGoldSurface extends StatelessWidget {
  const _MatteGoldSurface({required this.radius, required this.child});

  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: Brand.matteGold,
        border: Border.all(color: Brand.goldLight.withAlpha(90)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(46),
            blurRadius: 14,
            spreadRadius: -6,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}
