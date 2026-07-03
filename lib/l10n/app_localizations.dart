import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi')
  ];

  /// Application name
  ///
  /// In en, this message translates to:
  /// **'Horizon'**
  String get appTitle;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonComingSoon.
  ///
  /// In en, this message translates to:
  /// **'{feature} — coming soon'**
  String commonComingSoon(String feature);

  /// No description provided for @commonDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get commonDismiss;

  /// No description provided for @commonAJourney.
  ///
  /// In en, this message translates to:
  /// **'A journey'**
  String get commonAJourney;

  /// No description provided for @journeyGone.
  ///
  /// In en, this message translates to:
  /// **'This journey is no longer here.'**
  String get journeyGone;

  /// No description provided for @tabUniverse.
  ///
  /// In en, this message translates to:
  /// **'Universe'**
  String get tabUniverse;

  /// No description provided for @tabDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get tabDashboard;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @universeEmpty.
  ///
  /// In en, this message translates to:
  /// **'A mostly empty sky.\nBegin a journey to light your first star.'**
  String get universeEmpty;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTitle;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A quiet look across all your journeys.'**
  String get dashboardSubtitle;

  /// No description provided for @segmentOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get segmentOverview;

  /// No description provided for @segmentJourneys.
  ///
  /// In en, this message translates to:
  /// **'Journeys'**
  String get segmentJourneys;

  /// No description provided for @segmentMemories.
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get segmentMemories;

  /// No description provided for @segmentFutureYou.
  ///
  /// In en, this message translates to:
  /// **'Future You'**
  String get segmentFutureYou;

  /// No description provided for @metricActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get metricActive;

  /// No description provided for @metricDormant.
  ///
  /// In en, this message translates to:
  /// **'Dormant'**
  String get metricDormant;

  /// No description provided for @metricCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get metricCompleted;

  /// No description provided for @tendingJourneys.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You are tending {count} journey.} other{You are tending {count} journeys.}}'**
  String tendingJourneys(int count);

  /// No description provided for @lastVisited.
  ///
  /// In en, this message translates to:
  /// **'Last visited {date}'**
  String lastVisited(String date);

  /// No description provided for @notVisitedYet.
  ///
  /// In en, this message translates to:
  /// **'Not visited yet'**
  String get notVisitedYet;

  /// No description provided for @memoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Memories will appear here when a moment feels worth keeping.'**
  String get memoriesEmpty;

  /// No description provided for @futureYouEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write something small for a future version of you.'**
  String get futureYouEmpty;

  /// No description provided for @capsuleOpens.
  ///
  /// In en, this message translates to:
  /// **'{status} · opens {date}'**
  String capsuleOpens(String status, String date);

  /// No description provided for @goalStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get goalStatusActive;

  /// No description provided for @goalStatusDormant.
  ///
  /// In en, this message translates to:
  /// **'Dormant'**
  String get goalStatusDormant;

  /// No description provided for @goalStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get goalStatusCompleted;

  /// No description provided for @goalStatusClosedChapter.
  ///
  /// In en, this message translates to:
  /// **'Closed Chapter'**
  String get goalStatusClosedChapter;

  /// No description provided for @capsuleStatusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get capsuleStatusScheduled;

  /// No description provided for @capsuleStatusReadyToOpen.
  ///
  /// In en, this message translates to:
  /// **'Ready to open'**
  String get capsuleStatusReadyToOpen;

  /// No description provided for @capsuleStatusOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get capsuleStatusOpened;

  /// No description provided for @capsuleStatusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get capsuleStatusArchived;

  /// No description provided for @moodCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get moodCalm;

  /// No description provided for @moodHopeful.
  ///
  /// In en, this message translates to:
  /// **'Hopeful'**
  String get moodHopeful;

  /// No description provided for @moodTired.
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get moodTired;

  /// No description provided for @moodProud.
  ///
  /// In en, this message translates to:
  /// **'Proud'**
  String get moodProud;

  /// No description provided for @moodUnsure.
  ///
  /// In en, this message translates to:
  /// **'Unsure'**
  String get moodUnsure;

  /// No description provided for @starStateNebula.
  ///
  /// In en, this message translates to:
  /// **'A nebula is gathering'**
  String get starStateNebula;

  /// No description provided for @starStateGathering.
  ///
  /// In en, this message translates to:
  /// **'Light is gathering'**
  String get starStateGathering;

  /// No description provided for @starStateCore.
  ///
  /// In en, this message translates to:
  /// **'A core is forming'**
  String get starStateCore;

  /// No description provided for @starStateFirstLight.
  ///
  /// In en, this message translates to:
  /// **'First Light is forming'**
  String get starStateFirstLight;

  /// No description provided for @starStateYoungStar.
  ///
  /// In en, this message translates to:
  /// **'A young star, shining'**
  String get starStateYoungStar;

  /// No description provided for @goalMenuLetRest.
  ///
  /// In en, this message translates to:
  /// **'Let it rest (dormant)'**
  String get goalMenuLetRest;

  /// No description provided for @goalMenuMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark completed'**
  String get goalMenuMarkCompleted;

  /// No description provided for @goalMenuCloseChapter.
  ///
  /// In en, this message translates to:
  /// **'Close this chapter'**
  String get goalMenuCloseChapter;

  /// No description provided for @segmentJourney.
  ///
  /// In en, this message translates to:
  /// **'Journey'**
  String get segmentJourney;

  /// No description provided for @segmentGoalDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get segmentGoalDashboard;

  /// No description provided for @createGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Begin a new journey'**
  String get createGoalTitle;

  /// No description provided for @createSectionWhat.
  ///
  /// In en, this message translates to:
  /// **'What are you beginning?'**
  String get createSectionWhat;

  /// No description provided for @createHintName.
  ///
  /// In en, this message translates to:
  /// **'Name this journey'**
  String get createHintName;

  /// No description provided for @createSectionWhy.
  ///
  /// In en, this message translates to:
  /// **'Why does this matter?'**
  String get createSectionWhy;

  /// No description provided for @createHintReason.
  ///
  /// In en, this message translates to:
  /// **'The reason you carry this'**
  String get createHintReason;

  /// No description provided for @createSectionMeasure.
  ///
  /// In en, this message translates to:
  /// **'How will you measure it?'**
  String get createSectionMeasure;

  /// No description provided for @createSectionMeasureSub.
  ///
  /// In en, this message translates to:
  /// **'Optional — every journey counts differently.'**
  String get createSectionMeasureSub;

  /// No description provided for @createHintCustomUnit.
  ///
  /// In en, this message translates to:
  /// **'Name your unit (e.g. chapters)'**
  String get createHintCustomUnit;

  /// No description provided for @createTargetHint.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get createTargetHint;

  /// No description provided for @createInUnit.
  ///
  /// In en, this message translates to:
  /// **'in {unit}'**
  String createInUnit(String unit);

  /// No description provided for @createSectionLetter.
  ///
  /// In en, this message translates to:
  /// **'A letter to future you'**
  String get createSectionLetter;

  /// No description provided for @createSectionLetterSub.
  ///
  /// In en, this message translates to:
  /// **'Optional — a small note, sealed for later.'**
  String get createSectionLetterSub;

  /// No description provided for @createHintLetter.
  ///
  /// In en, this message translates to:
  /// **'Dear future me…'**
  String get createHintLetter;

  /// No description provided for @createSectionStar.
  ///
  /// In en, this message translates to:
  /// **'Choose your star'**
  String get createSectionStar;

  /// No description provided for @createButton.
  ///
  /// In en, this message translates to:
  /// **'Create star'**
  String get createButton;

  /// No description provided for @unitPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get unitPages;

  /// No description provided for @unitBooks.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get unitBooks;

  /// No description provided for @unitMoney.
  ///
  /// In en, this message translates to:
  /// **'\$'**
  String get unitMoney;

  /// No description provided for @unitKm.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get unitKm;

  /// No description provided for @unitSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get unitSessions;

  /// No description provided for @unitDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get unitDays;

  /// No description provided for @unitTimes.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get unitTimes;

  /// No description provided for @unitCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get unitCustom;

  /// No description provided for @checkInVisiting.
  ///
  /// In en, this message translates to:
  /// **'Visiting {title}'**
  String checkInVisiting(String title);

  /// No description provided for @checkInPrompt.
  ///
  /// In en, this message translates to:
  /// **'How does it feel to be here?'**
  String get checkInPrompt;

  /// No description provided for @checkInNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Leave a short note (optional)'**
  String get checkInNoteHint;

  /// No description provided for @checkInKeepMemory.
  ///
  /// In en, this message translates to:
  /// **'Keep this as a Living Memory'**
  String get checkInKeepMemory;

  /// No description provided for @checkInMemoryHint.
  ///
  /// In en, this message translates to:
  /// **'A moment worth keeping'**
  String get checkInMemoryHint;

  /// No description provided for @checkInComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete visit'**
  String get checkInComplete;

  /// No description provided for @checkInProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Progress this visit (optional)'**
  String get checkInProgressLabel;

  /// No description provided for @checkInProgressHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 25'**
  String get checkInProgressHint;

  /// No description provided for @sectionLightCapsule.
  ///
  /// In en, this message translates to:
  /// **'Light Capsule'**
  String get sectionLightCapsule;

  /// No description provided for @sectionLivingMemories.
  ///
  /// In en, this message translates to:
  /// **'Living Memories'**
  String get sectionLivingMemories;

  /// No description provided for @sectionMilestones.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get sectionMilestones;

  /// No description provided for @milestonesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No milestones yet — the path can stay open.'**
  String get milestonesEmpty;

  /// No description provided for @capsuleOpensOn.
  ///
  /// In en, this message translates to:
  /// **'Opens {date}'**
  String capsuleOpensOn(String date);

  /// No description provided for @visitThisStar.
  ///
  /// In en, this message translates to:
  /// **'Visit this star'**
  String get visitThisStar;

  /// No description provided for @holdToVisit.
  ///
  /// In en, this message translates to:
  /// **'Hold to visit'**
  String get holdToVisit;

  /// No description provided for @progressHistoryHeader.
  ///
  /// In en, this message translates to:
  /// **'Progress history'**
  String get progressHistoryHeader;

  /// No description provided for @checkInHistoryHeader.
  ///
  /// In en, this message translates to:
  /// **'Check-in history'**
  String get checkInHistoryHeader;

  /// No description provided for @statStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statStatus;

  /// No description provided for @statVisits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get statVisits;

  /// No description provided for @statMilestones.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get statMilestones;

  /// No description provided for @noVisitsYet.
  ///
  /// In en, this message translates to:
  /// **'No visits yet.'**
  String get noVisitsYet;

  /// No description provided for @visited.
  ///
  /// In en, this message translates to:
  /// **'Visited'**
  String get visited;

  /// No description provided for @noProgressLogged.
  ///
  /// In en, this message translates to:
  /// **'No progress logged yet.'**
  String get noProgressLogged;

  /// No description provided for @updateProgress.
  ///
  /// In en, this message translates to:
  /// **'Update progress'**
  String get updateProgress;

  /// No description provided for @howMuchAdded.
  ///
  /// In en, this message translates to:
  /// **'How much did you add?'**
  String get howMuchAdded;

  /// No description provided for @logProgress.
  ///
  /// In en, this message translates to:
  /// **'Log progress'**
  String get logProgress;

  /// No description provided for @newTotalWithTarget.
  ///
  /// In en, this message translates to:
  /// **'New total: {current} / {target} {unit}'**
  String newTotalWithTarget(String current, String target, String unit);

  /// No description provided for @newTotal.
  ///
  /// In en, this message translates to:
  /// **'New total: {current} {unit}'**
  String newTotal(String current, String unit);

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit this entry'**
  String get editEntry;

  /// No description provided for @negativeCorrectionHint.
  ///
  /// In en, this message translates to:
  /// **'Use a negative amount to correct an over-count.'**
  String get negativeCorrectionHint;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get deleteEntryTitle;

  /// No description provided for @deleteEntryBody.
  ///
  /// In en, this message translates to:
  /// **'The goal\'s total will be recalculated without it.'**
  String get deleteEntryBody;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsWidgets.
  ///
  /// In en, this message translates to:
  /// **'Widgets'**
  String get settingsWidgets;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsExportData.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get settingsExportData;

  /// No description provided for @settingsPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get settingsPremium;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About Horizon'**
  String get settingsAbout;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystemDefault;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese'**
  String get languageVietnamese;

  /// No description provided for @atmosphereTitle.
  ///
  /// In en, this message translates to:
  /// **'Atmosphere'**
  String get atmosphereTitle;

  /// No description provided for @atmosphereSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The mood of your sky'**
  String get atmosphereSubtitle;

  /// No description provided for @atmosphereDeepSpace.
  ///
  /// In en, this message translates to:
  /// **'Deep Space'**
  String get atmosphereDeepSpace;

  /// No description provided for @atmosphereWarmNebula.
  ///
  /// In en, this message translates to:
  /// **'Warm Nebula'**
  String get atmosphereWarmNebula;

  /// No description provided for @atmosphereBlueAurora.
  ///
  /// In en, this message translates to:
  /// **'Blue Aurora'**
  String get atmosphereBlueAurora;

  /// No description provided for @atmosphereQuietDawn.
  ///
  /// In en, this message translates to:
  /// **'Quiet Dawn'**
  String get atmosphereQuietDawn;

  /// No description provided for @atmosphereGoldenMemory.
  ///
  /// In en, this message translates to:
  /// **'Golden Memory'**
  String get atmosphereGoldenMemory;

  /// No description provided for @dateShort.
  ///
  /// In en, this message translates to:
  /// **'{month} {day}, {year}'**
  String dateShort(String month, int day, int year);

  /// No description provided for @monthJan.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get monthJan;

  /// No description provided for @monthFeb.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get monthFeb;

  /// No description provided for @monthMar.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get monthMar;

  /// No description provided for @monthApr.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get monthApr;

  /// No description provided for @monthMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get monthMay;

  /// No description provided for @monthJun.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get monthJun;

  /// No description provided for @monthJul.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get monthJul;

  /// No description provided for @monthAug.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get monthAug;

  /// No description provided for @monthSep.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get monthSep;

  /// No description provided for @monthOct.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get monthOct;

  /// No description provided for @monthNov.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get monthNov;

  /// No description provided for @monthDec.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get monthDec;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'vi': return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
