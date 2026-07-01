import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../shared/models/goal.dart';
import '../../shared/models/star_state_text.dart';
import '../../shared/providers/goals_provider.dart';
import '../../shared/widgets/segmented_control.dart';
import '../../star_formation/star_formation.dart';
import 'widgets/dashboard_tab.dart';
import 'widgets/journey_tab.dart';

/// One journey rendered as a living star formation, with Journey | Dashboard
/// segments. Default segment: Journey (spec §5.2).
class GoalDetailScreen extends ConsumerStatefulWidget {
  const GoalDetailScreen({super.key, required this.goalId});
  final String goalId;

  @override
  ConsumerState<GoalDetailScreen> createState() => _GoalDetailScreenState();
}

class _GoalDetailScreenState extends ConsumerState<GoalDetailScreen> {
  late final StarFormationController _starController;
  int _segment = 0; // 0 = Journey, 1 = Dashboard

  @override
  void initState() {
    super.initState();
    _starController = StarFormationController();
  }

  @override
  void dispose() {
    _starController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final goal = ref.watch(goalByIdProvider(widget.goalId));

    if (goal == null) {
      return const Scaffold(
        backgroundColor: HorizonColors.bgPrimary,
        body: Center(child: Text('This journey is no longer here.')),
      );
    }

    // Keep the hero star's energy in sync with the goal's accumulated energy.
    _starController.setEnergy(goal.energy);

    return Scaffold(
      backgroundColor: HorizonColors.bgPrimary,
      body: Column(
        children: [
          _TopBar(goal: goal),
          _Hero(goal: goal, controller: _starController),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: HorizonSegmentedControl(
              segments: const ['Journey', 'Dashboard'],
              selectedIndex: _segment,
              onChanged: (i) => setState(() => _segment = i),
            ),
          ),
          Expanded(
            child: _segment == 0 ? JourneyTab(goal: goal) : GoalDashboardTab(goal: goal),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.goal, required this.controller});
  final Goal goal;
  final StarFormationController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The one place we run the real GLSL star — a single hero star.
          StarFormationView(controller: controller, color: goal.accent),
          Positioned(
            bottom: 16,
            child: Column(
              children: [
                Text(
                  goal.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(goal.starStateText, style: TextStyle(fontSize: 14, color: goal.accent.withValues(alpha: 0.9))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.goal});
  final Goal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: HorizonColors.textPrimary),
            onPressed: () => context.pop(),
          ),
          const Spacer(),
          PopupMenuButton<GoalStatus>(
            icon: const Icon(Icons.more_horiz, color: HorizonColors.textPrimary),
            color: HorizonColors.elevated,
            onSelected: (s) => ref.read(goalsProvider.notifier).setStatus(goal.id, s),
            itemBuilder: (_) => [
              const PopupMenuItem(value: GoalStatus.dormant, child: Text('Let it rest (dormant)')),
              const PopupMenuItem(value: GoalStatus.completed, child: Text('Mark completed')),
              const PopupMenuItem(value: GoalStatus.closedChapter, child: Text('Close this chapter')),
            ],
          ),
        ],
      ),
    );
  }
}
