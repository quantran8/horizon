import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../shared/models/goal.dart';
import '../../../shared/providers/check_ins_provider.dart';
import '../../../shared/widgets/glass_card.dart';
import 'progress_card.dart';
import 'progress_history.dart';

/// The analytical layer for ONE goal: summary, milestones, check-in history.
/// Scoped to this goal only — no other goals or global stats (spec §5.2).
class GoalDashboardTab extends ConsumerWidget {
  const GoalDashboardTab({super.key, required this.goal});
  final Goal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final checkIns = ref.watch(checkInsForGoalProvider(goal.id));
    final doneMilestones = goal.milestones.where((m) => m.completed).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
      children: [
        if (goal.unit != null) ...[
          ProgressCard(goal: goal),
          Gap.lg,
          const _Header('Progress history'),
          Gap.sm,
          ProgressHistory(goal: goal),
          Gap.lg,
        ],
        GlassCard(
          child: Row(
            children: [
              _Stat(label: 'Status', value: goal.status.label),
              _Stat(label: 'Visits', value: '${checkIns.length}'),
              _Stat(label: 'Milestones', value: '$doneMilestones/${goal.milestones.length}'),
            ],
          ),
        ),
        Gap.lg,
        const _Header('Check-in history'),
        Gap.sm,
        if (checkIns.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('No visits yet.',
                style: TextStyle(color: HorizonColors.textTertiary, fontSize: 14)),
          )
        else
          for (final c in checkIns)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (c.mood != null) ...[
                      Text(c.mood!.glyph, style: const TextStyle(fontSize: 18)),
                      Gap.md,
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.note ?? 'Visited', style: const TextStyle(fontSize: 14, height: 1.4)),
                          const SizedBox(height: 4),
                          Text(_shortDate(c.createdAt),
                              style: const TextStyle(fontSize: 12, color: HorizonColors.textTertiary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12, color: HorizonColors.textTertiary)),
          ],
        ),
      );
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.6,
          color: HorizonColors.textTertiary,
        ),
      );
}

String _shortDate(DateTime d) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${months[d.month - 1]} ${d.day}, ${d.year}';
}
