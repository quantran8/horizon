import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// Discrete lifecycle stages of the forming star, derived from [energy].
enum StarStage {
  nebula('Nebula'),
  gathering('Gathering'),
  core('Core'),
  firstLight('First Light'),
  youngStar('Young Star');

  const StarStage(this.label);
  final String label;

  static StarStage fromEnergy(double energy) {
    if (energy < 0.25) return StarStage.nebula;
    if (energy < 0.52) return StarStage.gathering;
    if (energy < 0.82) return StarStage.core;
    if (energy < 0.97) return StarStage.firstLight;
    return StarStage.youngStar;
  }
}

/// Drives a [StarFormationView] from outside the widget.
///
/// Expose one of these and call [setEnergy], [formStar], [firstLight] or
/// [reset] to control the animation. The view eases the displayed [energy]
/// toward [targetEnergy] each frame, so callers only set a target.
///
/// This is a [ChangeNotifier]; the view listens and repaints. Callers that want
/// to reflect state in their own UI can also listen (e.g. for [stage]).
class StarFormationController extends ChangeNotifier {
  StarFormationController({double initialEnergy = 0.08})
      : _energy = initialEnergy,
        _targetEnergy = initialEnergy;

  double _energy;
  double _targetEnergy;
  double _firstLightPulse = 0;

  // Emotional feedback pulses (each 0..1, self-decaying in [advance]). They
  // mirror [_firstLightPulse]: a trigger snaps the value to 1, then it eases
  // back down every frame. Motion serves emotion — all decays are slow/soft.
  double _comebackPulse = 0; // returning after absence: dust re-gathers, warm lift
  double _milestonePulse = 0; // small celebratory flare + a single slow meteor
  double _recedePulse = 0; // the moment a star is let to rest

  // Persistent: once a star is dormant its light stays present but reads dimmer
  // and slightly smaller/farther. Unlike the pulses this does not decay.
  bool _dormant = false;

  // A transient "gather" the user drives by pressing and holding the star
  // (see the check-in visit gesture). While held it ramps toward 1, pulling the
  // surrounding dust inward and warming the core; on release it eases back.
  double _gather = 0;
  double _gatherTarget = 0;

  // 3D orientation of the star (radians) and its angular velocity (rad/frame).
  double _yaw = 0.4;
  double _pitch = 0.15;
  double _yawVel = 0;
  double _pitchVel = 0;
  bool _dragging = false;

  /// Idle spin applied when the user isn't dragging (rad per 16.67 ms frame).
  double autoSpin = 0.0016;

  /// How much orientation velocity carries over each frame (0..1). Higher =
  /// more inertia / longer glide after a flick.
  double spinFriction = 0.94;

  /// The eased, currently-displayed energy (0..1).
  double get energy => _energy;

  /// The value [energy] is animating toward (0..1).
  double get targetEnergy => _targetEnergy;

  /// Decaying flash triggered by [firstLight] (0..1).
  double get firstLightPulse => _firstLightPulse;

  /// Decaying warm lift triggered by [comeback] (0..1).
  double get comebackPulse => _comebackPulse;

  /// Decaying celebratory flare triggered by [milestone] (0..1).
  double get milestonePulse => _milestonePulse;

  /// Decaying "let to rest" motion triggered by [recede] (0..1).
  double get recedePulse => _recedePulse;

  /// Whether the star is resting: still lit, but dimmer and slightly farther.
  bool get dormant => _dormant;

  /// Eased hold-to-visit gather (0..1); pulls dust inward and warms the core.
  double get gather => _gather;

  /// Camera yaw around the vertical axis (radians).
  double get yaw => _yaw;

  /// Camera pitch around the horizontal axis (radians).
  double get pitch => _pitch;

  /// Current lifecycle stage, derived from [energy].
  StarStage get stage => StarStage.fromEnergy(_energy);

  // --- rotation control ---------------------------------------------------

  /// Begin an interactive drag; stops idle spin and inertia.
  void beginDrag() {
    _dragging = true;
    _yawVel = 0;
    _pitchVel = 0;
  }

  /// Rotate by a raw drag delta (e.g. pixels). [sensitivity] maps px→radians.
  void dragBy(double dx, double dy, {double sensitivity = 0.008}) {
    _yaw += dx * sensitivity;
    // Clamp pitch so the poles can't flip past vertical.
    _pitch = (_pitch + dy * sensitivity).clamp(-1.3, 1.3);
    // Track velocity so a flick keeps spinning after release.
    _yawVel = dx * sensitivity;
    _pitchVel = dy * sensitivity;
    notifyListeners();
  }

