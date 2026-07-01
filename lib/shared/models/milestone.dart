/// A single step along a goal's journey.
class Milestone {
  const Milestone({
    required this.id,
    required this.goalId,
    required this.title,
    this.completed = false,
    this.completedAt,
  });

  final String id;
  final String goalId;
  final String title;
  final bool completed;
  final DateTime? completedAt;

  Milestone copyWith({bool? completed, DateTime? completedAt}) => Milestone(
        id: id,
        goalId: goalId,
        title: title,
        completed: completed ?? this.completed,
        completedAt: completedAt ?? this.completedAt,
      );
}
