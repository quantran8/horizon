import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'star_field.dart';
import 'star_math.dart';

/// Paints the full star-formation scene: background star field, nebula, orbiting
/// dust, the (shader-rendered) 3D star, and a vignette.
///
/// This is a pure renderer — it holds no state and does no animation. Feed it
/// the current simulation values ([energy], [firstLightPulse], [time]) and it
/// draws one frame. Animation/state live in the owning widget.
class StarFormationPainter extends CustomPainter {
  StarFormationPainter({
    required this.field,
    required this.energy,
    required this.firstLightPulse,
    required this.time,
    required this.yaw,
    required this.pitch,
    required this.starShader,
    this.color = const Color(0xFF8FD8F6),
  });

  final StarField field;
  final double energy;
  final double firstLightPulse;

  /// Per-goal accent tint fed to the star shader (and placeholder disc).
  /// Defaults to the original cyan so existing callers are unaffected.
  final Color color;

  /// Elapsed time in milliseconds.
  final double time;

  /// Camera orientation (radians) driving the star's 3D rotation.
  final double yaw;
  final double pitch;

  /// The compiled star fragment shader, or null while it is still loading.
  final ui.FragmentShader? starShader;

  List<BgStar> get _bgStars => field.bgStars;
  List<DustParticle> get _dust => field.dust;

  @override
  void paint(Canvas canvas, Size size) {
    final double width = size.width;
    final double height = size.height;
    final double minDim = math.min(width, height);

    final double cx = width * 0.5;
    final double cy = height * 0.54;
    final double starRadius = lerpd(minDim * 0.045, minDim * 0.31, smoothstep(0.25, 0.98, energy));

    // Camera parallax: as the view yaws/pitches, background layers slide in the
    // OPPOSITE direction. Using sin() keeps the shift bounded (the continuous
    // auto-spin never lets it drift off-screen) and reads like looking around a
    // fixed star. `unit` is the max travel of the nearest layer.
    final double unit = minDim * 0.06;
    final double panX = -math.sin(yaw) * unit;
    final double panY = -math.sin(pitch) * unit;

    _drawBackground(canvas, width, height, panX, panY);
    _drawNebulaCloud(canvas, cx, cy, minDim * 0.46, panX, panY);
    _drawDust(canvas, cx, cy, starRadius, width, height, panX, panY);
    _drawStar(canvas, cx, cy, width, height);
    _drawVignette(canvas, width, height);
  }

  void _drawBackground(Canvas canvas, double width, double height, double panX, double panY) {
    final Rect rect = Rect.fromLTWH(0, 0, width, height);
    final Offset center = Offset(width * 0.5, height * 0.52);
    final double radius = math.max(width, height) * 0.9;

    final Paint bg =
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            radius,
            const [Color(0xFF0A1C32), Color(0xFF06101F), Color(0xFF030710), Color(0xFF01030A)],
            const [0.0, 0.34, 0.72, 1.0],
          );
    canvas.drawRect(rect, bg);

