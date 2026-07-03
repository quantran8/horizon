import '../../l10n/app_localizations.dart';

/// State of a Light Capsule / Future You letter.
enum CapsuleStatus {
  scheduled,
  readyToOpen,
  opened,
  archived;

  /// Localized display label for this status.
  String label(AppLocalizations l10n) => switch (this) {
        CapsuleStatus.scheduled => l10n.capsuleStatusScheduled,
        CapsuleStatus.readyToOpen => l10n.capsuleStatusReadyToOpen,
        CapsuleStatus.opened => l10n.capsuleStatusOpened,
        CapsuleStatus.archived => l10n.capsuleStatusArchived,
      };
}

/// A letter to a future version of the user, sealed until [openAt].
class FutureYouCapsule {
  const FutureYouCapsule({
    required this.id,
    required this.goalId,
    required this.letter,
    required this.createdAt,
    required this.openAt,
    required this.status,
  });

  final String id;
  final String goalId;
  final String letter;
  final DateTime createdAt;
  final DateTime openAt;
  final CapsuleStatus status;

  FutureYouCapsule copyWith({CapsuleStatus? status}) => FutureYouCapsule(
        id: id,
        goalId: goalId,
        letter: letter,
        createdAt: createdAt,
        openAt: openAt,
        status: status ?? this.status,
      );
}
