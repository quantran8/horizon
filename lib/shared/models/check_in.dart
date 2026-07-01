/// A mood recorded during a visit to a goal.
enum Mood {
  calm('Calm', '🌙'),
  hopeful('Hopeful', '✨'),
  tired('Tired', '💤'),
  proud('Proud', '🌟'),
  unsure('Unsure', '🌫️');

  const Mood(this.label, this.glyph);
  final String label;
  final String glyph;
}

/// A single visit / check-in to a goal.
class CheckIn {
  const CheckIn({
    required this.id,
    required this.goalId,
    required this.createdAt,
    this.note,
    this.mood,
  });

  final String id;
  final String goalId;
  final DateTime createdAt;
  final String? note;
  final Mood? mood;
}
