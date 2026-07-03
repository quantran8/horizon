import '../../l10n/app_localizations.dart';

/// A mood recorded during a visit to a goal.
enum Mood {
  calm('🌙'),
  hopeful('✨'),
  tired('💤'),
  proud('🌟'),
  unsure('🌫️');

  const Mood(this.glyph);

  /// The emoji shown on the mood chip (locale-independent).
  final String glyph;

  /// Localized display label for this mood.
  String label(AppLocalizations l10n) => switch (this) {
        Mood.calm => l10n.moodCalm,
        Mood.hopeful => l10n.moodHopeful,
        Mood.tired => l10n.moodTired,
        Mood.proud => l10n.moodProud,
        Mood.unsure => l10n.moodUnsure,
      };
}

/// A single visit / check-in to a goal.
class CheckIn {
  const CheckIn({
    required this.id,
    required this.goalId,
    required this.createdAt,
    this.note,
    this.mood,
  });

  final String id;
  final String goalId;
  final DateTime createdAt;
  final String? note;
  final Mood? mood;
}
