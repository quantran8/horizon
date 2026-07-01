/// Reusable star-formation animation.
///
/// Public API:
///  - [StarFormationView]       — the animated scene widget
///  - [StarFormationController] — drives it (energy, formStar, firstLight, reset)
///  - [StarControlPanel]        — optional glass UI bound to a controller
///  - [StarField]               — reproducible scene data (stars + dust)
///  - [StarStage]               — lifecycle stages derived from energy
library;

export 'star_control_panel.dart';
export 'star_field.dart';
export 'star_math.dart' show Mulberry32, smoothstep, lerpd, clampd;
export 'star_formation_controller.dart';
export 'star_formation_painter.dart';
export 'star_formation_view.dart';
