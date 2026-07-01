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
    List<String> milestoneTitles = const [],
  }) {
    final id = _uuid.v4();
    final milestones = milestoneTitles
        .where((t) => t.trim().isNotEmpty)
        .map((t) => Milestone(id: _uuid.v4(), goalId: id, title: t.trim()))
        .toList();
    final goal = Goal(
      id: id,
      title: title.trim(),
      intention: intention.trim(),
      accent: accent,
      status: GoalStatus.active,
      energy: 0.08, // a new, barely-formed nebula
      createdAt: DateTime.now(),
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
  void recordVisitEnergy(String goalId, {double delta = 0.09}) {
    state = [
      for (final g in state)
        if (g.id == goalId)
          g.copyWith(
            energy: (g.energy + delta).clamp(0.0, 1.0),
            status: g.status == GoalStatus.dormant ? GoalStatus.active : g.status,
            lastVisitedAt: DateTime.now(),
          )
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
          double energy, int daysAgo, List<String> milestones) =>
      Goal(
        id: id,
        title: title,
        intention: intention,
        accent: accent,
        status: status,
        energy: energy,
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
        ['Outline the chapters', 'Write 10,000 words', 'Finish a full draft']),
    g('seed-run', 'Run a half marathon', 'To feel strong and steady in my own body.',
        const Color(0xFF6FDFFF), GoalStatus.active, 0.34, 60,
        ['First 5k without stopping', 'Reach 10k', 'Race day']),
    g('seed-piano', 'Learn to play piano', 'Because I always wished I had.',
        const Color(0xFF8D6BFF), GoalStatus.dormant, 0.16, 200,
        ['Learn the keys', 'Play a full song']),
    g('seed-garden', 'Grow a small garden', 'A quiet place that is only mine.',
        const Color(0xFF7BE4AE), GoalStatus.completed, 0.98, 300,
        ['Prepare the soil', 'First sprout', 'First harvest']),
  ];
}
