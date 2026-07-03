import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../shared/atmosphere.dart';
import '../../../shared/models/goal.dart';
import '../../../shared/widgets/star_glyph.dart';
import '../../../star_formation/star_formation.dart';

/// A goal placed in the Universe: its model plus a deterministic normalised
/// position (0..1) derived from its id so the star never jumps between builds.
class _PlacedGoal {
  _PlacedGoal(this.goal, this.pos, this.radius);
  final Goal goal;
  final Offset pos; // normalised 0..1
  final double radius; // px, resolved at paint time via a base scale
}

/// The full-screen Universe: one shared starfield backdrop + all goal-stars as
/// cheap glow discs, animated by a single ticker. Tapping a star invokes
/// [onTapGoal]. No per-star widgets or shaders — that keeps it at 60fps.
class UniverseCanvas extends StatefulWidget {
  const UniverseCanvas({
    super.key,
    required this.goals,
    required this.field,
    required this.onTapGoal,
    this.atmosphere = Atmosphere.deepSpace,
  });

  final List<Goal> goals;
  final StarField field;

  /// The selected sky mood; shifts the backdrop gradient + a faint star tint.
  final Atmosphere atmosphere;

  /// Invoked with the tapped goal and the screen-space centre of its star (in
  /// global logical pixels), so a route transition can fly toward that point.
  final void Function(Goal goal, Offset screenCenter) onTapGoal;

  @override
  State<UniverseCanvas> createState() => _UniverseCanvasState();
}

