import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/star_travel_transition.dart';
import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/providers/atmosphere_provider.dart';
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
    final atmosphere = ref.watch(atmosphereProvider);

    return Scaffold(
      backgroundColor: HorizonColors.bgPrimary,
      body: Stack(
        children: [
          Positioned.fill(
            child: UniverseCanvas(
              goals: goals,
              field: field,
              atmosphere: atmosphere,
              onTapGoal: (g, screenCenter) {
                // Hand the tapped star's screen position to the route so the
                // transition flies in from that point (see [starTravelPage]).
                final size = MediaQuery.of(context).size;
                context.push(
                  '/goal/${g.id}',
                  extra: StarTravelOrigin(center: screenCenter, viewport: size, accent: g.accent),
                );
              },
            ),
          ),
          if (goals.isEmpty) const _EmptyUniverse(),
        ],
      ),
    );
  }
}

class _EmptyUniverse extends StatelessWidget {
  const _EmptyUniverse();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: const Alignment(0, 0.35),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: Text(
            AppLocalizations.of(context).universeEmpty,
            textAlign: TextAlign.center,
            style: HorizonType.serif(const TextStyle(
                color: HorizonColors.textTertiary, fontSize: 16, height: 1.6)),
          ),
        ),
      ),
    );
  }
}