    final Paint starPaint = Paint()..blendMode = BlendMode.plus;
    for (final s in _bgStars) {
      // Depth from particle size: bigger stars read as nearer, so they parallax
      // more. Small faint stars are "far" and barely move.
      final double depth = 0.25 + smoothstep(0.35, 1.8, s.r) * 0.9;
      final double x = s.x * width + panX * depth;
      final double y = s.y * height + panY * depth;
      final double twinkle = 0.76 + math.sin(time * 0.001 * s.tw + s.ph) * 0.22;

      starPaint.color = const Color(0xFFE9F7FF).withValues(alpha: clampd(s.a * twinkle * 0.58, 0, 0.56));
      canvas.drawCircle(Offset(x, y), s.r, starPaint);

      if (s.r > 1.3 && s.a > 0.6) {
        starPaint.color = const Color(0xFFE9F7FF).withValues(alpha: clampd(s.a * 0.1 * twinkle, 0, 0.2));
        canvas.drawCircle(Offset(x, y), s.r * 2.7, starPaint);
      }
    }
  }

  void _drawNebulaCloud(Canvas canvas, double cx, double cy, double baseRadius, double panX, double panY) {
    final double nebula = 1 - smoothstep(0.35, 0.9, energy);
    if (nebula <= 0.02) return;

    final Paint paint = Paint()..blendMode = BlendMode.plus;

    // The nebula surrounds the star, so it shares (almost) the star's distance:
    // only a gentle parallax so it doesn't detach from the star it feeds.
    const double neb = 0.18;

    for (int i = 0; i < 7; i++) {
      final double phase = time * 0.00015 + i * 1.71;
      final double ox = math.cos(phase) * baseRadius * 0.13;
      final double oy = math.sin(phase * 1.3) * baseRadius * 0.09;
      final double r = baseRadius * (0.52 + i * 0.055) * (1.25 - energy * 0.55);
      final Offset c = Offset(cx + ox + panX * neb, cy + oy + panY * neb);

      paint.shader = ui.Gradient.radial(
        c,
        r,
        [
          const Color(0xFFB9E6FF).withValues(alpha: 0.08 * nebula),
          const Color(0xFF609DDC).withValues(alpha: 0.05 * nebula),
          const Color(0x005A6EFF),
        ],
        const [0.0, 0.42, 1.0],
      );
      canvas.drawCircle(c, r, paint);
    }
  }

  void _drawDust(
    Canvas canvas,
    double cx,
    double cy,
    double starRadius,
    double width,
    double height,
    double panX,
    double panY,
  ) {
    final double core = smoothstep(0.26, 0.66, energy);
    final double pull = smoothstep(0.08, 0.95, energy);
    final double burst = firstLightPulse;
    // As the star finishes forming, the surrounding dust is accreted into the
    // core and fades away — physically it becomes part of the star itself.
    final double absorb = 1 - smoothstep(0.7, 0.98, energy);
    if (absorb <= 0.001) return; // fully accreted: no orbiting dust remains

    // Dust orbits the star, so it moves with the star, only gently parallaxed.
    const double dpar = 0.18;
    cx += panX * dpar;
    cy += panY * dpar;

    final Paint paint = Paint()..blendMode = BlendMode.plus;

    for (final p in _dust) {
      final double orbitSpeed = p.speed + 0.00025 * pull;
      final double angle = p.angle + time * orbitSpeed + pull * 3.8 + math.sin(time * 0.0002 + p.phase) * 0.12;

      final double outerCloud = math.min(width, height) * 0.46;
      final double targetRing = starRadius * lerpd(1.28, 1.02, core);
      final double rawDistance = p.distance * outerCloud;

      double distance = lerpd(rawDistance, targetRing + (p.lane - 0.5) * starRadius * 0.22, pull);

      if (burst > 0.01) {
        distance += math.sin(p.phase + time * 0.008) * burst * 8;
        distance += burst * starRadius * 0.16;
      }

      final double ellipse = 0.78 + p.lane * 0.38;
      final double x = cx + math.cos(angle) * distance;
      final double y = cy + math.sin(angle) * distance * ellipse;

      final double nearCore = smoothstep(starRadius * 1.8, starRadius * 0.85, (distance - starRadius).abs());
      final double alpha =
          (0.10 + p.tint * 0.28) * lerpd(1.0, 0.55, core) * (1 - smoothstep(0.97, 1.0, energy) * 0.35) * absorb;

      final Color blue = p.tint > 0.5 ? const Color(0xFFBEE8FF) : const Color(0xFF7DBEFF);
      paint.shader = null;
      paint.color = blue.withValues(alpha: clampd(alpha + nearCore * 0.18 * absorb, 0, 1));

      canvas.drawCircle(Offset(x, y), p.size * lerpd(1.25, 0.7, core), paint);
    }
  }

  void _drawStar(Canvas canvas, double cx, double cy, double width, double height) {
    final double core = smoothstep(0.24, 0.7, energy);
    if (core <= 0.01) return;

    final double minDim = math.min(width, height);
    final double radius = lerpd(minDim * 0.035, minDim * 0.31, smoothstep(0.25, 0.98, energy));
    final double halo = smoothstep(0.4, 0.9, energy) * 0.96;
    final double bloom = smoothstep(0.935, 1.0, energy) * 0.56;

    final double pulse = math.sin(time * 0.0013) * 0.018 + math.sin(time * 0.00043) * 0.012;
    final double r = radius * (1 + pulse * halo * 0.72 + firstLightPulse * 0.024);
    final Offset center = Offset(cx, cy);

    _drawStarAura(canvas, center, r, halo, bloom);

    final shader = starShader;
    if (shader == null) {
      // Shader not ready yet — draw a simple placeholder disc so the star
      // still appears during the first frame or two.
      final Paint p =
          Paint()
            ..color = color.withValues(alpha: core)
            ..blendMode = BlendMode.plus;
      canvas.drawCircle(center, r, p);
      return;
    }

    // The 3D star is rendered by the fragment shader. We paint it over a
    // bounding rect large enough to contain the body plus its corona/glow.
    shader
      ..setFloat(0, cx) // uCenter.x
      ..setFloat(1, cy) // uCenter.y
      ..setFloat(2, r) // uRadius
      ..setFloat(3, time / 1000.0) // uTime (seconds)
      ..setFloat(4, core) // uCore
      ..setFloat(5, halo) // uHalo
      ..setFloat(6, bloom) // uBloom
      ..setFloat(7, firstLightPulse.clamp(0.0, 1.0)) // uPulse
      ..setFloat(8, yaw) // uYaw
      ..setFloat(9, pitch) // uPitch
      ..setFloat(10, color.r) // uColor.x
      ..setFloat(11, color.g) // uColor.y
      ..setFloat(12, color.b); // uColor.z

    // Must cover the outermost corona layer (see star.frag): up to
    // ~(4.1 + bloom*1.8) * breathe(≈1.0) plus the first-light flash.
    final double reach = r * (3.95 + bloom * 1.45) + firstLightPulse * r * 1.24;
    final Rect bounds = Rect.fromCircle(center: center, radius: reach);

    final Paint paint =
        Paint()
          ..shader = shader
          ..blendMode = BlendMode.plus;
    canvas.drawRect(bounds, paint);
  }

  void _drawStarAura(Canvas canvas, Offset center, double radius, double halo, double bloom) {
    final double bright = clampd(0.34 + energy * 0.5 + halo * 0.18 + bloom * 0.12, 0, 1);
    final double glowRadius = radius * (3.2 + halo * 0.45 + bloom * 0.35);
    final double haloRadius = radius * (1.72 + halo * 0.16);
    final Color accent = Color.lerp(const Color(0xFFFFFFFF), color, 0.6) ?? color;

    final Paint glowPaint =
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(center, glowRadius, [
            color.withValues(alpha: 0.1 * bright),
            color.withValues(alpha: 0.035 * bright),
            color.withValues(alpha: 0.0),
          ], const [
            0.0,
            0.46,
            1.0,
          ]);
    canvas.drawCircle(center, glowRadius, glowPaint);

    final Paint haloPaint =
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(center, haloRadius, [
            accent.withValues(alpha: 0.0),
            accent.withValues(alpha: 0.24 * bright),
            color.withValues(alpha: 0.34 * bright),
            color.withValues(alpha: 0.0),
          ], const [
            0.0,
            0.44,
            0.78,
            1.0,
          ]);
    canvas.drawCircle(center, haloRadius, haloPaint);
  }

  void _drawVignette(Canvas canvas, double width, double height) {
    final Offset center = Offset(width * 0.5, height * 0.52);
    final double inner = math.min(width, height) * 0.16;
    final double outer = math.max(width, height) * 0.72;

    final double innerStop = (inner / outer).clamp(0.0, 0.99);
    final Paint paint =
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            outer,
            [const Color(0x00000000), const Color(0x00000000), const Color(0x29000000), const Color(0x94000000)],
            [0.0, innerStop, lerpd(innerStop, 1.0, 0.72), 1.0],
          );
    canvas.drawRect(Rect.fromLTWH(0, 0, width, height), paint);
  }

  @override
  bool shouldRepaint(StarFormationPainter oldDelegate) {
    return oldDelegate.energy != energy ||
        oldDelegate.firstLightPulse != firstLightPulse ||
        oldDelegate.time != time ||
        oldDelegate.yaw != yaw ||
        oldDelegate.pitch != pitch ||
        oldDelegate.starShader != starShader ||
        oldDelegate.color != color ||
        oldDelegate.field != field;
  }
}
