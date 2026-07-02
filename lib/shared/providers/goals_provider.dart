import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/goal.dart';
import '../models/milestone.dart';

const _uuid = Uuid();

/// In-memory store of all goals, seeded with a few journeys across statuses.
///
/// Storage is out of scope for this MVP; state lives only for the session.
class GoalsNotifier extends Notifier<List<Goal>> {
  @override
  List<Goal> build() => _seed();

  /// Create a new journey (a new star) and return its id.
  String create({
    required String title,
    required String intention,
    required Color accent,
    String? unit,
    double? target,
    List<String> milestoneTitles = const [],
  }) {
    final id = _uuid.v4();
    final milestones = milestoneTitles
        .where((t) => t.trim().isNotEmpty)
        .map((t) => Milestone(id: _uuid.v4(), goalId: id, title: t.trim()))
        .toList();
    final trimmedUnit = unit?.trim();
    final goal = Goal(
      id: id,
      title: title.trim(),
      intention: intention.trim(),
      accent: accent,
      status: GoalStatus.active,
      energy: 0.08, // a new, barely-formed nebula
      createdAt: DateTime.now(),
      unit: (trimmedUnit == null || trimmedUnit.isEmpty) ? null : trimmedUnit,
      target: target,
      milestones: milestones,
    );
    state = [...state, goal];
    return id;
  }

  Goal? byId(String id) {
    for (final g in state) {
      if (g.id == id) return g;
    }
    return null;
  }

  /// Brighten a goal after a visit. Energy eases toward 1; status may promote
  /// from dormant back to active. Never punishes absence.
  ///
  /// Measured goals (those with a target) keep their star pinned to the
  /// progress fraction instead — a visit alone shouldn't push the star past
  /// what the numbers show. Use [logProgress] to move a measured star.
  void recordVisitEnergy(String goalId, {double delta = 0.09}) {
    state = [
      for (final g in state)
        if (g.id == goalId)
          g.copyWith(
            energy: (g.target != null && g.target! > 0)
                ? g.energy
                : (g.energy + delta).clamp(0.0, 1.0),
            status: g.status == GoalStatus.dormant ? GoalStatus.active : g.status,
            lastVisitedAt: DateTime.now(),
          )
        else
          g,
    ];
  }

  /// Add [amount] to a goal's measured progress (e.g. +25 pages). Negative
  /// amounts are allowed (a correction) but progress never drops below 0, and
  /// never exceeds [Goal.target] when one is set. Logging progress also gently
  /// brightens the star, and reaching the target promotes to completed.
  void logProgress(String goalId, double amount) {
    final g = byId(goalId);
    if (g == null) return;
    setProgressTotal(goalId, g.progress + amount);
  }

  /// Set a goal's measured progress to an absolute [total] and re-derive the
  /// star + status from it. This is the single place that keeps a measured
  /// star in step with its numbers, used both by [logProgress] and by callers
  /// that recompute the total from a progress-entry log (edit / delete).
  ///
  /// [total] is clamped to `[0, target]`. Without a target, the star gets a
  /// gentle nudge instead of tracking a fraction, and energy never dims.
  void setProgressTotal(String goalId, double total) {
    state = [
      for (final g in state)
        if (g.id == goalId)
          () {
            final target = g.target;
            var next = total;
            if (next < 0) next = 0;
            if (target != null && target > 0 && next > target) next = target;
            final reached = target != null && target > 0 && next >= target;
            final double energy;
            if (target != null && target > 0) {
              energy = (next / target).clamp(0.0, 1.0).toDouble();
            } else {
              energy = (g.energy + 0.06).clamp(0.0, 1.0);
            }
            return g.copyWith(
              progress: next,
              energy: energy < g.energy ? g.energy : energy,
              status: reached
                  ? GoalStatus.completed
                  : (g.status == GoalStatus.dormant ? GoalStatus.active : g.status),
              completedAt: reached ? DateTime.now() : g.completedAt,
              lastVisitedAt: DateTime.now(),
            );
          }()
        else
          g,
    ];
  }

  void toggleMilestone(String goalId, String milestoneId) {
    state = [
      for (final g in state)
        if (g.id == goalId)
          g.copyWith(
            milestones: [
              for (final m in g.milestones)
                if (m.id == milestoneId)
                  m.copyWith(
                    completed: !m.completed,
                    completedAt: m.completed ? null : DateTime.now(),
                  )
                else
                  m,
            ],
          )
        else
          g,
    ];
  }

  void setStatus(String goalId, GoalStatus status) {
    state = [
      for (final g in state)
        if (g.id == goalId)
          g.copyWith(
            status: status,
            completedAt: status == GoalStatus.completed ? DateTime.now() : g.completedAt,
            closedAt: status == GoalStatus.closedChapter ? DateTime.now() : g.closedAt,
          )
        else
          g,
    ];
  }
}

final goalsProvider = NotifierProvider<GoalsNotifier, List<Goal>>(GoalsNotifier.new);

/// Look up a single goal by id (rebuilds only when that goal changes shape).
final goalByIdProvider = Provider.family<Goal?, String>((ref, id) {
  final goals = ref.watch(goalsProvider);
  for (final g in goals) {
    if (g.id == id) return g;
  }
  return null;
});

// --- seed data --------------------------------------------------------------

List<Goal> _seed() {
  final now = DateTime.now();
  Goal g(String id, String title, String intention, Color accent, GoalStatus status,
          double energy, int daysAgo, List<String> milestones,
          {String? unit, double? target, double progress = 0}) =>
      Goal(
        id: id,
        title: title,
        intention: intention,
        accent: accent,
        status: status,
        // When a goal is measured, its star must match the progress fraction
        // (same rule as logProgress) so 40% progress can't show a full star.
        energy: (target != null && target > 0)
            ? (progress / target).clamp(0.0, 1.0).toDouble()
            : energy,
        unit: unit,
        target: target,
        progress: progress,
        createdAt: now.subtract(Duration(days: daysAgo)),
        lastVisitedAt: now.subtract(Duration(days: (daysAgo / 3).floor())),
        milestones: [
          for (int i = 0; i < milestones.length; i++)
            Milestone(
              id: '$id-m$i',
              goalId: id,
              title: milestones[i],
              completed: i == 0,
              completedAt: i == 0 ? now.subtract(Duration(days: daysAgo - 2)) : null,
            ),
        ],
      );

  return [
    g('seed-book', 'Write my first book', 'To finally tell the story I keep carrying.',
        const Color(0xFFFFD56B), GoalStatus.active, 0.62, 120,
        ['Outline the chapters', 'Write 10,000 words', 'Finish a full draft'],
        unit: 'words', target: 50000, progress: 18400),
    g('seed-run', 'Run a half marathon', 'To feel strong and steady in my own body.',
        const Color(0xFF6FDFFF), GoalStatus.active, 0.34, 60,
        ['First 5k without stopping', 'Reach 10k', 'Race day'],
        unit: 'km', target: 21, progress: 8),
    g('seed-piano', 'Learn to play piano', 'Because I always wished I had.',
        const Color(0xFF8D6BFF), GoalStatus.dormant, 0.16, 200,
        ['Learn the keys', 'Play a full song']),
    g('seed-garden', 'Grow a small garden', 'A quiet place that is only mine.',
        const Color(0xFF7BE4AE), GoalStatus.completed, 0.98, 300,
        ['Prepare the soil', 'First sprout', 'First harvest']),
  ];
}
