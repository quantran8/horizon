import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/l10n_utils.dart';
import '../../shared/models/goal.dart';
import '../../shared/providers/future_you_provider.dart';
import '../../shared/providers/goals_provider.dart';
import '../../shared/providers/life_summary_provider.dart';
import '../../shared/providers/memories_provider.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/segmented_control.dart';
import '../../shared/widgets/star_glyph.dart';

/// The global archive layer: Overview | Journeys | Memories | Future You
/// (spec §5.3). A calm archive, not a command center. Default: Overview.
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: HorizonColors.bgPrimary,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(l10n.dashboardTitle,
                    style: HorizonType.serif(const TextStyle(fontSize: 32, fontWeight: FontWeight.w600))),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(l10n.dashboardSubtitle,
                    style: const TextStyle(fontSize: 14, color: HorizonColors.textTertiary)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: HorizonSegmentedControl(
                segments: [
                  l10n.segmentOverview,
                  l10n.segmentJourneys,
                  l10n.segmentMemories,
                  l10n.segmentFutureYou,
                ],
                selectedIndex: _segment,
                onChanged: (i) => setState(() => _segment = i),
              ),
            ),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    switch (_segment) {
      case 1:
        return const _JourneysSegment();
      case 2:
        return const _MemoriesSegment();
      case 3:
        return const _FutureYouSegment();
      default:
        return const _OverviewSegment();
    }
  }
}

// --- Overview ---------------------------------------------------------------

class _OverviewSegment extends ConsumerWidget {
  const _OverviewSegment();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(lifeSummaryProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
      children: [
        GlassCard(
          child: Row(
            children: [
              _Metric(value: s.active, label: l10n.metricActive),
              _Metric(value: s.dormant, label: l10n.metricDormant),
              _Metric(value: s.completed, label: l10n.metricCompleted),
            ],
          ),
        ),
        Gap.md,
        Text(l10n.tendingJourneys(s.total),
            style: const TextStyle(fontSize: 15, color: HorizonColors.textSecondary)),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});
  final int value;
  final String label;
  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$value', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12, color: HorizonColors.textTertiary)),
          ],
        ),
      );
}

// --- Journeys ---------------------------------------------------------------

class _JourneysSegment extends ConsumerWidget {
  const _JourneysSegment();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final goals = ref.watch(goalsProvider);
    final groups = <GoalStatus, List<Goal>>{};
    for (final g in goals) {
      groups.putIfAbsent(g.status, () => []).add(g);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
      children: [
        for (final status in GoalStatus.values)
          if ((groups[status] ?? []).isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(status.label(l10n).toUpperCase(),
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1.6,
                      color: HorizonColors.textTertiary)),
            ),
            for (final g in groups[status]!) _JourneyRow(goal: g),
          ],
      ],
    );
  }
}

class _JourneyRow extends StatelessWidget {
  const _JourneyRow({required this.goal});
  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        onTap: () => context.push('/goal/${goal.id}'),
        child: Row(
          children: [
            StarChip(color: goal.accent, energy: goal.energy, size: 32),
            Gap.md,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(goal.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Text(
                    goal.lastVisitedAt != null
                        ? l10n.lastVisited(shortDate(l10n, goal.lastVisitedAt!))
                        : l10n.notVisitedYet,
                    style: const TextStyle(fontSize: 12, color: HorizonColors.textTertiary),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: HorizonColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

// --- Memories ---------------------------------------------------------------

class _MemoriesSegment extends ConsumerWidget {
  const _MemoriesSegment();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final memories = ref.watch(memoriesProvider);
    if (memories.isEmpty) {
      return _EmptyArchive(l10n.memoriesEmpty);
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
      itemCount: memories.length,
      itemBuilder: (context, i) {
        final m = memories[i];
        final goal = ref.watch(goalByIdProvider(m.goalId));
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GlassCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.text, style: HorizonType.serif(const TextStyle(fontSize: 16, height: 1.5))),
                const SizedBox(height: 8),
                Text('${goal?.title ?? l10n.commonAJourney} · ${shortDate(l10n, m.createdAt)}',
                    style: const TextStyle(fontSize: 12, color: HorizonColors.textTertiary)),
              ],
            ),
          ),
        );
      },
    );
  }
}

// --- Future You -------------------------------------------------------------

class _FutureYouSegment extends ConsumerWidget {
  const _FutureYouSegment();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final capsules = ref.watch(futureYouProvider);
    if (capsules.isEmpty) {
      return _EmptyArchive(l10n.futureYouEmpty);
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
      itemCount: capsules.length,
      itemBuilder: (context, i) {
        final c = capsules[i];
        final goal = ref.watch(goalByIdProvider(c.goalId));
        final opened = c.status.name == 'opened';
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GlassCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Icon(opened ? Icons.drafts_outlined : Icons.mail_outline,
                    color: goal?.accent ?? HorizonColors.warmCore, size: 22),
                Gap.md,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(goal?.title ?? l10n.commonAJourney,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 2),
                      Text(l10n.capsuleOpens(c.status.label(l10n), shortDate(l10n, c.openAt)),
                          style: const TextStyle(fontSize: 12, color: HorizonColors.textTertiary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmptyArchive extends StatelessWidget {
  const _EmptyArchive(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: Text(text,
              textAlign: TextAlign.center,
              style: HorizonType.serif(const TextStyle(
                  fontSize: 16, color: HorizonColors.textTertiary, height: 1.6))),
        ),
      );
}
