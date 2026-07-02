import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/check_in/check_in_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/goal_detail/goal_detail_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/universe/universe_screen.dart';
import '../shared/widgets/app_tab_shell.dart';
import 'star_travel_transition.dart';

final _rootKey = GlobalKey<NavigatorState>();

/// App route map (spec §4). Tabs live in a [StatefulShellRoute] so each keeps
/// its own nav state; goal / check-in flows sit above the shell and cover the
/// tab bar as calm full-screen experiences. Creating a goal is a modal bottom
/// sheet (see `showCreateGoalSheet`), not a route.
final router = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/universe',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => AppTabShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [GoRoute(path: '/universe', builder: (_, _) => const UniverseScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/dashboard', builder: (_, _) => const DashboardScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen())]),
      ],
    ),
    GoRoute(
      path: '/goal/:goalId',
      parentNavigatorKey: _rootKey,
      pageBuilder: (_, state) => starTravelPage(
        key: state.pageKey,
        origin: state.extra is StarTravelOrigin ? state.extra as StarTravelOrigin : null,
        child: GoalDetailScreen(goalId: state.pathParameters['goalId']!),
      ),
    ),
    GoRoute(
      path: '/check-in/:goalId',
      parentNavigatorKey: _rootKey,
      builder: (_, state) => CheckInScreen(goalId: state.pathParameters['goalId']!),
    ),
  ],
);
