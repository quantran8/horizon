import 'goal.dart';

/// Gentle, emotional descriptions of a goal's star stage (spec tone: presence,
/// not productivity metrics).
extension GoalStarState on Goal {
  String get starStateText {
    switch (stage) {
      case StarStage.nebula:
        return 'A nebula is gathering';
      case StarStage.gathering:
        return 'Light is gathering';
      case StarStage.core:
        return 'A core is forming';
      case StarStage.firstLight:
        return 'First Light is forming';
      case StarStage.youngStar:
        return 'A young star, shining';
    }
  }
}
