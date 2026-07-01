import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/check_in.dart';

const _uuid = Uuid();

/// In-memory store of all check-ins, newest first. Seeded for the demo goals.
class CheckInsNotifier extends Notifier<List<CheckIn>> {
  @override
  List<CheckIn> build() => _seed();

  void add(String goalId, {String? note, Mood? mood}) {
    final entry = CheckIn(
      id: _uuid.v4(),
      goalId: goalId,
      createdAt: DateTime.now(),
      note: note?.trim().isEmpty ?? true ? null : note!.trim(),
      mood: mood,
    );
    state = [entry, ...state];
  }
}

final checkInsProvider = NotifierProvider<CheckInsNotifier, List<CheckIn>>(CheckInsNotifier.new);

/// Check-ins for a single goal, newest first.
final checkInsForGoalProvider = Provider.family<List<CheckIn>, String>((ref, goalId) {
  return ref.watch(checkInsProvider).where((c) => c.goalId == goalId).toList();
});

List<CheckIn> _seed() {
  final now = DateTime.now();
  CheckIn c(String goalId, int daysAgo, String? note, Mood? mood) => CheckIn(
        id: '$goalId-ci-$daysAgo',
        goalId: goalId,
        createdAt: now.subtract(Duration(days: daysAgo)),
        note: note,
        mood: mood,
      );
  return [
    c('seed-book', 1, 'Wrote two paragraphs I actually like.', Mood.proud),
    c('seed-book', 4, 'Stared at the page a while. Still showed up.', Mood.unsure),
    c('seed-book', 9, null, Mood.calm),
    c('seed-run', 2, 'Managed 4k without walking.', Mood.hopeful),
    c('seed-run', 6, 'Legs heavy but the air was cold and good.', Mood.tired),
    c('seed-garden', 20, 'Everything is green now.', Mood.proud),
  ];
}
