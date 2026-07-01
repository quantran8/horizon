/// A kept moment from a journey — the archive of Living Memories.
class LivingMemory {
  const LivingMemory({
    required this.id,
    required this.goalId,
    required this.createdAt,
    required this.text,
    this.userSaved = true,
  });

  final String id;
  final String goalId;
  final DateTime createdAt;
  final String text;
  final bool userSaved;
}