  /// End an interactive drag; remaining velocity becomes inertial glide.
  void endDrag() {
    _dragging = false;
  }

  /// Set the energy the star eases toward. [value] is clamped to 0..1.
  void setEnergy(double value) {
    final v = value.clamp(0.0, 1.0);
    if (v == _targetEnergy) return;
    _targetEnergy = v;
    notifyListeners();
  }

  /// Collapse dust into a bright core (target 72%).
  void formStar() => setEnergy(0.72);

  /// Ignite the star: jump to full energy and fire the first-light flash.
  void firstLight() {
    _targetEnergy = 1;
    _firstLightPulse = 1;
    notifyListeners();
  }

  /// Returning after an absence: the star wakes. Clears dormancy and fires a
  /// soft warm lift while the dust briefly re-gathers.
  void comeback() {
    _dormant = false;
    _comebackPulse = 1;
    notifyListeners();
  }

  /// A milestone was reached: a small, calm flare (and a single slow meteor,
  /// drawn by the painter from this pulse). Not confetti.
  void milestone() {
    _milestonePulse = 1;
    notifyListeners();
  }

  /// Let the star rest: it stays lit but reads dimmer and slightly farther.
  /// Fires a gentle settling motion and marks the star dormant.
  void recede() {
    _dormant = true;
    _recedePulse = 1;
    notifyListeners();
  }

  // --- hold-to-visit gather ------------------------------------------------

  /// Begin pressing/holding the star to visit it; dust starts drawing inward.
  void beginGather() {
    _gatherTarget = 1;
    notifyListeners();
  }

  /// Release the hold; the gather eases back out. Callers commit the visit
  /// (e.g. record energy) separately and may fire [comeback] for the payoff.
  void endGather() {
    _gatherTarget = 0;
    notifyListeners();
  }

  /// Return to the initial nebula state immediately.
  void reset() {
    _energy = 0.08;
    _targetEnergy = 0.08;
    _firstLightPulse = 0;
    _comebackPulse = 0;
    _milestonePulse = 0;
    _recedePulse = 0;
    _dormant = false;
    _gather = 0;
    _gatherTarget = 0;
    _yaw = 0.4;
    _pitch = 0.15;
    _yawVel = 0;
    _pitchVel = 0;
    notifyListeners();
  }

  /// Advance the simulation by [dtMs] milliseconds. Called by the view's ticker
  /// (not usually invoked directly). Always returns true because the star spins
  /// continuously, so the view keeps ticking.
  bool advance(double dtMs) {
    final double f = dtMs / 16.67;

    _energy += (_targetEnergy - _energy) * (1 - math.pow(0.92, f));
    _firstLightPulse *= math.pow(0.955, f).toDouble();
    // Emotional pulses decay a touch slower than first-light so they read as
    // calm settling motions rather than a quick flash.
    _comebackPulse *= math.pow(0.965, f).toDouble();
    _milestonePulse *= math.pow(0.972, f).toDouble();
    _recedePulse *= math.pow(0.962, f).toDouble();
    // Gather eases toward its target (held = 1, released = 0) each frame.
    _gather += (_gatherTarget - _gather) * (1 - math.pow(0.86, f));
    if ((_energy - _targetEnergy).abs() < 1e-4) _energy = _targetEnergy;
    if (_firstLightPulse < 1e-3) _firstLightPulse = 0;
    if (_comebackPulse < 1e-3) _comebackPulse = 0;
    if (_milestonePulse < 1e-3) _milestonePulse = 0;
    if (_recedePulse < 1e-3) _recedePulse = 0;
    if ((_gather - _gatherTarget).abs() < 1e-4) _gather = _gatherTarget;

    // Rotation: while dragging the user sets the angle directly; otherwise the
    // star glides on leftover velocity and settles into a slow idle spin.
    if (!_dragging) {
      _yaw += _yawVel * f;
      _pitch += _pitchVel * f;
      final double friction = math.pow(spinFriction, f).toDouble();
      _yawVel *= friction;
      _pitchVel *= friction;
      // Idle tumble around the horizontal (X) axis once inertia has died down —
      // the star rolls top-over-bottom rather than turning like a carousel.
      _pitch += autoSpin * f;
      // Keep pitch bounded to one turn so the float never grows without limit.
      if (_pitch > math.pi) _pitch -= 2 * math.pi;
      if (_pitch < -math.pi) _pitch += 2 * math.pi;
      notifyListeners();
    }

    return true;
  }
}
