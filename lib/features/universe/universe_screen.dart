import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../shared/providers/goals_provider.dart';
import '../../shared/providers/star_field_provider.dart';
import 'widgets/universe_canvas.dart';

/// The emotional home: a quiet full-screen map of the user's journeys as stars.
/// No labels, cards, stats, or feeds (spec §5.1) — just the sky and a + button.
class UniverseScreen extends ConsumerWidget {
  const UniverseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider);
    final field = ref.watch(starFieldProvider);

    return Scaffold(
      backgroundColor: HorizonColors.bgPrimary,
      // Lift the button clear of the outer shell's floating tab bar (64px + the
      // bottom safe-area inset), which extends over this screen's body.
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: 64 + MediaQuery.of(context).padding.bottom),
        child: _CreateStarButton(onPressed: () => context.push('/create-goal')),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: UniverseCanvas(goals: goals, field: field, onTapGoal: (g) => context.push('/goal/${g.id}')),
          ),
          if (goals.isEmpty) const _EmptyUniverse(),
        ],
      ),
    );
  }
}

/// A soft floating action button (design.md: 64, circle, soft glow).
class _CreateStarButton extends StatelessWidget {
  const _CreateStarButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF5C8), Color(0xFFFFD56B)],
        ),
        boxShadow: [BoxShadow(color: HorizonColors.warmCore.withValues(alpha: 0.4), blurRadius: 32)],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: const Icon(Icons.add, color: Color(0xFF06111D), size: 28),
        ),
      ),
    );
  }
}

class _EmptyUniverse extends StatelessWidget {
  const _EmptyUniverse();

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: Align(
        alignment: Alignment(0, 0.35),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 48),
          child: Text(
            'A mostly empty sky.\nBegin a journey to light your first star.',
            textAlign: TextAlign.center,
            style: TextStyle(color: HorizonColors.textTertiary, fontSize: 15, height: 1.6),
          ),
        ),
      ),
    );
  }
}
