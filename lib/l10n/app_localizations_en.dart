// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Horizon';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSave => 'Save';

  @override
  String get commonEdit => 'Edit';

  @override
  String commonComingSoon(String feature) {
    return '$feature — coming soon';
  }

  @override
  String get commonDismiss => 'Dismiss';

  @override
  String get commonAJourney => 'A journey';

  @override
  String get journeyGone => 'This journey is no longer here.';

  @override
  String get tabUniverse => 'Universe';

  @override
  String get tabDashboard => 'Dashboard';

  @override
  String get tabSettings => 'Settings';

  @override
  String get universeEmpty => 'A mostly empty sky.\nBegin a journey to light your first star.';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get dashboardSubtitle => 'A quiet look across all your journeys.';

  @override
  String get segmentOverview => 'Overview';

  @override
  String get segmentJourneys => 'Journeys';

  @override
  String get segmentMemories => 'Memories';

  @override
  String get segmentFutureYou => 'Future You';

  @override
  String get metricActive => 'Active';

  @override
  String get metricDormant => 'Dormant';

  @override
  String get metricCompleted => 'Completed';

  @override
  String tendingJourneys(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You are tending $count journeys.',
      one: 'You are tending $count journey.',
    );
    return '$_temp0';
  }

  @override
  String lastVisited(String date) {
    return 'Last visited $date';
  }

  @override
  String get notVisitedYet => 'Not visited yet';

  @override
  String get memoriesEmpty => 'Memories will appear here when a moment feels worth keeping.';

  @override
  String get futureYouEmpty => 'Write something small for a future version of you.';

  @override
  String capsuleOpens(String status, String date) {
    return '$status · opens $date';
  }

  @override
  String get goalStatusActive => 'Active';

  @override
  String get goalStatusDormant => 'Dormant';

  @override
  String get goalStatusCompleted => 'Completed';

  @override
  String get goalStatusClosedChapter => 'Closed Chapter';

  @override
  String get capsuleStatusScheduled => 'Scheduled';

  @override
  String get capsuleStatusReadyToOpen => 'Ready to open';

  @override
  String get capsuleStatusOpened => 'Opened';

  @override
  String get capsuleStatusArchived => 'Archived';

  @override
  String get moodCalm => 'Calm';

  @override
  String get moodHopeful => 'Hopeful';

  @override
  String get moodTired => 'Tired';

  @override
  String get moodProud => 'Proud';

  @override
  String get moodUnsure => 'Unsure';

  @override
  String get starStateNebula => 'A nebula is gathering';

  @override
  String get starStateGathering => 'Light is gathering';

  @override
  String get starStateCore => 'A core is forming';

  @override
  String get starStateFirstLight => 'First Light is forming';

  @override
  String get starStateYoungStar => 'A young star, shining';

  @override
  String get goalMenuLetRest => 'Let it rest (dormant)';

  @override
  String get goalMenuMarkCompleted => 'Mark completed';

  @override
  String get goalMenuCloseChapter => 'Close this chapter';

  @override
  String get segmentJourney => 'Journey';

  @override
  String get segmentGoalDashboard => 'Dashboard';

  @override
  String get createGoalTitle => 'Begin a new journey';

  @override
  String get createSectionWhat => 'What are you beginning?';

  @override
  String get createHintName => 'Name this journey';

  @override
  String get createSectionWhy => 'Why does this matter?';

  @override
  String get createHintReason => 'The reason you carry this';

  @override
  String get createSectionMeasure => 'How will you measure it?';

  @override
  String get createSectionMeasureSub => 'Optional — every journey counts differently.';

  @override
  String get createHintCustomUnit => 'Name your unit (e.g. chapters)';

  @override
  String get createTargetHint => 'Target';

  @override
  String createInUnit(String unit) {
    return 'in $unit';
  }

  @override
  String get createSectionLetter => 'A letter to future you';

  @override
  String get createSectionLetterSub => 'Optional — a small note, sealed for later.';

  @override
  String get createHintLetter => 'Dear future me…';

  @override
  String get createSectionStar => 'Choose your star';

  @override
  String get createButton => 'Create star';

  @override
  String get unitPages => 'Pages';

  @override
  String get unitBooks => 'Books';

  @override
  String get unitMoney => '\$';

  @override
  String get unitKm => 'km';

  @override
  String get unitSessions => 'Sessions';

  @override
  String get unitDays => 'Days';

  @override
  String get unitTimes => 'Times';

  @override
  String get unitCustom => 'Custom…';

  @override
  String checkInVisiting(String title) {
    return 'Visiting $title';
  }

  @override
  String get checkInPrompt => 'How does it feel to be here?';

  @override
  String get checkInNoteHint => 'Leave a short note (optional)';

  @override
  String get checkInKeepMemory => 'Keep this as a Living Memory';

  @override
  String get checkInMemoryHint => 'A moment worth keeping';

  @override
  String get checkInComplete => 'Complete visit';

  @override
  String get checkInProgressLabel => 'Progress this visit (optional)';

  @override
  String get checkInProgressHint => 'e.g. 25';

  @override
  String get sectionLightCapsule => 'Light Capsule';

  @override
  String get sectionLivingMemories => 'Living Memories';

  @override
  String get sectionMilestones => 'Milestones';

  @override
  String get milestonesEmpty => 'No milestones yet — the path can stay open.';

  @override
  String capsuleOpensOn(String date) {
    return 'Opens $date';
  }

  @override
  String get visitThisStar => 'Visit this star';

  @override
  String get holdToVisit => 'Hold to visit';

  @override
  String get progressHistoryHeader => 'Progress history';

  @override
  String get checkInHistoryHeader => 'Check-in history';

  @override
  String get statStatus => 'Status';

  @override
  String get statVisits => 'Visits';

  @override
  String get statMilestones => 'Milestones';

  @override
  String get noVisitsYet => 'No visits yet.';

  @override
  String get visited => 'Visited';

  @override
  String get noProgressLogged => 'No progress logged yet.';

  @override
  String get updateProgress => 'Update progress';

  @override
  String get howMuchAdded => 'How much did you add?';

  @override
  String get logProgress => 'Log progress';

  @override
  String newTotalWithTarget(String current, String target, String unit) {
    return 'New total: $current / $target $unit';
  }

  @override
  String newTotal(String current, String unit) {
    return 'New total: $current $unit';
  }

  @override
  String get editEntry => 'Edit this entry';

  @override
  String get negativeCorrectionHint => 'Use a negative amount to correct an over-count.';

  @override
  String get deleteEntryTitle => 'Delete this entry?';

  @override
  String get deleteEntryBody => 'The goal\'s total will be recalculated without it.';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsWidgets => 'Widgets';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsExportData => 'Export Data';

  @override
  String get settingsPremium => 'Premium';

  @override
  String get settingsAbout => 'About Horizon';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystemDefault => 'System default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageVietnamese => 'Vietnamese';

  @override
  String get atmosphereTitle => 'Atmosphere';

  @override
  String get atmosphereSubtitle => 'The mood of your sky';

  @override
  String get atmosphereDeepSpace => 'Deep Space';

  @override
  String get atmosphereWarmNebula => 'Warm Nebula';

  @override
  String get atmosphereBlueAurora => 'Blue Aurora';

  @override
  String get atmosphereQuietDawn => 'Quiet Dawn';

  @override
  String get atmosphereGoldenMemory => 'Golden Memory';

  @override
  String dateShort(String month, int day, int year) {
    return '$month $day, $year';
  }

  @override
  String get monthJan => 'Jan';

  @override
  String get monthFeb => 'Feb';

  @override
  String get monthMar => 'Mar';

  @override
  String get monthApr => 'Apr';

  @override
  String get monthMay => 'May';

  @override
  String get monthJun => 'Jun';

  @override
  String get monthJul => 'Jul';

  @override
  String get monthAug => 'Aug';

  @override
  String get monthSep => 'Sep';

  @override
  String get monthOct => 'Oct';

  @override
  String get monthNov => 'Nov';

  @override
  String get monthDec => 'Dec';
}
