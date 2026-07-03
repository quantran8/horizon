import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../features/create_goal/create_goal_screen.dart';
import '../../l10n/app_localizations.dart';

/// The bottom-tab shell wrapping Universe | Dashboard | Settings. Each tab is a
/// branch of a [StatefulNavigationShell], so tabs keep their own nav state.
class AppTabShell extends StatelessWidget {
  const AppTabShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _tabs = [
    (icon: Icons.auto_awesome_outlined, active: Icons.auto_awesome),
    (icon: Icons.grid_view_outlined, active: Icons.grid_view_rounded),
    (icon: Icons.settings_outlined, active: Icons.settings),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = [l10n.tabUniverse, l10n.tabDashboard, l10n.tabSettings];
    return Scaffold(
      backgroundColor: HorizonColors.bgPrimary,
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: HorizonColors.border),
              color: const Color(0xF00A0F1E),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                for (int i = 0; i < _tabs.length; i++) ...[
                  Expanded(
                    child: _TabItem(
                      data: _tabs[i],
                      label: labels[i],
                      selected: navigationShell.currentIndex == i,
                      onTap: () => navigationShell.goBranch(
                        i,
                        initialLocation: i == navigationShell.currentIndex,
                      ),
                    ),
                  ),
                  // Slot the create-star action between the last two tabs.
                  if (i == _tabs.length - 2)
                    _CreateStarButton(
                      onPressed: () async {
                        final id = await showCreateGoalSheet(context);
                        if (id != null && context.mounted) context.push('/goal/$id');
                      },
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The create-star action, seated in the center of the tab bar. A soft warm
/// disc that echoes the stars it creates.
class _CreateStarButton extends StatelessWidget {
  const _CreateStarButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF5C8), Color(0xFFFFD56B)],
          ),
          boxShadow: [BoxShadow(color: HorizonColors.warmCore.withValues(alpha: 0.4), blurRadius: 20)],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: const Icon(Icons.add, color: Color(0xFF06111D), size: 24),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({required this.data, required this.label, required this.selected, required this.onTap});

  final ({IconData icon, IconData active}) data;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? HorizonColors.textPrimary : HorizonColors.textTertiary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(selected ? data.active : data.icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
