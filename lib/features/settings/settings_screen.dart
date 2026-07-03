import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/atmosphere.dart';
import '../../shared/providers/atmosphere_provider.dart';
import '../../shared/providers/locale_provider.dart';

/// The technical/system layer, clearly separated from journey content
/// (spec §5.4). Minimal stub for the MVP — most rows are non-functional, but
/// Language is live so the app can be switched between English and Vietnamese.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final atmosphere = ref.watch(atmosphereProvider);

    // (icon, label) for the placeholder rows below the live pickers.
    final rows = <(IconData, String)>[
      (Icons.person_outline, l10n.settingsAccount),
      (Icons.notifications_none, l10n.settingsNotifications),
      (Icons.widgets_outlined, l10n.settingsWidgets),
      (Icons.lock_outline, l10n.settingsPrivacy),
      (Icons.download_outlined, l10n.settingsExportData),
      (Icons.star_outline, l10n.settingsPremium),
      (Icons.info_outline, l10n.settingsAbout),
    ];

    return Scaffold(
      backgroundColor: HorizonColors.bgPrimary,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(l10n.tabSettings,
                  style: HorizonType.serif(const TextStyle(fontSize: 32, fontWeight: FontWeight.w600))),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.language_outlined, color: HorizonColors.textSecondary),
              title: Text(l10n.settingsLanguage, style: const TextStyle(fontSize: 16)),
              subtitle: Text(
                _localeLabel(l10n, locale),
                style: const TextStyle(fontSize: 13, color: HorizonColors.textTertiary),
              ),
              trailing: const Icon(Icons.chevron_right, color: HorizonColors.textTertiary),
              onTap: () => _showLanguageSheet(context, ref),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: _AtmosphereSwatch(atmosphere: atmosphere),
              title: Text(l10n.atmosphereTitle, style: const TextStyle(fontSize: 16)),
              subtitle: Text(
                atmosphere.label(l10n),
                style: const TextStyle(fontSize: 13, color: HorizonColors.textTertiary),
              ),
              trailing: const Icon(Icons.chevron_right, color: HorizonColors.textTertiary),
              onTap: () => _showAtmosphereSheet(context, ref),
            ),
            const Divider(color: HorizonColors.border, height: 24),
            for (final row in rows)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(row.$1, color: HorizonColors.textSecondary),
                title: Text(row.$2, style: const TextStyle(fontSize: 16)),
                trailing: const Icon(Icons.chevron_right, color: HorizonColors.textTertiary),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: HorizonColors.elevated,
                    content: Text(l10n.commonComingSoon(row.$2)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Human label for the current locale choice (null == follow device).
  String _localeLabel(AppLocalizations l10n, Locale? locale) {
    return switch (locale?.languageCode) {
      'en' => l10n.languageEnglish,
      'vi' => l10n.languageVietnamese,
      _ => l10n.languageSystemDefault,
    };
  }

  void _showLanguageSheet(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.read(localeProvider);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: HorizonColors.bgSecondary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(HorizonRadii.modal)),
      ),
      builder: (sheetContext) {
        // (label, locale) — null locale means "follow the device".
        final options = <(String, Locale?)>[
          (l10n.languageSystemDefault, null),
          (l10n.languageEnglish, const Locale('en')),
          (l10n.languageVietnamese, const Locale('vi')),
        ];
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(l10n.settingsLanguage,
                      style: HorizonType.serif(
                          const TextStyle(fontSize: 20, fontWeight: FontWeight.w600))),
                ),
              ),
              for (final option in options)
                RadioListTile<String?>(
                  value: option.$2?.languageCode,
                  groupValue: current?.languageCode,
                  activeColor: HorizonColors.warmCore,
                  title: Text(option.$1, style: const TextStyle(fontSize: 16)),
                  onChanged: (_) {
                    ref.read(localeProvider.notifier).setLocale(option.$2);
                    Navigator.of(sheetContext).pop();
                  },
                ),
              Gap.md,
            ],
          ),
        );
      },
    );
  }

  void _showAtmosphereSheet(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.read(atmosphereProvider);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: HorizonColors.bgSecondary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(HorizonRadii.modal)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(l10n.atmosphereTitle,
                      style: HorizonType.serif(
                          const TextStyle(fontSize: 20, fontWeight: FontWeight.w600))),
                ),
              ),
              for (final a in Atmosphere.values)
                RadioListTile<Atmosphere>(
                  value: a,
                  groupValue: current,
                  activeColor: HorizonColors.warmCore,
                  secondary: _AtmosphereSwatch(atmosphere: a),
                  title: Text(a.label(l10n), style: const TextStyle(fontSize: 16)),
                  onChanged: (_) {
                    ref.read(atmosphereProvider.notifier).setAtmosphere(a);
                    Navigator.of(sheetContext).pop();
                  },
                ),
              Gap.md,
            ],
          ),
        );
      },
    );
  }
}

/// A small round gradient chip previewing an [Atmosphere]'s sky.
class _AtmosphereSwatch extends StatelessWidget {
  const _AtmosphereSwatch({required this.atmosphere});
  final Atmosphere atmosphere;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: HorizonColors.border),
        gradient: RadialGradient(
          colors: atmosphere.skyStops,
          stops: atmosphere.skyStopPos,
        ),
      ),
    );
  }
}
