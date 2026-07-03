import '../../l10n/app_localizations.dart';
import 'goal.dart';

/// Gentle, emotional descriptions of a goal's star stage (spec tone: presence,
/// not productivity metrics).
extension GoalStarState on Goal {
  String starStateText(AppLocalizations l10n) {
    switch (stage) {
      case StarStage.nebula:
        return l10n.starStateNebula;
      case StarStage.gathering:
        return l10n.starStateGathering;
      case StarStage.core:
        return l10n.starStateCore;
      case StarStage.firstLight:
        return l10n.starStateFirstLight;
      case StarStage.youngStar:
        return l10n.starStateYoungStar;
    }
  }
}
