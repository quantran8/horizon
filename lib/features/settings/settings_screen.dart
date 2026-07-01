import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// The technical/system layer, clearly separated from journey content
/// (spec §5.4). Minimal stub for the MVP — rows are non-functional.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _rows = [
    (Icons.person_outline, 'Account'),
    (Icons.notifications_none, 'Notifications'),
    (Icons.palette_outlined, 'Appearance'),
    (Icons.widgets_outlined, 'Widgets'),
    (Icons.lock_outline, 'Privacy'),
    (Icons.download_outlined, 'Export Data'),
    (Icons.star_outline, 'Premium'),
    (Icons.info_outline, 'About Horizon'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HorizonColors.bgPrimary,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text('Settings', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600)),
            ),
            for (final row in _rows)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(row.$1, color: HorizonColors.textSecondary),
                title: Text(row.$2, style: const TextStyle(fontSize: 16)),
                trailing: const Icon(Icons.chevron_right, color: HorizonColors.textTertiary),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: HorizonColors.elevated,
                    content: Text('${row.$2} — coming soon'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
