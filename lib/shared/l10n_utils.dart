import '../l10n/app_localizations.dart';

/// A short, localized date like "Jul 3, 2026" (en) / "3 thg 07, 2026" (vi).
///
/// Uses the app's own month abbreviations so the wording matches the chosen
/// language without pulling in full intl date formatting.
String shortDate(AppLocalizations l10n, DateTime d) {
  final months = <String>[
    l10n.monthJan, l10n.monthFeb, l10n.monthMar, l10n.monthApr,
    l10n.monthMay, l10n.monthJun, l10n.monthJul, l10n.monthAug,
    l10n.monthSep, l10n.monthOct, l10n.monthNov, l10n.monthDec,
  ];
  return l10n.dateShort(months[d.month - 1], d.day, d.year);
}
