import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/goal.dart';
import 'goals_provider.dart';

/// A calm roll-up of the whole universe for the Dashboard overview.
class LifeSummary {
  const LifeSummary({
    required this.active,
    required this.dormant,
    required this.completed,
    required this.closedChapters,
  });

  final int active;
  final int dormant;
  final int completed;
  final int closedChapters;

  int get total => active + dormant + completed + closedChapters;
}

final lifeSummaryProvider = Provider<LifeSummary>((ref) {
  final goals = ref.watch(goalsProvider);
  int count(GoalStatus s) => goals.where((g) => g.status == s).length;
  return LifeSummary(
    active: count(GoalStatus.active),
    dormant: count(GoalStatus.dormant),
    completed: count(GoalStatus.completed),
    closedChapters: count(GoalStatus.closedChapter),
  );
});
