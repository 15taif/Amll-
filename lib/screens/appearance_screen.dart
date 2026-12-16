import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/content.dart';
import '../services/progress_service.dart';
import '../theme/appearance.dart';
import '../theme/brand.dart';
import '../widgets/glass.dart';
import '../widgets/jelly_slider.dart';
import '../widgets/motion.dart';
import '../widgets/stretchy_title.dart';

/// «المظهر» (phase 7): a liquid-glass appearance panel after Marco's
/// reference videos. One jelly slider slides the scene live from
/// dawn through sunset to night; softness and warmth sliders tune
/// the glass and the gold accent with live values; an automatic
/// mode follows the device clock. Choices persist locally in
/// ProgressService and drive the theme accents, the ambient shell,
/// the home header and every animated scene backdrop.
class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key, required this.ui});

  final UiStrings ui;

  @override
  Widget build(BuildContext context) {
    final progress = ProgressService.instance;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return ValueListenableBuilder<int>(
      valueListenable: progress.appearanceRevision,
      builder: (context, _, __) {
        final palette = progress.appearancePalette;
        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors:
                          dark ? palette.ambientDark : palette.ambientLight,
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 128),
                  children: [
                    Row(
                      children: [
                        GlassIconButton(
                          icon: Icons.arrow_back,
                          tooltip: ui.backLabel,
                          tone: GlassTone.auto,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: 14),
                        StretchyTitle(
                          text: ui.appearanceTitle,
                          alignment: Alignment.centerRight,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    FadeSlideIn(
                      index: 0,
                      child: GlassSurface(
                        radius: 42,
                        blur: true,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Live sky preview: sun and crescent trade
                            // places as the phase slider moves.
                            ClipRRect(
                              borderRadius: BorderRadius.circular(34),
                              child: SizedBox(
                                height: 320,
                                child: CustomPaint(
                                  painter: _SkyPreviewPainter(
                                    palette: palette,
                                  ),
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: GlassSurface(
                                        radius: 999,
                                        blur: true,
                                        tone: GlassTone.dark,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 6,
                                        ),
                                        child: Text(
                                          progress.appearanceAuto
                                              ? '${ui.appearanceAuto} • ${palette.phaseLabel}'
                                              : palette.phaseLabel,
                                          style: const TextStyle(
                                            fontFamily: BrandFonts.ui,
                                            color: Brand.cream,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            _SliderRow(
                              icon: Icons.wb_twilight_outlined,
                              label: ui.appearancePhase,
                              valueLabel: palette.phaseLabel,
                              slider: JellySlider(
                                value: progress.dayPhase,
                                semanticLabel: ui.appearancePhase,
                                valueLabel: palette.phaseLabel,
                                activeColor: palette.accent,
                                onChanged: progress.setDayPhase,
                              ),
                              ends: (ui.appearanceDawn, ui.appearanceNight),
                            ),
                            const SizedBox(height: 8),
                            _SliderRow(
                              icon: Icons.blur_on_outlined,
                              label: ui.appearanceSoftness,
                              valueLabel:
                                  '${(progress.softness * 100).round()}%',
                              slider: JellySlider(
                                value: progress.softness,
                                semanticLabel: ui.appearanceSoftness,
                                activeColor: palette.accent,
                                onChanged: progress.setSoftness,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _SliderRow(
                              icon: Icons.thermostat_outlined,
                              label: ui.appearanceWarmth,
                              valueLabel:
                                  '${(progress.warmth * 100).round()}%',
                              slider: JellySlider(
                                value: progress.warmth,
                                semanticLabel: ui.appearanceWarmth,
                                activeColor: palette.accent,
                                onChanged: progress.setWarmth,
                              ),
                              ends: (ui.appearanceCool, ui.appearanceWarm),
                            ),
                            const SizedBox(height: 14),
                            GlassSurface(
                                radius: 24,
                                tint: progress.appearanceAuto
                                    ? palette.accent
                                    : null,
                                borderColor: palette.accentLight
                                    .withAlpha(
                                  progress.appearanceAuto ? 200 : 90,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.schedule_outlined,
                                      color: progress.appearanceAuto
                                          ? Brand.tealDark
                                          : theme.colorScheme.onSurface,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            ui.appearanceAuto,
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              height: 1.5,
                                            ),
                                          ),
                                          Text(
                                            ui.appearanceAutoNote,
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(height: 1.6),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Switch.adaptive(
                                      value: progress.appearanceAuto,
                                      activeColor: Brand.tealDark,
                                      activeTrackColor: palette.accent,
                                      onChanged: progress.setAppearanceAuto,
                                    ),
                                  ],
                                ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FadeSlideIn(
                      index: 1,
                      child: GlassSurface(
                        radius: 26,
                        padding: const EdgeInsets.all(18),
                        child: Text(
                          ui.appearanceNote,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.9,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.icon,
    required this.label,
    required this.valueLabel,
    required this.slider,
    this.ends,
  });

  final IconData icon;
  final String label;
  final String valueLabel;
  final Widget slider;
  final (String, String)? ends;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: theme.colorScheme.secondary),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: Text(
                valueLabel,
                key: ValueKey<String>(valueLabel),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.secondary,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
        slider,
        if (ends != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                ends!.$1,
                style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
              ),
              Text(
                ends!.$2,
                style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
              ),
            ],
          ),
      ],
    );
  }
}

/// Code-drawn sky preview: gradient, horizon glow, stars fading in,
/// a sun travelling its arc toward sunset and a crescent taking over
/// at night, over a quiet sea silhouette.
class _SkyPreviewPainter extends CustomPainter {
  const _SkyPreviewPainter({required this.palette});

  final AppearancePalette palette;

  double _rand(int seed) {
    final value = math.sin(seed * 127.1 + 311.7) * 43758.5453;
    return value - value.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [palette.skyTop, palette.skyBottom],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rect),
    );
    final horizon = size.height * 0.78;
    // Horizon glow.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, horizon),
        width: size.width * 1.15,
        height: size.height * 0.42,
      ),
      Paint()
        ..shader = RadialGradient(
          colors: [
            palette.horizonGlow.withAlpha(120),
            palette.horizonGlow.withAlpha(0),
          ],
        ).createShader(
          Rect.fromCenter(
            center: Offset(size.width * 0.5, horizon),
            width: size.width * 1.15,
            height: size.height * 0.42,
          ),
        ),
    );
    // Stars fade in toward night.
    for (var i = 0; i < 70; i++) {
      final x = _rand(i * 3 + 1) * size.width;
      final y = _rand(i * 3 + 2) * size.height * 0.62;
      final alpha =
          (170 * palette.starVisibility * (0.4 + _rand(i + 9) * 0.6)).round();
      canvas.drawCircle(
        Offset(x, y),
        0.8 + _rand(i + 500) * 1.2,
        Paint()..color = Brand.cream.withAlpha(alpha.clamp(0, 255)),
      );
    }
    // Sun arc: rises at dawn (right in RTL reading), sinks at sunset.
    final phase = palette.dayPhase;
    final sunT = (phase / 0.62).clamp(0.0, 1.0);
    final sunX = size.width * (0.82 - sunT * 0.64);
    final sunY = horizon - math.sin(sunT * math.pi) * size.height * 0.52 - 8;
    if (palette.sunAmount > 0.02) {
      final sunAlpha = (255 * palette.sunAmount).round().clamp(0, 255);
      canvas.drawCircle(
        Offset(sunX, sunY),
        30,
        Paint()
          ..shader = RadialGradient(
            colors: [
              palette.horizonGlow.withAlpha((130 * palette.sunAmount).round()),
              palette.horizonGlow.withAlpha(0),
            ],
          ).createShader(
            Rect.fromCircle(center: Offset(sunX, sunY), radius: 30),
          ),
      );
      canvas.drawCircle(
        Offset(sunX, sunY),
        13,
        Paint()..color = const Color(0xFFF6D9A8).withAlpha(sunAlpha),
      );
    }
    // Crescent takes over toward night.
    final moonAmount = ((phase - 0.45) / 0.4).clamp(0.0, 1.0);
    if (moonAmount > 0.02) {
      final center = Offset(size.width * 0.24, size.height * 0.24);
      const r = 15.0;
      final outer = Path()..addOval(Rect.fromCircle(center: center, radius: r));
      final cut = Path()
        ..addOval(
          Rect.fromCircle(
            center: center + const Offset(r * 0.45, -r * 0.3),
            radius: r * 0.85,
          ),
        );
      canvas.drawPath(
        Path.combine(PathOperation.difference, outer, cut),
        Paint()
          ..color = Brand.goldLight
              .withAlpha((235 * moonAmount).round().clamp(0, 255)),
      );
    }
    // Quiet sea silhouette with a light path.
    final sea = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width; x += 6) {
      final y = horizon +
          4 * math.sin((x / size.width) * math.pi * 5 + phase * 4);
      sea.lineTo(x, y);
    }
    sea
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(sea, Paint()..color = const Color(0xFF04121F).withAlpha(215));
    for (var i = 0; i < 9; i++) {
      final y = horizon + 8 + i * 4.2;
      final half = 10 + i * 7.0;
      canvas.drawLine(
        Offset(size.width * 0.5 - half, y),
        Offset(size.width * 0.5 + half, y),
        Paint()
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round
          ..color = palette.horizonGlow.withAlpha(110 - i * 10),
      );
    }
  }

  @override
  bool shouldRepaint(_SkyPreviewPainter oldDelegate) =>
      oldDelegate.palette.dayPhase != palette.dayPhase ||
      oldDelegate.palette.warmth != palette.warmth ||
      oldDelegate.palette.softness != palette.softness;
}
