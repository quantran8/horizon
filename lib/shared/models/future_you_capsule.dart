/// State of a Light Capsule / Future You letter.
enum CapsuleStatus {
  scheduled('Scheduled'),
  readyToOpen('Ready to open'),
  opened('Opened'),
  archived('Archived');

  const CapsuleStatus(this.label);
  final String label;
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
