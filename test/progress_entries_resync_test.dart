// Editing or deleting a progress entry re-derives the goal's total from the
// remaining entry log (the source of truth), keeping the two in step.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:horizon/shared/providers/goals_provider.dart';
import 'package:horizon/shared/providers/progress_entries_provider.dart';

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  ProgressEntriesNotifier entries() =>
      container.read(progressEntriesProvider.notifier);
  double progressOf(String goalId) =>
      container.read(goalsProvider.notifier).byId(goalId)!.progress;

  // 'seed-run' is an unmeasured-of-nothing goal in the seed set: unit 'km',
  // target 21, progress 8. We reset it to a clean log and assert re-derivation.
  const goalId = 'seed-run';

  test('adding entries sets the goal total to their sum', () {
    // Seed already logs 4 + 4 = 8 km for seed-run.
    expect(progressOf(goalId), 8);

    entries().add(goalId, 3);
    expect(progressOf(goalId), 11); // 4 + 4 + 3
  });

  test('editing an entry re-derives the total from the log', () {
    // Newest-first: the just-added entry is at the front.
    entries().add(goalId, 3); // total 11
    final added = container.read(progressEntriesForGoalProvider(goalId)).first;

    entries().edit(added.id, 10); // 4 + 4 + 10
    expect(progressOf(goalId), 18);

    // A negative correction is allowed and lowers the total.
    entries().edit(added.id, -2); // 4 + 4 - 2
    expect(progressOf(goalId), 6);
  });

  test('deleting an entry re-derives the total from the remaining log', () {
    entries().add(goalId, 3); // total 11
    final added = container.read(progressEntriesForGoalProvider(goalId)).first;

    entries().remove(added.id); // back to 4 + 4
    expect(progressOf(goalId), 8);
    expect(container.read(progressEntriesForGoalProvider(goalId)).length, 2);
  });

  test('re-derived total is clamped to the target', () {
    // seed-run target is 21 km; a huge edit cannot push progress past it.
    entries().add(goalId, 5);
    final added = container.read(progressEntriesForGoalProvider(goalId)).first;

    entries().edit(added.id, 1000); // 4 + 4 + 1000 -> clamped to 21
    expect(progressOf(goalId), 21);
  });

  test('total never drops below zero even with a large negative correction', () {
    entries().add(goalId, 3); // total 11
    final added = container.read(progressEntriesForGoalProvider(goalId)).first;

    entries().edit(added.id, -1000); // 4 + 4 - 1000 -> clamped to 0
    expect(progressOf(goalId), 0);
  });
}
