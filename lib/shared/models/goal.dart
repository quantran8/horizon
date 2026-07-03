import 'package:flutter/painting.dart';

import '../../l10n/app_localizations.dart';
import '../../star_formation/star_formation.dart' show StarStage;
import 'milestone.dart';

export '../../star_formation/star_formation.dart' show StarStage;

/// Lifecycle status of a goal (spec §9).
enum GoalStatus {
  active,
  dormant,
  completed,
  closedChapter;

  /// Localized display label for this status.
  String label(AppLocalizations l10n) => switch (this) {
        GoalStatus.active => l10n.goalStatusActive,
        GoalStatus.dormant => l10n.goalStatusDormant,
        GoalStatus.completed => l10n.goalStatusCompleted,
        GoalStatus.closedChapter => l10n.goalStatusClosedChapter,
      };
}

/// One journey, rendered as a star. [energy] (0..1) accumulates through
/// check-ins and drives the star's visual [stage] via [StarStage.fromEnergy].
class Goal {
  const Goal({
    required this.id,
    required this.title,
    required this.intention,
    required this.accent,
    required this.status,
    required this.energy,
    required this.createdAt,
    this.unit,
    this.target,
    this.progress = 0,
    this.milestones = const [],
    this.completedAt,
    this.closedAt,
    this.lastVisitedAt,
  });

  final String id;
  final String title;
  final String intention;
  final Color accent;
  final GoalStatus status;

  /// How this journey is measured (e.g. 'pages', 'books', '$', 'km').
  /// Each goal chooses its own unit; null when the goal isn't quantified.
  final String? unit;

  /// The numeric target for [unit] (e.g. 300 pages). Null when unset.
  final double? target;

  /// Accumulated progress toward [target], in [unit] (e.g. 180 pages).
  /// Always ≥ 0; meaningless without a [unit], where it stays 0.
  final double progress;

  /// Fraction of [target] reached (0..1), or null when there's no target
  /// to measure against.
  double? get progressFraction {
    final t = target;
    if (t == null || t <= 0) return null;
    return (progress / t).clamp(0.0, 1.0);
  }

  /// 0..1 accumulated energy; brightens the star as it grows.
  final double energy;

  final DateTime createdAt;
  final List<Milestone> milestones;
  final DateTime? completedAt;
  final DateTime? closedAt;
  final DateTime? lastVisitedAt;

  /// Visual star stage derived from [energy] (reuses the animation package).
  StarStage get stage => StarStage.fromEnergy(energy);

  Goal copyWith({
    String? title,
    String? intention,
    Color? accent,
    GoalStatus? status,
    double? energy,
    String? unit,
    double? target,
    double? progress,
    List<Milestone>? milestones,
    DateTime? completedAt,
    DateTime? closedAt,
    DateTime? lastVisitedAt,
  }) {
    return Goal(
      id: id,
      title: title ?? this.title,
      intention: intention ?? this.intention,
      accent: accent ?? this.accent,
      status: status ?? this.status,
      energy: energy ?? this.energy,
      unit: unit ?? this.unit,
      target: target ?? this.target,
      progress: progress ?? this.progress,
      createdAt: createdAt,
      milestones: milestones ?? this.milestones,
      completedAt: completedAt ?? this.completedAt,
      closedAt: closedAt ?? this.closedAt,
      lastVisitedAt: lastVisitedAt ?? this.lastVisitedAt,
    );
  }
}
