import 'dart:math' as math;

import 'star_math.dart';

/// A single twinkling background star.
class BgStar {
  const BgStar(this.x, this.y, this.r, this.a, this.tw, this.ph);

  /// Normalised position (0..1) across the canvas.
  final double x, y;

  /// Radius in px.
  final double r;

  /// Base alpha.
  final double a;

  /// Twinkle speed.
  final double tw;

  /// Twinkle phase offset.
  final double ph;
}

/// A single dust particle orbiting the forming star.
class DustParticle {
  const DustParticle(this.angle, this.distance, this.size, this.speed, this.phase, this.tint, this.lane);

  final double angle;

  /// Normalised orbital distance (0..1).
  final double distance;
  final double size;
  final double speed;
  final double phase;

  /// 0..1 colour selector.
  final double tint;

  /// 0..1 orbital-lane offset.
  final double lane;
}

/// The generated, reproducible scene data: background stars + orbiting dust.
///
/// Generate once (it is deterministic for a given [seed]) and reuse across
/// rebuilds — the geometry never changes, only the simulation state does.
class StarField {
  StarField._(this.bgStars, this.dust);

  final List<BgStar> bgStars;
  final List<DustParticle> dust;

  factory StarField.generate({
    int seed = 20260630,
    int starCount = 900,
    int dustCount = 950,
  }) {
    final rand = Mulberry32(seed);

    final bgStars = List<BgStar>.generate(starCount, (_) {
      return BgStar(
        rand.next(),
        rand.next(),
        0.35 + rand.next() * 1.45,
        0.18 + rand.next() * 0.82,
        0.4 + rand.next() * 2.8,
        rand.next() * math.pi * 2,
      );
    });

    final dust = List<DustParticle>.generate(dustCount, (_) {
      final double angle = rand.next() * math.pi * 2;
      final double distance = math.pow(rand.next(), 0.58).toDouble();
      return DustParticle(
        angle,
        distance,
        0.4 + rand.next() * 2.1,
        (rand.next() - 0.5) * 0.0009,
        rand.next() * math.pi * 2,
        rand.next(),
        rand.next(),
      );
    });

    return StarField._(bgStars, dust);
  }
}
