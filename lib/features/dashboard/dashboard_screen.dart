import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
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
    return Scaffold(
      backgroundColor: HorizonColors.bgPrimary,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 16, 24, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Dashboard', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600)),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('A quiet look across all your journeys.',
                    style: TextStyle(fontSize: 14, color: HorizonColors.textTertiary)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: HorizonSegmentedControl(
                segments: const ['Overview', 'Journeys', 'Memories', 'Future You'],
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
    final s = ref.watch(lifeSummaryProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
      children: [
        GlassCard(
          child: Row(
            children: [
              _Metric(value: s.active, label: 'Active'),
              _Metric(value: s.dormant, label: 'Dormant'),
              _Metric(value: s.completed, label: 'Completed'),
            ],
          ),
        ),
        Gap.md,
        Text('You are tending ${s.total} ${s.total == 1 ? 'journey' : 'journeys'}.',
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
              child: Text(status.label.toUpperCase(),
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
                    goal.lastVisitedAt != null ? 'Last visited ${_shortDate(goal.lastVisitedAt!)}' : 'Not visited yet',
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
    final memories = ref.watch(memoriesProvider);
    if (memories.isEmpty) {
      return const _EmptyArchive('Memories will appear here when a moment feels worth keeping.');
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
                Text(m.text, style: const TextStyle(fontSize: 15, height: 1.5)),
                const SizedBox(height: 8),
                Text('${goal?.title ?? 'A journey'} · ${_shortDate(m.createdAt)}',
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
    final capsules = ref.watch(futureYouProvider);
    if (capsules.isEmpty) {
      return const _EmptyArchive('Write something small for a future version of you.');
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
                      Text(goal?.title ?? 'A journey',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 2),
                      Text('${c.status.label} · opens ${_shortDate(c.openAt)}',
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
              style: const TextStyle(fontSize: 15, color: HorizonColors.textTertiary, height: 1.6)),
        ),
      );
}

String _shortDate(DateTime d) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${months[d.month - 1]} ${d.day}, ${d.year}';
}
