import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../shared/atmosphere.dart';
import 'star_field.dart';
import 'star_formation_controller.dart';
import 'star_formation_painter.dart';

/// A self-contained, reusable star-formation animation.
///
/// Drop it anywhere and it renders the animated nebula → blue-star scene,
/// filling its parent. Drive it with a [StarFormationController]:
///
/// ```dart
/// final controller = StarFormationController();
/// // ...
/// StarFormationView(controller: controller);
/// // ...
/// controller.formStar();
/// ```
///
/// If no [controller] is given, the view creates and owns one; obtain it via
/// [StarFormationView.of] or by supplying your own. The view handles the ticker
/// and asynchronous shader loading internally.
class StarFormationView extends StatefulWidget {
  const StarFormationView({
    super.key,
    this.controller,
    this.field,
    this.shaderAsset = 'shaders/star.frag',
    this.color = const Color(0xFF8FD8F6),
    this.onVisitCommitted,
    this.atmosphere = Atmosphere.deepSpace,
    this.capsuleCount = 0,
    this.memoryCount = 0,
    this.unopenedCapsule = false,
  });

  /// External controller. If null, the view manages its own.
  final StarFormationController? controller;

  /// Per-goal accent tint for the star. Defaults to the original cyan.
  final Color color;

  /// Pre-generated scene data. If null, a default field is generated once.
  final StarField? field;

  /// Asset path of the fragment shader used to render the 3D star.
  final String shaderAsset;

  /// If set, the star becomes press-to-visit: holding it gathers the dust
  /// inward (via the controller), and releasing after the hold begins fires
  /// this callback so the owner can commit a visit. When null the star is
  /// rotate-only (e.g. small/ambient uses), unchanged from before.
  final VoidCallback? onVisitCommitted;

  /// The selected sky mood behind the star.
  final Atmosphere atmosphere;

  /// Number of Future You capsules orbiting this star (decorative).
  final int capsuleCount;

  /// Number of Living Memories drifting in orbit (decorative; capped in paint).
  final int memoryCount;

  /// Whether at least one capsule is still sealed (drawn slightly brighter).
  final bool unopenedCapsule;

  @override
  State<StarFormationView> createState() => _StarFormationViewState();
}

class _StarFormationViewState extends State<StarFormationView> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late StarField _field;
  StarFormationController? _internalController;

  ui.FragmentShader? _starShader;

  double _time = 0; // ms
  Duration _lastElapsed = Duration.zero;

  StarFormationController get _controller => widget.controller ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = StarFormationController();
    }
    _field = widget.field ?? StarField.generate();
    _loadShader();
    _ticker = createTicker(_onTick)..start();
  }

  Future<void> _loadShader() async {
    final program = await ui.FragmentProgram.fromAsset(widget.shaderAsset);
    if (!mounted) return;
    setState(() => _starShader = program.fragmentShader());
  }

  void _onTick(Duration elapsed) {
    final double now = elapsed.inMicroseconds / 1000.0; // ms
    double dt = _lastElapsed == Duration.zero ? 16.67 : now - _lastElapsed.inMicroseconds / 1000.0;
    _lastElapsed = elapsed;
    dt = math.min(32, dt);
    if (dt < 0) dt = 0;

    _controller.advance(dt);
    setState(() => _time = now);
  }

  @override
  void didUpdateWidget(StarFormationView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Adopt/relinquish an internal controller if the external one appears/vanishes.
    if (widget.controller != null && _internalController != null) {
      _internalController!.dispose();
      _internalController = null;
    } else if (widget.controller == null && _internalController == null) {
      _internalController = StarFormationController();
    }
    if (widget.field != null && widget.field != _field) {
      _field = widget.field!;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _internalController?.dispose();
    _starShader?.dispose();
    super.dispose();
  }

  /// Whether a hold-to-visit gather is currently in progress (guards commit).
  bool _gathering = false;

  @override
  Widget build(BuildContext context) {
    final canVisit = widget.onVisitCommitted != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (_) => _controller.beginDrag(),
      onPanUpdate: (d) => _controller.dragBy(d.delta.dx, d.delta.dy),
      onPanEnd: (_) => _controller.endDrag(),
      // Press-and-hold to visit: the long-press win over the pan recognizer only
      // once the hold threshold passes, so a quick drag still rotates the star.
      onLongPressStart: canVisit
          ? (_) {
              _gathering = true;
              _controller.beginGather();
            }
          : null,
      onLongPressEnd: canVisit
          ? (_) {
              if (_gathering) {
                _gathering = false;
                _controller.endGather();
                widget.onVisitCommitted!();
              }
            }
          : null,
      onLongPressCancel: canVisit
          ? () {
              if (_gathering) {
                _gathering = false;
                _controller.endGather();
              }
            }
          : null,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: StarFormationPainter(
            field: _field,
            energy: _controller.energy,
            firstLightPulse: _controller.firstLightPulse,
            time: _time,
            yaw: _controller.yaw,
            pitch: _controller.pitch,
            starShader: _starShader,
            color: widget.color,
            comebackPulse: _controller.comebackPulse,
            milestonePulse: _controller.milestonePulse,
            recedePulse: _controller.recedePulse,
            dormant: _controller.dormant,
            gather: _controller.gather,
            atmosphere: widget.atmosphere,
            capsuleCount: widget.capsuleCount,
            memoryCount: widget.memoryCount,
            unopenedCapsule: widget.unopenedCapsule,
          ),
        ),
      ),
    );
  }
}
