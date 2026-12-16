import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'brand.dart';

/// Live appearance system (phase 7, gallery interaction phase 10):
/// dawn→sunset→night, softness and warmth drive the framed night
/// scenes (sky, stars, sun/crescent) and the liquid glass floating
/// over them (blur, corner boost, shadow). They deliberately do
/// NOT tint the browsing gallery: white / #f5f5f7, near-black type
/// and the single blue stay constant at every phase, including
/// automatic mode, so the default never breaks the light gallery.
/// Warmth shifts scene light between cool silver-teal and amber;
/// gold remains a small light inside scenes, never a button colour.

class AppearancePalette {
  const AppearancePalette({
    required this.dayPhase,
    required this.softness,
    required this.warmth,
    required this.skyTop,
    required this.skyBottom,
    required this.horizonGlow,
    required this.accent,
    required this.accentLight,
    required this.ambientDark,
    required this.ambientLight,
    required this.starVisibility,
    required this.sunAmount,
  });

  /// 0 = dawn, 0.5 = sunset, 1 = deep night.
  final double dayPhase;

  /// 0 = crisper glass, 1 = softer, rounder, more blurred glass.
  final double softness;

  /// 0 = cool silver-teal accent, 1 = warm amber gold.
  final double warmth;

  final Color skyTop;
  final Color skyBottom;
  final Color horizonGlow;
  final Color accent;
  final Color accentLight;

  /// Legacy ambient stops, retained for API stability; the phase-10
  /// gallery canvas no longer paints them.
  final List<Color> ambientDark;
  final List<Color> ambientLight;

  /// 0..1 multiplier for star alpha (stars fade toward dawn).
  final double starVisibility;

  /// 0..1 how present the sun disc is (dawn/sunset) vs the crescent.
  final double sunAmount;

  static Color _lerp3(
    double t,
    Color dawn,
    Color sunset,
    Color night,
  ) {
    if (t < 0.5) return Color.lerp(dawn, sunset, t * 2)!;
    return Color.lerp(sunset, night, (t - 0.5) * 2)!;
  }

  factory AppearancePalette.from({
    required double dayPhase,
    required double softness,
    required double warmth,
  }) {
    final phase = dayPhase.clamp(0.0, 1.0);
    final soft = softness.clamp(0.0, 1.0);
    final warm = warmth.clamp(0.0, 1.0);
    final accent = Color.lerp(
      const Color(0xFF9FC8D8),
      Brand.gold,
      warm,
    )!;
    final accentLight = Color.lerp(
      const Color(0xFFD7EDF4),
      Brand.goldLight,
      warm,
    )!;
    return AppearancePalette(
      dayPhase: phase,
      softness: soft,
      warmth: warm,
      // Scenes stay calm and readable: dawn is a deep rose-teal, not
      // a bright daylight wash, so cream text keeps its contrast.
      skyTop: _lerp3(
        phase,
        const Color(0xFF274B63),
        const Color(0xFF2A2A52),
        Brand.nightDeep,
      ),
      skyBottom: _lerp3(
        phase,
        const Color(0xFF7A5A63),
        const Color(0xFF6E3E4E),
        Brand.nightTeal,
      ),
      horizonGlow: Color.lerp(
        const Color(0xFFF2B880),
        const Color(0xFFFF9E6B),
        phase,
      )!,
      accent: accent,
      accentLight: accentLight,
      ambientDark: [
        _lerp3(
          phase,
          const Color(0xFF1D3A4A),
          const Color(0xFF2A2447),
          const Color(0xFF0A2420),
        ),
        _lerp3(
          phase,
          const Color(0xFF3E4258),
          const Color(0xFF3A2A44),
          const Color(0xFF071E30),
        ),
        Brand.nightDeep,
      ],
      ambientLight: [
        _lerp3(
          phase,
          const Color(0xFFF6E3D3),
          const Color(0xFFF3D9C8),
          const Color(0xFFF3EBD8),
        ),
        Brand.cream,
        _lerp3(
          phase,
          const Color(0xFFDCE9E4),
          const Color(0xFFE7DCD8),
          const Color(0xFFE4EFE9),
        ),
      ],
      starVisibility: 0.25 + 0.75 * phase,
      sunAmount: math.max(0.0, 1 - (phase - 0.28).abs() / 0.42),
    );
  }

  /// Glass blur sigma from softness (floating surfaces only).
  double get glassBlur => 10 + softness * 16;

  /// Extra corner radius from softness.
  double get radiusBoost => softness * 8;

  /// Shadow blur from softness.
  double get shadowBlur => 16 + softness * 22;

  /// Human label for the current phase, for the appearance panel.
  String get phaseLabel {
    if (dayPhase < 0.22) return 'فجر';
    if (dayPhase < 0.42) return 'صباح هادئ';
    if (dayPhase < 0.62) return 'غروب';
    if (dayPhase < 0.85) return 'مساء';
    return 'ليل';
  }
}

/// Maps a device-clock time to a day phase: dawn near 05:00, a calm
/// morning, sunset near 18:30, deep night after 21:30.
double dayPhaseForTime(DateTime time) {
  final hour = time.hour + time.minute / 60;
  const stops = <(double, double)>[
    (0, 1),
    (4.5, 1),
    (5.5, 0.05),
    (8, 0.22),
    (12, 0.34),
    (16.5, 0.46),
    (18.5, 0.58),
    (20, 0.78),
    (21.5, 0.95),
    (24, 1),
  ];
  for (var i = 0; i < stops.length - 1; i++) {
    final (h0, p0) = stops[i];
    final (h1, p1) = stops[i + 1];
    if (hour >= h0 && hour <= h1) {
      final t = (hour - h0) / (h1 - h0);
      return p0 + (p1 - p0) * t;
    }
  }
  return 1;
}
