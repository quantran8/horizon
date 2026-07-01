import 'package:flutter/painting.dart';

import '../../app/theme.dart';

/// The accent hues a goal's star can take, drawn from the `design.md` palette.
///
/// Each goal picks one; it tints the star everywhere the goal is rendered
/// (Universe glow disc, Goal Detail shader hero, list chips).
abstract final class AccentPalette {
  static const List<Color> all = [
    HorizonColors.warmCore,
    HorizonColors.orange,
    HorizonColors.pink,
    HorizonColors.nebulaBlue,
    HorizonColors.nebulaPurple,
    HorizonColors.nebulaCyan,
    HorizonColors.memoryGreen,
  ];

  /// A stable accent for [index] (wraps around the palette).
  static Color at(int index) => all[index % all.length];
}
