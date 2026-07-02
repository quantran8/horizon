/// A single logged change to a goal's measured progress (e.g. +25 pages).
///
/// Entries are the source of truth for [Goal.progress]: the goal's total is
/// the sum of its entry amounts, so editing or deleting an entry re-derives
/// the total. Amounts may be negative (a correction).
class ProgressEntry {
  const ProgressEntry({
    required this.id,
    required this.goalId,
    required this.amount,
    required this.createdAt,
  });

  final String id;
  final String goalId;

  /// The delta logged (e.g. +25, or -5 for a correction).
  final double amount;
  final DateTime createdAt;

  ProgressEntry copyWith({double? amount}) => ProgressEntry(
        id: id,
        goalId: goalId,
        amount: amount ?? this.amount,
        createdAt: createdAt,
      );
}
