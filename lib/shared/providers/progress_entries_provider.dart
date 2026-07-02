import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/progress_entry.dart';
import 'goals_provider.dart';

const _uuid = Uuid();

/// In-memory log of every progress update, newest first. Entries are the
/// source of truth for a goal's measured total: adding, editing, or deleting
/// an entry recomputes [Goal.progress] via [GoalsNotifier.setProgressTotal].
class ProgressEntriesNotifier extends Notifier<List<ProgressEntry>> {
  ProgressEntriesNotifier({List<ProgressEntry>? initial}) : _initial = initial;

  final List<ProgressEntry>? _initial;

  @override
  List<ProgressEntry> build() => _initial ?? const [];

  /// Record an [amount] logged against [goalId] and sync the goal's total.
  void add(String goalId, double amount) {
    final entry = ProgressEntry(
      id: _uuid.v4(),
      goalId: goalId,
      amount: amount,
      createdAt: DateTime.now(),
    );
    state = [entry, ...state];
    _syncGoal(goalId);
  }

  /// Change a logged entry's [amount] and re-derive the goal's total.
  void edit(String entryId, double amount) {
    String? goalId;
    state = [
      for (final e in state)
        if (e.id == entryId) () {
          goalId = e.goalId;
          return e.copyWith(amount: amount);
        }()
        else e,
    ];
    if (goalId != null) _syncGoal(goalId!);
  }

  /// Remove a logged entry and re-derive the goal's total.
  void remove(String entryId) {
    String? goalId;
    for (final e in state) {
      if (e.id == entryId) {
        goalId = e.goalId;
        break;
      }
    }
    final gid = goalId;
    if (gid == null) return;
    state = state.where((e) => e.id != entryId).toList();
    _syncGoal(gid);
  }

  /// Re-derive a goal's total from the sum of its remaining entry amounts.
  void _syncGoal(String goalId) {
    final total = state
        .where((e) => e.goalId == goalId)
        .fold<double>(0, (sum, e) => sum + e.amount);
    ref.read(goalsProvider.notifier).setProgressTotal(goalId, total);
  }
}

final progressEntriesProvider =
    NotifierProvider<ProgressEntriesNotifier, List<ProgressEntry>>(
  () => ProgressEntriesNotifier(initial: _seed()),
);

/// Progress entries for a single goal, newest first.
final progressEntriesForGoalProvider =
    Provider.family<List<ProgressEntry>, String>((ref, goalId) {
  return ref.watch(progressEntriesProvider).where((e) => e.goalId == goalId).toList();
});

// --- seed data --------------------------------------------------------------

/// Seed entries whose sums match the seeded goal totals (18400 words, 8 km),
/// so the history reads as a plausible trail toward the numbers already shown.
List<ProgressEntry> _seed() {
  final now = DateTime.now();
  ProgressEntry e(String goalId, int daysAgo, double amount) => ProgressEntry(
        id: '$goalId-pe-$daysAgo',
        goalId: goalId,
        amount: amount,
        createdAt: now.subtract(Duration(days: daysAgo)),
      );
  return [
    e('seed-book', 1, 2400),
    e('seed-book', 4, 6000),
    e('seed-book', 9, 10000),
    e('seed-run', 2, 4),
    e('seed-run', 6, 4),
  ];
}
