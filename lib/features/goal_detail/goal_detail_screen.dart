import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/atmosphere.dart';
import '../../shared/models/future_you_capsule.dart';
import '../../shared/models/goal.dart';
import '../../shared/models/star_state_text.dart';
import '../../shared/providers/atmosphere_provider.dart';
import '../../shared/providers/future_you_provider.dart';
import '../../shared/providers/goals_provider.dart';
import '../../shared/providers/memories_provider.dart';
import '../../shared/widgets/action_sheet.dart';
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

  // Snapshot of the goal from the previous build, so we can fire emotional
  // motions on *transitions* (status change, a milestone completing) rather
  // than on every rebuild.
  Goal? _prev;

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

  /// Compare the incoming [goal] against the last build and translate any
  /// lifecycle transition into a calm star motion.
  void _reactToTransitions(Goal goal) {
    final prev = _prev;
    // Reflect resting state every build (also handles the first frame).
    if (goal.status == GoalStatus.dormant && !_starController.dormant) {
      _starController.recede();
    } else if (goal.status != GoalStatus.dormant && _starController.dormant) {
      _starController.comeback();
    }
    if (prev != null) {
      final wasDone = prev.milestones.where((m) => m.completed).length;
      final nowDone = goal.milestones.where((m) => m.completed).length;
      // A milestone was newly completed → a small, calm flare.
      if (nowDone > wasDone) _starController.milestone();
    }
    _prev = goal;
  }

  /// Commit a quick, calm visit straight from holding the star: brighten it and
  /// fire a warm comeback pulse. The full form (note/mood/memory) still lives
  /// behind the "Visit this star" button.
  void _commitHoldVisit(Goal goal) {
    ref.read(goalsProvider.notifier).recordVisitEnergy(goal.id);
    _starController.comeback();
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final goal = ref.watch(goalByIdProvider(widget.goalId));

    if (goal == null) {
      return Scaffold(backgroundColor: HorizonColors.bgPrimary, body: Center(child: Text(l10n.journeyGone)));
    }

    _reactToTransitions(goal);

    final atmosphere = ref.watch(atmosphereProvider);
    final capsules = ref.watch(capsulesForGoalProvider(goal.id));
    final memories = ref.watch(memoriesForGoalProvider(goal.id));
    final unopenedCapsule = capsules.any((c) => c.status != CapsuleStatus.opened);

    // Keep the hero star's energy in sync with the goal's accumulated energy.
    _starController.setEnergy(goal.energy);

    // A star counts as "visited today" if its last visit was today; the
    // hold-to-visit hint only shows when it hasn't been.
    final last = goal.lastVisitedAt;
    final now = DateTime.now();
    final visitedToday = last != null && last.year == now.year && last.month == now.month && last.day == now.day;

    return Scaffold(
      backgroundColor: HorizonColors.bgPrimary,
      body: Column(
        children: [
          // Hero bleeds up under the status bar; the top bar floats over it.
          Stack(
            children: [
              _Hero(
                goal: goal,
                controller: _starController,
                showHoldHint: !visitedToday,
                onVisitCommitted: () => _commitHoldVisit(goal),
                atmosphere: atmosphere,
                capsuleCount: capsules.length,
                memoryCount: memories.length,
                unopenedCapsule: unopenedCapsule,
              ),
              Positioned(left: 0, right: 0, top: 0, child: _TopBar(goal: goal)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: HorizonSegmentedControl(
              segments: [l10n.segmentJourney, l10n.segmentGoalDashboard],
              selectedIndex: _segment,
              onChanged: (i) => setState(() => _segment = i),
            ),
          ),
          Expanded(child: _segment == 0 ? JourneyTab(goal: goal) : GoalDashboardTab(goal: goal)),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.goal,
    required this.controller,
    required this.showHoldHint,
    required this.onVisitCommitted,
    required this.atmosphere,
    required this.capsuleCount,
    required this.memoryCount,
    required this.unopenedCapsule,
  });
  final Goal goal;
  final StarFormationController controller;

  /// Show the quiet "Hold to visit" hint (only when not yet visited today).
  final bool showHoldHint;

  /// Called when a hold-to-visit gesture commits on the star.
  final VoidCallback onVisitCommitted;

  /// The selected sky mood behind the star.
  final Atmosphere atmosphere;

  /// Orbiting-body counts derived from this goal's capsules/memories.
  final int capsuleCount;
  final int memoryCount;
  final bool unopenedCapsule;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Let the star bleed up through the status-bar area — ignore the top safe
    // area so the formation feels boundless behind the top bar.
    final topInset = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: 240 + topInset,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The one place we run the real GLSL star — a single hero star.
          StarFormationView(
            controller: controller,
            color: goal.accent,
            onVisitCommitted: onVisitCommitted,
            atmosphere: atmosphere,
            capsuleCount: capsuleCount,
            memoryCount: memoryCount,
            unopenedCapsule: unopenedCapsule,
          ),
          Positioned(
            bottom: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  goal.starStateText(l10n),
                  textAlign: TextAlign.center,
                  style: HorizonType.serif(TextStyle(fontSize: 15, color: goal.accent.withValues(alpha: 0.9))),
                ),
                if (showHoldHint) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.holdToVisit,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: HorizonColors.textTertiary),
                  ),
                ],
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
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(8, MediaQuery.of(context).padding.top, 8, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: HorizonColors.textPrimary),
            onPressed: () => context.pop(),
          ),
          const Spacer(),
          Builder(
            builder:
                (buttonContext) => IconButton(
                  icon: const Icon(Icons.more_horiz, color: HorizonColors.textPrimary),
                  onPressed: () async {
                    final status = await showHorizonMenu<GoalStatus>(
                      context: buttonContext,
                      actions: [
                        HorizonAction(
                          value: GoalStatus.dormant,
                          label: l10n.goalMenuLetRest,
                          icon: Icons.nightlight_round,
                        ),
                        HorizonAction(
                          value: GoalStatus.completed,
                          label: l10n.goalMenuMarkCompleted,
                          icon: Icons.check_circle_outline,
                        ),
                        HorizonAction(
                          value: GoalStatus.closedChapter,
                          label: l10n.goalMenuCloseChapter,
                          icon: Icons.auto_stories_outlined,
                        ),
                      ],
                    );
                    if (status != null) {
                      ref.read(goalsProvider.notifier).setStatus(goal.id, status);
                    }
                  },
                ),
          ),
        ],
      ),
    );
  }
}
