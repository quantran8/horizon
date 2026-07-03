import 'package:flutter/painting.dart';

import '../l10n/app_localizations.dart';

/// A selectable "mood of the sky" applied to the Universe and Goal-Detail
/// backdrops. Atmospheres shift only the sky gradient plus a faint tint on the
/// background stars — never the per-goal star accents — so journeys stay
/// distinguishable and the shift reads as a mood, not a theme swap. Every
/// palette is dark and low-saturation to keep "calm is default".
enum Atmosphere {
  /// The original Horizon sky — deep blue-black. This is the default.
  deepSpace(
    skyStops: [Color(0xFF0C1535), Color(0xFF091327), Color(0xFF060814)],
    skyStopPos: [0.0, 0.5, 1.0],
    tintBias: Color(0xFFE9F7FF),
  ),

  /// A warmer sky, faintly lit by golden/amber core light.
  warmNebula(
    skyStops: [Color(0xFF231733), Color(0xFF14101F), Color(0xFF080510)],
    skyStopPos: [0.0, 0.5, 1.0],
    tintBias: Color(0xFFFFE6C2),
  ),

  /// Cool cyan-into-blue, like a distant aurora.
  blueAurora(
    skyStops: [Color(0xFF0A2A33), Color(0xFF08182A), Color(0xFF040A16),],
    skyStopPos: [0.0, 0.5, 1.0],
    tintBias: Color(0xFFCDF6FF),
  ),

  /// A soft pre-dawn — muted violet easing to near-black.
  quietDawn(
    skyStops: [Color(0xFF1B1A33), Color(0xFF121327), Color(0xFF070811)],
    skyStopPos: [0.0, 0.5, 1.0],
    tintBias: Color(0xFFE7E1FF),
  ),

  /// Aged gold fading into deep green-black, like a kept memory.
  goldenMemory(
    skyStops: [Color(0xFF2A2416), Color(0xFF15160F), Color(0xFF07090A)],
    skyStopPos: [0.0, 0.5, 1.0],
    tintBias: Color(0xFFFFF0CE),
  );

  const Atmosphere({
    required this.skyStops,
    required this.skyStopPos,
    required this.tintBias,
  });

  /// Radial-gradient colour stops for the sky backdrop (centre → edge).
  final List<Color> skyStops;

  /// Positions matching [skyStops] (0..1).
  final List<double> skyStopPos;

  /// A faint colour biasing the background stars toward this atmosphere's hue.
  final Color tintBias;

  /// The default atmosphere when nothing is persisted.
  static const Atmosphere fallback = Atmosphere.deepSpace;

  /// Parse a persisted [name]; unknown/empty values fall back to [fallback].
  static Atmosphere fromName(String? name) {
    for (final a in Atmosphere.values) {
      if (a.name == name) return a;
    }
    return fallback;
  }

  /// Localized display label.
  String label(AppLocalizations l10n) => switch (this) {
        Atmosphere.deepSpace => l10n.atmosphereDeepSpace,
        Atmosphere.warmNebula => l10n.atmosphereWarmNebula,
        Atmosphere.blueAurora => l10n.atmosphereBlueAurora,
        Atmosphere.quietDawn => l10n.atmosphereQuietDawn,
        Atmosphere.goldenMemory => l10n.atmosphereGoldenMemory,
      };
}
