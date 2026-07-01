import 'package:flutter/painting.dart';

import '../../star_formation/star_formation.dart' show StarStage;
import 'milestone.dart';

export '../../star_formation/star_formation.dart' show StarStage;

/// Lifecycle status of a goal (spec §9).
enum GoalStatus {
  active('Active'),
  dormant('Dormant'),
  completed('Completed'),
  closedChapter('Closed Chapter');

  const GoalStatus(this.label);
  final String label;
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
      createdAt: createdAt,
      milestones: milestones ?? this.milestones,
      completedAt: completedAt ?? this.completedAt,
      closedAt: closedAt ?? this.closedAt,
      lastVisitedAt: lastVisitedAt ?? this.lastVisitedAt,
    );
  }
}
