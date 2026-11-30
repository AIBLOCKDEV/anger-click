import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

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
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Anger Click'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Track your anger episodes to improve emotional control'**
  String get appTagline;

  /// No description provided for @actionExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get actionExportCsv;

  /// No description provided for @actionFullHistory.
  ///
  /// In en, this message translates to:
  /// **'Full History'**
  String get actionFullHistory;

  /// No description provided for @actionSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get actionSettings;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// No description provided for @actionPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get actionPrevious;

  /// No description provided for @actionNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get actionNext;

  /// No description provided for @actionGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get actionGetStarted;

  /// No description provided for @actionUnderstand.
  ///
  /// In en, this message translates to:
  /// **'I Understand'**
  String get actionUnderstand;

  /// No description provided for @currentStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Current Status'**
  String get currentStatusTitle;

  /// No description provided for @clickWhenAngry.
  ///
  /// In en, this message translates to:
  /// **'Click when you feel angry'**
  String get clickWhenAngry;

  /// No description provided for @episodesTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{episode today} other{episodes today}}'**
  String episodesTodayLabel(int count);

  /// No description provided for @zenModeButton.
  ///
  /// In en, this message translates to:
  /// **'Zen Mode'**
  String get zenModeButton;

  /// No description provided for @yourProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Progress'**
  String get yourProgressTitle;

  /// No description provided for @dailyLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily limit ({goal})'**
  String dailyLimitLabel(int goal);

  /// No description provided for @statusCooldownActive.
  ///
  /// In en, this message translates to:
  /// **'Protective pause recommended — try a breathing reset.'**
  String get statusCooldownActive;

  /// No description provided for @statusDangerZone.
  ///
  /// In en, this message translates to:
  /// **'High tension today — pause before reacting.'**
  String get statusDangerZone;

  /// No description provided for @statusOverLimit.
  ///
  /// In en, this message translates to:
  /// **'You went past your daily goal. Be gentle with yourself.'**
  String get statusOverLimit;

  /// No description provided for @statusReachedLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached your daily goal. Find ways to calm down.'**
  String get statusReachedLimit;

  /// No description provided for @statusApproachingLimit.
  ///
  /// In en, this message translates to:
  /// **'Approaching your daily goal. Take a few slow breaths.'**
  String get statusApproachingLimit;

  /// No description provided for @statusNormalDay.
  ///
  /// In en, this message translates to:
  /// **'One moment doesn\'t define your day — take it easy.'**
  String get statusNormalDay;

  /// No description provided for @statusZeroToday.
  ///
  /// In en, this message translates to:
  /// **'Great job! No anger episodes recorded today.'**
  String get statusZeroToday;

  /// No description provided for @statThisWeek.
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get statThisWeek;

  /// No description provided for @statThisMonth.
  ///
  /// In en, this message translates to:
  /// **'this month'**
  String get statThisMonth;

  /// No description provided for @statThisYear.
  ///
  /// In en, this message translates to:
  /// **'this year'**
  String get statThisYear;

  /// No description provided for @statDayStreak.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get statDayStreak;

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelLabel(int level);

  /// No description provided for @xpProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'{xp} / {nextXp} XP'**
  String xpProgressLabel(int xp, int nextXp);

  /// No description provided for @trendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trends'**
  String get trendsTitle;

  /// No description provided for @timeframeDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get timeframeDaily;

  /// No description provided for @timeframeWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get timeframeWeekly;

  /// No description provided for @timeframeMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get timeframeMonthly;

  /// No description provided for @timeframeYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get timeframeYearly;

  /// No description provided for @topTriggersTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Top Triggers'**
  String get topTriggersTitle;

  /// No description provided for @noTriggerDataYet.
  ///
  /// In en, this message translates to:
  /// **'No trigger data yet'**
  String get noTriggerDataYet;

  /// No description provided for @noChartDataYet.
  ///
  /// In en, this message translates to:
  /// **'No data for this period yet'**
  String get noChartDataYet;

  /// No description provided for @recentHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent History'**
  String get recentHistoryTitle;

  /// No description provided for @seeAllHistory.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAllHistory;

  /// No description provided for @noRecordsYet.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get noRecordsYet;

  /// No description provided for @getCoachAdviceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Get Coach Advice'**
  String get getCoachAdviceTooltip;

  /// No description provided for @gratitudeTitle.
  ///
  /// In en, this message translates to:
  /// **'Gratitude Journal'**
  String get gratitudeTitle;

  /// No description provided for @yesterdayGratitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Yesterday you were grateful for:'**
  String get yesterdayGratitudeLabel;

  /// No description provided for @todayGratitudePrompt.
  ///
  /// In en, this message translates to:
  /// **'What are you grateful for today?'**
  String get todayGratitudePrompt;

  /// No description provided for @gratitudeHint.
  ///
  /// In en, this message translates to:
  /// **'Write something positive...'**
  String get gratitudeHint;

  /// No description provided for @saveTodayEntry.
  ///
  /// In en, this message translates to:
  /// **'Save Today\'s Entry'**
  String get saveTodayEntry;

  /// No description provided for @updateTodayEntry.
  ///
  /// In en, this message translates to:
  /// **'Update Today\'s Entry'**
  String get updateTodayEntry;

  /// No description provided for @gratitudeSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Gratitude entry saved!'**
  String get gratitudeSavedSnack;

  /// No description provided for @viewPastGratitude.
  ///
  /// In en, this message translates to:
  /// **'Past entries'**
  String get viewPastGratitude;

  /// No description provided for @noPastGratitude.
  ///
  /// In en, this message translates to:
  /// **'No past gratitude entries yet.'**
  String get noPastGratitude;

  /// No description provided for @recordEpisodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Record Episode'**
  String get recordEpisodeTitle;

  /// No description provided for @editEpisodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Episode'**
  String get editEpisodeTitle;

  /// No description provided for @intensityLabel.
  ///
  /// In en, this message translates to:
  /// **'Intensity (1-10)'**
  String get intensityLabel;

  /// No description provided for @notesOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional, stored only on device)'**
  String get notesOptionalLabel;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'What triggered your anger? How did you handle it?'**
  String get notesHint;

  /// No description provided for @triggersLabel.
  ///
  /// In en, this message translates to:
  /// **'Triggers'**
  String get triggersLabel;

  /// No description provided for @addCustomTriggerHint.
  ///
  /// In en, this message translates to:
  /// **'Add custom trigger'**
  String get addCustomTriggerHint;

  /// No description provided for @triggerWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get triggerWork;

  /// No description provided for @triggerFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get triggerFamily;

  /// No description provided for @triggerTraffic.
  ///
  /// In en, this message translates to:
  /// **'Traffic'**
  String get triggerTraffic;

  /// No description provided for @triggerMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get triggerMoney;

  /// No description provided for @triggerHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get triggerHealth;

  /// No description provided for @triggerSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get triggerSleep;

  /// No description provided for @triggerSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get triggerSocial;

  /// No description provided for @triggerOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get triggerOther;

  /// No description provided for @highIntensitySnack.
  ///
  /// In en, this message translates to:
  /// **'Take a breath — your well-being comes first.'**
  String get highIntensitySnack;

  /// No description provided for @viewCoachAction.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get viewCoachAction;

  /// No description provided for @intensityTenTitle.
  ///
  /// In en, this message translates to:
  /// **'Whoa, level 10!'**
  String get intensityTenTitle;

  /// No description provided for @intensityTenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take a deep breath. Here\'s a quick reset for you.'**
  String get intensityTenSubtitle;

  /// No description provided for @intensityTenSmileFallback.
  ///
  /// In en, this message translates to:
  /// **'Smile & breathe!'**
  String get intensityTenSmileFallback;

  /// No description provided for @intensityTenActionCoach.
  ///
  /// In en, this message translates to:
  /// **'See Coach Advice'**
  String get intensityTenActionCoach;

  /// No description provided for @intensityTenActionZen.
  ///
  /// In en, this message translates to:
  /// **'Open Zen Mode'**
  String get intensityTenActionZen;

  /// No description provided for @intensityTenGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get intensityTenGotIt;

  /// No description provided for @cooldownTitle.
  ///
  /// In en, this message translates to:
  /// **'Protective Pause'**
  String get cooldownTitle;

  /// No description provided for @cooldownBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ve logged {count} episodes today (past your goal of {goal}). Taking 60 seconds to breathe can help reset your nervous system.'**
  String cooldownBody(int count, int goal);

  /// No description provided for @cooldownOpenZen.
  ///
  /// In en, this message translates to:
  /// **'Start Breathing Reset'**
  String get cooldownOpenZen;

  /// No description provided for @cooldownLogAnyway.
  ///
  /// In en, this message translates to:
  /// **'Log Episode Anyway'**
  String get cooldownLogAnyway;

  /// No description provided for @zenPatternBox.
  ///
  /// In en, this message translates to:
  /// **'Box 4-4-4-4'**
  String get zenPatternBox;

  /// No description provided for @zenPatternCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm 4-4-6'**
  String get zenPatternCalm;

  /// No description provided for @zenPatternDeep.
  ///
  /// In en, this message translates to:
  /// **'4-7-8 Deep'**
  String get zenPatternDeep;

  /// No description provided for @zenInhale.
  ///
  /// In en, this message translates to:
  /// **'Inhale...'**
  String get zenInhale;

  /// No description provided for @zenHold.
  ///
  /// In en, this message translates to:
  /// **'Hold...'**
  String get zenHold;

  /// No description provided for @zenExhale.
  ///
  /// In en, this message translates to:
  /// **'Exhale...'**
  String get zenExhale;

  /// No description provided for @zenCyclesCompleted.
  ///
  /// In en, this message translates to:
  /// **'{count} cycles completed'**
  String zenCyclesCompleted(int count);

  /// No description provided for @coachTitle.
  ///
  /// In en, this message translates to:
  /// **'On-Device Coach'**
  String get coachTitle;

  /// No description provided for @coachSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Private pattern analysis • \$0 offline engine'**
  String get coachSubtitle;

  /// No description provided for @coachPatternLabel.
  ///
  /// In en, this message translates to:
  /// **'Observed pattern'**
  String get coachPatternLabel;

  /// No description provided for @coachActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggested next step'**
  String get coachActionLabel;

  /// No description provided for @coachTryZen.
  ///
  /// In en, this message translates to:
  /// **'Start Suggested Breathing'**
  String get coachTryZen;

  /// No description provided for @insightTitle.
  ///
  /// In en, this message translates to:
  /// **'7-Episode Pattern Insight'**
  String get insightTitle;

  /// No description provided for @insightDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get insightDismiss;

  /// No description provided for @onboardingWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Anger Click!'**
  String get onboardingWelcome;

  /// No description provided for @onboardingStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Log Your Episodes'**
  String get onboardingStep1Title;

  /// No description provided for @onboardingStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the pulse button whenever anger spikes. Add triggers and private notes to spot patterns.'**
  String get onboardingStep1Desc;

  /// No description provided for @onboardingStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Understand Your Patterns'**
  String get onboardingStep2Title;

  /// No description provided for @onboardingStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Track daily, weekly, monthly, and yearly trends, keep your streak under your goal, and earn XP.'**
  String get onboardingStep2Desc;

  /// No description provided for @onboardingStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Reset & Reflect'**
  String get onboardingStep3Title;

  /// No description provided for @onboardingStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Use guided Zen breathing, on-device coaching, and the daily gratitude journal to calm down.'**
  String get onboardingStep3Desc;

  /// No description provided for @onboardingStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Your Privacy Comes First'**
  String get onboardingStep4Title;

  /// No description provided for @onboardingStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Your notes and gratitude stay 100% on your phone. Optionally, you can share anonymous intensity & trigger statistics (no names or text) to help train future emotional-control AI.'**
  String get onboardingStep4Desc;

  /// No description provided for @telemetryOptInSwitch.
  ///
  /// In en, this message translates to:
  /// **'Share anonymous pattern stats'**
  String get telemetryOptInSwitch;

  /// No description provided for @telemetryOptInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No names, no notes, no gratitude text. Change anytime in Settings.'**
  String get telemetryOptInSubtitle;

  /// No description provided for @upgradeConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy-First Analytics'**
  String get upgradeConsentTitle;

  /// No description provided for @upgradeConsentBody.
  ///
  /// In en, this message translates to:
  /// **'Anger Click now offers optional anonymous statistics (intensity, time of day, generic triggers, and Zen usage) to help research emotional patterns and future AI. Your private notes, gratitude entries, and identity NEVER leave your device.'**
  String get upgradeConsentBody;

  /// No description provided for @upgradeConsentAccept.
  ///
  /// In en, this message translates to:
  /// **'Yes, Share Anonymously'**
  String get upgradeConsentAccept;

  /// No description provided for @upgradeConsentDecline.
  ///
  /// In en, this message translates to:
  /// **'No Thanks'**
  String get upgradeConsentDecline;

  /// No description provided for @resetModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset All Data?'**
  String get resetModalTitle;

  /// No description provided for @resetModalBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your local episodes, gratitude journal, streaks, and XP. This cannot be undone.'**
  String get resetModalBody;

  /// No description provided for @resetDeleteCloudCheckbox.
  ///
  /// In en, this message translates to:
  /// **'Also delete my anonymous cloud telemetry events'**
  String get resetDeleteCloudCheckbox;

  /// No description provided for @resetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, Reset'**
  String get resetConfirm;

  /// No description provided for @resetCompletedSnack.
  ///
  /// In en, this message translates to:
  /// **'All local data has been reset.'**
  String get resetCompletedSnack;

  /// No description provided for @fullHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Episode History'**
  String get fullHistoryTitle;

  /// No description provided for @filterAllTriggers.
  ///
  /// In en, this message translates to:
  /// **'All triggers'**
  String get filterAllTriggers;

  /// No description provided for @filterMinIntensity.
  ///
  /// In en, this message translates to:
  /// **'Min intensity: {min}+'**
  String filterMinIntensity(int min);

  /// No description provided for @confirmDeleteEpisodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete episode?'**
  String get confirmDeleteEpisodeTitle;

  /// No description provided for @confirmDeleteEpisodeBody.
  ///
  /// In en, this message translates to:
  /// **'This will remove the episode from your local history and update your stats.'**
  String get confirmDeleteEpisodeBody;

  /// No description provided for @episodeDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Episode deleted'**
  String get episodeDeletedSnack;

  /// No description provided for @episodeUpdatedSnack.
  ///
  /// In en, this message translates to:
  /// **'Episode updated'**
  String get episodeUpdatedSnack;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSectionGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals & Triggers'**
  String get settingsSectionGoals;

  /// No description provided for @settingsDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily episode goal'**
  String get settingsDailyGoal;

  /// No description provided for @settingsDailyGoalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used for streaks, XP, and protective pause alerts'**
  String get settingsDailyGoalSubtitle;

  /// No description provided for @settingsCustomTriggers.
  ///
  /// In en, this message translates to:
  /// **'Custom triggers (local only)'**
  String get settingsCustomTriggers;

  /// No description provided for @settingsCustomTriggersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sent as generic \'custom\' if anonymous telemetry is enabled'**
  String get settingsCustomTriggersSubtitle;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Language & Appearance'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLangSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsLangSystem;

  /// No description provided for @settingsLangEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLangEn;

  /// No description provided for @settingsLangEs.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get settingsLangEs;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsSectionPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Anonymous AI Dataset'**
  String get settingsSectionPrivacy;

  /// No description provided for @settingsTelemetryToggle.
  ///
  /// In en, this message translates to:
  /// **'Share anonymous usage data'**
  String get settingsTelemetryToggle;

  /// No description provided for @settingsTelemetrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shares only intensity, hour, generic triggers, and Zen cycles under a random ID.'**
  String get settingsTelemetrySubtitle;

  /// No description provided for @settingsPendingQueue.
  ///
  /// In en, this message translates to:
  /// **'{count} anonymous events waiting to sync'**
  String settingsPendingQueue(int count);

  /// No description provided for @settingsRotateCohort.
  ///
  /// In en, this message translates to:
  /// **'Rotate Anonymous ID'**
  String get settingsRotateCohort;

  /// No description provided for @settingsRotateCohortSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generates a new random ID so future events cannot be linked to past ones.'**
  String get settingsRotateCohortSubtitle;

  /// No description provided for @settingsRotateCohortDone.
  ///
  /// In en, this message translates to:
  /// **'Anonymous ID rotated.'**
  String get settingsRotateCohortDone;

  /// No description provided for @settingsDeleteCloud.
  ///
  /// In en, this message translates to:
  /// **'Delete Cloud Anonymous Data'**
  String get settingsDeleteCloud;

  /// No description provided for @settingsDeleteCloudSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Requests deletion of all cloud events linked to your current anonymous ID.'**
  String get settingsDeleteCloudSubtitle;

  /// No description provided for @settingsDeleteCloudDone.
  ///
  /// In en, this message translates to:
  /// **'Cloud deletion queued and synced.'**
  String get settingsDeleteCloudDone;

  /// No description provided for @settingsSectionBackup.
  ///
  /// In en, this message translates to:
  /// **'Data Portability'**
  String get settingsSectionBackup;

  /// No description provided for @settingsExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export Episodes (CSV)'**
  String get settingsExportCsv;

  /// No description provided for @settingsExportJson.
  ///
  /// In en, this message translates to:
  /// **'Export Full Backup (JSON)'**
  String get settingsExportJson;

  /// No description provided for @settingsRestoreJson.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup (JSON)'**
  String get settingsRestoreJson;

  /// No description provided for @settingsRestoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace local data?'**
  String get settingsRestoreConfirmTitle;

  /// No description provided for @settingsRestoreConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Restoring a backup replaces all current local episodes, gratitude entries, Zen sessions, and streaks.'**
  String get settingsRestoreConfirmBody;

  /// No description provided for @settingsRestoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup restored successfully.'**
  String get settingsRestoreSuccess;

  /// No description provided for @settingsRestoreError.
  ///
  /// In en, this message translates to:
  /// **'Could not restore backup: invalid file format.'**
  String get settingsRestoreError;

  /// No description provided for @settingsExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Export ready.'**
  String get settingsExportSuccess;

  /// No description provided for @settingsExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export could not be completed.'**
  String get settingsExportFailed;

  /// No description provided for @weekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayMon;

  /// No description provided for @weekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayWed;

  /// No description provided for @weekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayThu;

  /// No description provided for @weekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayFri;

  /// No description provided for @weekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdaySat;

  /// No description provided for @weekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdaySun;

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

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