class _UniverseCanvasState extends State<UniverseCanvas> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  // Tracks the pan/zoom applied by the InteractiveViewer so taps can be mapped
  // from screen space back into the untransformed canvas (scene) space.
  final TransformationController _transform = TransformationController();

  @override
  void initState() {
    super.initState();
    // One shared ticker drives twinkle/pulse for the whole scene.
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _transform.dispose();
    super.dispose();
  }

  /// Deterministic normalised position + relative size for each goal.
  List<_PlacedGoal> _place(List<Goal> goals) {
    final placed = <_PlacedGoal>[];
    for (final g in goals) {
      final rand = Mulberry32(g.id.hashCode & 0x7fffffff);
      // Keep stars off the extreme edges and away from the top control zone.
      final x = 0.12 + rand.next() * 0.76;
      final y = 0.16 + rand.next() * 0.66;
      // Active/completed stars read larger and closer; dormant ones smaller.
      final base = 0.5 + g.energy * 0.7;
      placed.add(_PlacedGoal(g, Offset(x, y), base));
    }
    return placed;
  }

  @override
  Widget build(BuildContext context) {
    final placed = _place(widget.goals);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        // One layer inside the viewer: gradient, background starfield and the
        // goal-stars all pan/zoom together. The background stars are generated
        // on the fly per visible tile, so dragging into empty space always
        // reveals fresh stars instead of a black void.
        return InteractiveViewer(
          transformationController: _transform,
          constrained: false,
          minScale: 1.0,
          maxScale: 4.0,
          boundaryMargin: const EdgeInsets.all(double.infinity),
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) {
                final hit = _hitTest(details.localPosition, placed, size);
                if (hit != null) {
                  // The star's centre in scene space, mapped through the current
                  // pan/zoom into screen space, so the route can fly toward it.
                  final sceneCenter = Offset(hit.pos.dx * size.width, hit.pos.dy * size.height);
                  final screenCenter = MatrixUtils.transformPoint(_transform.value, sceneCenter);
                  widget.onTapGoal(hit.goal, screenCenter);
                }
              },
              // Repaints on both the twinkle ticker and any pan/zoom so the
              // gradient + tiled stars follow the visible region.
              child: AnimatedBuilder(
                animation: Listenable.merge([_controller, _transform]),
                builder: (context, _) {
                  return CustomPaint(
                    size: size,
                    painter: _UniversePainter(
                      placed: placed,
                      t: _controller.value,
                      transform: _transform.value,
                      viewport: size,
                      atmosphere: widget.atmosphere,
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  /// Nearest star within a comfortable touch radius (>= 44px target).
  _PlacedGoal? _hitTest(Offset p, List<_PlacedGoal> placed, Size size) {
    final base = math.min(size.width, size.height) * 0.05;
    _PlacedGoal? best;
    double bestDist = double.infinity;
    for (final pg in placed) {
      final center = Offset(pg.pos.dx * size.width, pg.pos.dy * size.height);
      final touchR = math.max(28.0, base * pg.radius * 1.6);
      final d = (center - p).distance;
      if (d < touchR && d < bestDist) {
        best = pg;
        bestDist = d;
      }
    }
    return best;
  }
}

/// Side of one background-star tile in scene pixels. Space is divided into a
/// grid of these; each tile deterministically seeds its own stars from its
/// integer coordinates, so the same region always regenerates identically.
const double _kTile = 320.0;

/// Roughly how many background stars each tile contains.
const int _kStarsPerTile = 10;

/// Paints the whole scene — gradient backdrop, an infinite tiled starfield, and
/// the goal-stars — all in scene coordinates so they pan/zoom together. The
/// background is generated per visible tile rather than from a fixed list, so
/// dragging into empty space always reveals fresh, stable stars.
class _UniversePainter extends CustomPainter {
  _UniversePainter({
    required this.placed,
    required this.t,
    required this.transform,
    required this.viewport,
    required this.atmosphere,
  });

  final List<_PlacedGoal> placed;
  final double t; // 0..1 loop
  final Matrix4 transform; // scene -> screen, from the InteractiveViewer
  final Size viewport; // screen size in logical px
  final Atmosphere atmosphere; // sky mood: backdrop gradient + star tint

  @override
  void paint(Canvas canvas, Size size) {
    // Map the four screen corners back into scene space to find the region the
    // user is currently looking at (accounts for both pan and zoom).
    final inv = Matrix4.tryInvert(transform);
    final Rect visible = inv == null ? (Offset.zero & size) : _sceneBounds(inv, viewport);

    _paintBackground(canvas, visible);
    _paintTiledStars(canvas, visible);
    _paintGoalStars(canvas, size);
  }

  /// The scene-space axis-aligned bounds of the visible viewport.
  Rect _sceneBounds(Matrix4 inv, Size vp) {
    final corners = [
      _apply(inv, Offset.zero),
      _apply(inv, Offset(vp.width, 0)),
      _apply(inv, Offset(0, vp.height)),
      _apply(inv, Offset(vp.width, vp.height)),
    ];
    var minX = double.infinity, minY = double.infinity;
    var maxX = -double.infinity, maxY = -double.infinity;
    for (final c in corners) {
      minX = math.min(minX, c.dx);
      minY = math.min(minY, c.dy);
      maxX = math.max(maxX, c.dx);
      maxY = math.max(maxY, c.dy);
    }
    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }

  Offset _apply(Matrix4 m, Offset p) => MatrixUtils.transformPoint(m, p);

  void _paintBackground(Canvas canvas, Rect visible) {
    // Fill the whole visible region so no black shows regardless of pan/zoom.
    // Keep the radial glow anchored on the original viewport centre so the
    // "core" of the sky stays put as the user drifts around it.
    final center = Offset(viewport.width * 0.5, viewport.height * 0.5);
    final bg = Paint()
      ..shader = ui.Gradient.radial(
        center,
        math.max(viewport.width, viewport.height) * 0.9,
        atmosphere.skyStops,
        atmosphere.skyStopPos,
        TileMode.clamp,
      );
    canvas.drawRect(visible, bg);
  }

  /// Generate + paint background stars for every tile overlapping [visible].
  void _paintTiledStars(Canvas canvas, Rect visible) {
    final starPaint = Paint()..blendMode = BlendMode.plus;
    final col0 = (visible.left / _kTile).floor();
    final col1 = (visible.right / _kTile).ceil();
    final row0 = (visible.top / _kTile).floor();
    final row1 = (visible.bottom / _kTile).ceil();

    for (int cx = col0; cx < col1; cx++) {
      for (int cy = row0; cy < row1; cy++) {
        // Seed unique per tile so its stars are stable across pans/rebuilds.
        final seed = _hashTile(cx, cy);
        final rand = Mulberry32(seed);
        for (int i = 0; i < _kStarsPerTile; i++) {
          final x = (cx + rand.next()) * _kTile;
          final y = (cy + rand.next()) * _kTile;
          final r = 0.32 + rand.next() * 1.12;
          final a = 0.12 + rand.next() * 0.58;
          final tw = 0.4 + rand.next() * 2.8;
          final ph = rand.next() * math.pi * 2;
          final twinkle = 0.72 + math.sin(t * math.pi * 2 * tw + ph) * 0.24;
          starPaint.color = atmosphere.tintBias.withValues(alpha: (a * twinkle).clamp(0.0, 0.54));
          canvas.drawCircle(Offset(x, y), r, starPaint);
        }
      }
    }
  }

  /// Deterministic 32-bit hash of a tile's integer coordinates.
  int _hashTile(int cx, int cy) {
    int h = 0x811c9dc5;
    h = (h ^ (cx & 0xffff)) & 0xffffffff;
    h = (h * 0x01000193) & 0xffffffff;
    h = (h ^ (cx >> 16 & 0xffff)) & 0xffffffff;
    h = (h * 0x01000193) & 0xffffffff;
    h = (h ^ (cy & 0xffff)) & 0xffffffff;
    h = (h * 0x01000193) & 0xffffffff;
    h = (h ^ (cy >> 16 & 0xffff)) & 0xffffffff;
    h = (h * 0x01000193) & 0xffffffff;
    return h & 0x7fffffff;
  }

  void _paintGoalStars(Canvas canvas, Size size) {
    final base = math.min(size.width, size.height) * 0.05;
    for (final pg in placed) {
      final center = Offset(pg.pos.dx * size.width, pg.pos.dy * size.height);
      // Each star pulses at its own phase so the sky shimmers, not blinks.
      final phase = (t + (pg.goal.id.hashCode & 0xff) / 255.0) % 1.0;
      paintStarGlyph(
        canvas,
        center,
        radius: base * pg.radius,
        color: pg.goal.accent,
        energy: pg.goal.energy,
        pulse: phase,
      );
    }
  }

  @override
  bool shouldRepaint(_UniversePainter old) =>
      old.t != t || old.placed != placed || old.transform != transform || old.atmosphere != atmosphere;
}
