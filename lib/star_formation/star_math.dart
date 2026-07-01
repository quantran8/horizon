/// Small math helpers shared across the star-formation rendering code.
///
/// These mirror the GLSL/JS functions the demo was ported from so the Dart and
/// shader sides stay consistent.
library;

double clampd(double v, double a, double b) => v < a ? a : (v > b ? b : v);

/// GLSL-style smoothstep: 0 below [edge0], 1 above [edge1], eased in between.
double smoothstep(double edge0, double edge1, double x) {
  final double t = clampd((x - edge0) / (edge1 - edge0), 0, 1);
  return t * t * (3 - 2 * t);
}

double lerpd(double a, double b, double t) => a + (b - a) * t;

/// Deterministic PRNG mirroring the JS `mulberry32` implementation so the
/// generated star field / dust cloud is reproducible across runs.
class Mulberry32 {
  Mulberry32(this._seed);

  int _seed;

  double next() {
    _seed = (_seed + 0x6D2B79F5) & 0xFFFFFFFF;
    int t = _seed;
    t = (_imul(t ^ (t >>> 15), t | 1)) & 0xFFFFFFFF;
    t = (t ^ (t + _imul(t ^ (t >>> 7), t | 61))) & 0xFFFFFFFF;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  }

  /// 32-bit integer multiply, equivalent to JS `Math.imul`.
  static int _imul(int a, int b) {
    final int ah = (a >>> 16) & 0xFFFF;
    final int al = a & 0xFFFF;
    final int bh = (b >>> 16) & 0xFFFF;
    final int bl = b & 0xFFFF;
    return (al * bl + (((ah * bl + al * bh) << 16) & 0xFFFFFFFF)) & 0xFFFFFFFF;
  }
}
