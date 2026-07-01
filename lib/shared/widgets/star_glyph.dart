import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Paints one cheap, accent-tinted glow star: a hot near-white core, an accent
/// halo, and a soft outer glow. Three radial-gradient circles — light enough to
/// draw hundreds at 60fps, so it backs both the Universe canvas and small chips.
///
/// This deliberately does NOT run the GLSL shader; that is reserved for the
/// single Goal Detail hero. Feed [energy] (0..1) to size/brighten the star and
/// [pulse] (0..1, one shared ticker) for a gentle breathing shimmer.
void paintStarGlyph(
  Canvas canvas,
  Offset center, {
  required double radius,
  required Color color,
  double energy = 1.0,
  double pulse = 0.0,
  double dustAmount = 0.0,
}) {
  final double breathe = 1 + math.sin(pulse * math.pi * 2) * 0.06;
  final double bright = (0.35 + energy * 0.65).clamp(0.0, 1.0);
  final double r = radius * breathe;

  // Soft outer glow.
  final glowPaint = Paint()
    ..blendMode = BlendMode.plus
    ..shader = RadialGradient(
      colors: [
        color.withValues(alpha: 0.28 * bright),
        color.withValues(alpha: 0.0),
      ],
    ).createShader(Rect.fromCircle(center: center, radius: r * 3.4));
  canvas.drawCircle(center, r * 3.4, glowPaint);

  // Accent halo.
  final haloPaint = Paint()
    ..blendMode = BlendMode.plus
    ..shader = RadialGradient(
      colors: [
        Color.lerp(Colors.white, color, 0.6)!.withValues(alpha: 0.9 * bright),
        color.withValues(alpha: 0.0),
      ],
    ).createShader(Rect.fromCircle(center: center, radius: r * 1.8));
  canvas.drawCircle(center, r * 1.8, haloPaint);

  // Hot near-white core.
  final corePaint = Paint()
    ..blendMode = BlendMode.plus
    ..shader = RadialGradient(
      colors: [
        Colors.white.withValues(alpha: bright),
        Color.lerp(Colors.white, color, 0.7)!.withValues(alpha: 0.7 * bright),
        color.withValues(alpha: 0.0),
      ],
      stops: const [0.0, 0.5, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: r));
  canvas.drawCircle(center, r, corePaint);
}

/// A small inline star chip (e.g. list rows), sized by [size].
class StarChip extends StatelessWidget {
  const StarChip({super.key, required this.color, this.size = 20, this.energy = 1.0});

  final Color color;
  final double size;
  final double energy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _StarChipPainter(color, energy)),
    );
  }
}

class _StarChipPainter extends CustomPainter {
  _StarChipPainter(this.color, this.energy);
  final Color color;
  final double energy;

  @override
  void paint(Canvas canvas, Size size) {
    paintStarGlyph(
      canvas,
      size.center(Offset.zero),
      radius: size.width * 0.22,
      color: color,
      energy: energy,
    );
  }

  @override
  bool shouldRepaint(_StarChipPainter old) => old.color != color || old.energy != energy;
}
