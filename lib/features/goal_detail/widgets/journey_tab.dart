import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/l10n_utils.dart';
import '../../../shared/models/goal.dart';
import '../../../shared/providers/goals_provider.dart';
import '../../../shared/providers/memories_provider.dart';
import '../../../shared/providers/future_you_provider.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/primary_button.dart';

/// The emotional layer of one goal: presence, memories, milestones, Future You.
/// No percentages, charts, streaks, or guilt language (spec §5.2).
class JourneyTab extends ConsumerWidget {
  const JourneyTab({super.key, required this.goal});
  final Goal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final memories = ref.watch(memoriesForGoalProvider(goal.id));
    final capsules = ref.watch(capsulesForGoalProvider(goal.id));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
      children: [
        PrimaryButton(label: l10n.visitThisStar, onPressed: () => context.push('/check-in/${goal.id}')),
        Gap.lg,
        _SectionHeader(l10n.sectionLightCapsule),
        Gap.sm,
        if (capsules.isEmpty)
          _GentleEmpty(l10n.futureYouEmpty)
        else
          for (final c in capsules)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Icons.mail_outline, color: goal.accent, size: 22),
                    Gap.md,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.status.label(l10n),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(
                            l10n.capsuleOpensOn(shortDate(l10n, c.openAt)),
                            style: const TextStyle(fontSize: 12, color: HorizonColors.textTertiary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        Gap.lg,
        _SectionHeader(l10n.sectionLivingMemories),
        Gap.sm,
        if (memories.isEmpty)
          _GentleEmpty(l10n.memoriesEmpty)
        else
          for (final m in memories)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.text, style: HorizonType.serif(const TextStyle(fontSize: 16, height: 1.5))),
                    const SizedBox(height: 8),
                    Text(shortDate(l10n, m.createdAt),
                        style: const TextStyle(fontSize: 12, color: HorizonColors.textTertiary)),
                  ],
                ),
              ),
            ),
        Gap.lg,
        _SectionHeader(l10n.sectionMilestones),
        Gap.sm,
        if (goal.milestones.isEmpty)
          _GentleEmpty(l10n.milestonesEmpty)
        else
          for (final m in goal.milestones)
            _MilestoneRow(
              title: m.title,
              done: m.completed,
              accent: goal.accent,
              onTap: () => ref.read(goalsProvider.notifier).toggleMilestone(goal.id, m.id),
            ),
      ],
    );
  }
}

class _MilestoneRow extends StatelessWidget {
  const _MilestoneRow({required this.title, required this.done, required this.accent, required this.onTap});
  final String title;
  final bool done;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(done ? Icons.check_circle : Icons.circle_outlined,
                color: done ? accent : HorizonColors.textTertiary, size: 22),
            Gap.md,
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  color: done ? HorizonColors.textSecondary : HorizonColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);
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

class _GentleEmpty extends StatelessWidget {
  const _GentleEmpty(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(text,
            style: const TextStyle(fontSize: 14, color: HorizonColors.textTertiary, height: 1.5)),
      );
}
