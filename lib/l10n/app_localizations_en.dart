// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Anger Click';

  @override
  String get appTagline =>
      'Track your anger episodes to improve emotional control';

  @override
  String get actionExportCsv => 'Export CSV';

  @override
  String get actionFullHistory => 'Full History';

  @override
  String get actionSettings => 'Settings';

  @override
  String get actionClose => 'Close';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionSkip => 'Skip';

  @override
  String get actionPrevious => 'Previous';

  @override
  String get actionNext => 'Next';

  @override
  String get actionGetStarted => 'Get Started';

  @override
  String get actionUnderstand => 'I Understand';

  @override
  String get currentStatusTitle => 'Current Status';

  @override
  String get clickWhenAngry => 'Click when you feel angry';

  @override
  String episodesTodayLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'episodes today',
      one: 'episode today',
    );
    return '$_temp0';
  }

  @override
  String get zenModeButton => 'Zen Mode';

  @override
  String get yourProgressTitle => 'Your Progress';

  @override
  String dailyLimitLabel(int goal) {
    return 'Daily limit ($goal)';
  }

  @override
  String get statusCooldownActive =>
      'Protective pause recommended — try a breathing reset.';

  @override
  String get statusDangerZone => 'High tension today — pause before reacting.';

  @override
  String get statusOverLimit =>
      'You went past your daily goal. Be gentle with yourself.';

  @override
  String get statusReachedLimit =>
      'You\'ve reached your daily goal. Find ways to calm down.';

  @override
  String get statusApproachingLimit =>
      'Approaching your daily goal. Take a few slow breaths.';

  @override
  String get statusNormalDay =>
      'One moment doesn\'t define your day — take it easy.';

  @override
  String get statusZeroToday => 'Great job! No anger episodes recorded today.';

  @override
  String get statThisWeek => 'this week';

  @override
  String get statThisMonth => 'this month';

  @override
  String get statThisYear => 'this year';

  @override
  String get statDayStreak => 'day streak';

  @override
  String levelLabel(int level) {
    return 'Level $level';
  }

  @override
  String xpProgressLabel(int xp, int nextXp) {
    return '$xp / $nextXp XP';
  }

  @override
  String get trendsTitle => 'Trends';

  @override
  String get timeframeDaily => 'Daily';

  @override
  String get timeframeWeekly => 'Weekly';

  @override
  String get timeframeMonthly => 'Monthly';

  @override
  String get timeframeYearly => 'Yearly';

  @override
  String get topTriggersTitle => 'Your Top Triggers';

  @override
  String get noTriggerDataYet => 'No trigger data yet';

  @override
  String get noChartDataYet => 'No data for this period yet';

  @override
  String get recentHistoryTitle => 'Recent History';

  @override
  String get seeAllHistory => 'See all';

  @override
  String get noRecordsYet => 'No records yet';

  @override
  String get getCoachAdviceTooltip => 'Get Coach Advice';

  @override
  String get gratitudeTitle => 'Gratitude Journal';

  @override
  String get yesterdayGratitudeLabel => 'Yesterday you were grateful for:';

  @override
  String get todayGratitudePrompt => 'What are you grateful for today?';

  @override
  String get gratitudeHint => 'Write something positive...';

  @override
  String get saveTodayEntry => 'Save Today\'s Entry';

  @override
  String get updateTodayEntry => 'Update Today\'s Entry';

  @override
  String get gratitudeSavedSnack => 'Gratitude entry saved!';

  @override
  String get viewPastGratitude => 'Past entries';

  @override
  String get noPastGratitude => 'No past gratitude entries yet.';

  @override
  String get recordEpisodeTitle => 'Record Episode';

  @override
  String get editEpisodeTitle => 'Edit Episode';

  @override
  String get intensityLabel => 'Intensity (1-10)';

  @override
  String get notesOptionalLabel => 'Notes (optional, stored only on device)';

  @override
  String get notesHint => 'What triggered your anger? How did you handle it?';

  @override
  String get triggersLabel => 'Triggers';

  @override
  String get addCustomTriggerHint => 'Add custom trigger';

  @override
  String get triggerWork => 'Work';

  @override
  String get triggerFamily => 'Family';

  @override
  String get triggerTraffic => 'Traffic';

  @override
  String get triggerMoney => 'Money';

  @override
  String get triggerHealth => 'Health';

  @override
  String get triggerSleep => 'Sleep';

  @override
  String get triggerSocial => 'Social';

  @override
  String get triggerOther => 'Other';

  @override
  String get highIntensitySnack =>
      'Take a breath — your well-being comes first.';

  @override
  String get viewCoachAction => 'Coach';

  @override
  String get intensityTenTitle => 'Whoa, level 10!';

  @override
  String get intensityTenSubtitle =>
      'Take a deep breath. Here\'s a quick reset for you.';

  @override
  String get intensityTenSmileFallback => 'Smile & breathe!';

  @override
  String get intensityTenActionCoach => 'See Coach Advice';

  @override
  String get intensityTenActionZen => 'Open Zen Mode';

  @override
  String get intensityTenGotIt => 'Got it';

  @override
  String get cooldownTitle => 'Protective Pause';

  @override
  String cooldownBody(int count, int goal) {
    return 'You\'ve logged $count episodes today (past your goal of $goal). Taking 60 seconds to breathe can help reset your nervous system.';
  }

  @override
  String get cooldownOpenZen => 'Start Breathing Reset';

  @override
  String get cooldownLogAnyway => 'Log Episode Anyway';

  @override
  String get zenPatternBox => 'Box 4-4-4-4';

  @override
  String get zenPatternCalm => 'Calm 4-4-6';

  @override
  String get zenPatternDeep => '4-7-8 Deep';

  @override
  String get zenInhale => 'Inhale...';

  @override
  String get zenHold => 'Hold...';

  @override
  String get zenExhale => 'Exhale...';

  @override
  String zenCyclesCompleted(int count) {
    return '$count cycles completed';
  }

  @override
  String get coachTitle => 'On-Device Coach';

  @override
  String get coachSubtitle => 'Private pattern analysis • \$0 offline engine';

  @override
  String get coachPatternLabel => 'Observed pattern';

  @override
  String get coachActionLabel => 'Suggested next step';

  @override
  String get coachTryZen => 'Start Suggested Breathing';

  @override
  String get insightTitle => '7-Episode Pattern Insight';

  @override
  String get insightDismiss => 'Dismiss';

  @override
  String get onboardingWelcome => 'Welcome to Anger Click!';

  @override
  String get onboardingStep1Title => 'Log Your Episodes';

  @override
  String get onboardingStep1Desc =>
      'Tap the pulse button whenever anger spikes. Add triggers and private notes to spot patterns.';

  @override
  String get onboardingStep2Title => 'Understand Your Patterns';

  @override
  String get onboardingStep2Desc =>
      'Track daily, weekly, monthly, and yearly trends, keep your streak under your goal, and earn XP.';

  @override
  String get onboardingStep3Title => 'Reset & Reflect';

  @override
  String get onboardingStep3Desc =>
      'Use guided Zen breathing, on-device coaching, and the daily gratitude journal to calm down.';

  @override
  String get onboardingStep4Title => 'Your Privacy Comes First';

  @override
  String get onboardingStep4Desc =>
      'Your notes and gratitude stay 100% on your phone. Optionally, you can share anonymous intensity & trigger statistics (no names or text) to help train future emotional-control AI.';

  @override
  String get telemetryOptInSwitch => 'Share anonymous pattern stats';

  @override
  String get telemetryOptInSubtitle =>
      'No names, no notes, no gratitude text. Change anytime in Settings.';

  @override
  String get upgradeConsentTitle => 'Privacy-First Analytics';

  @override
  String get upgradeConsentBody =>
      'Anger Click now offers optional anonymous statistics (intensity, time of day, generic triggers, and Zen usage) to help research emotional patterns and future AI. Your private notes, gratitude entries, and identity NEVER leave your device.';

  @override
  String get upgradeConsentAccept => 'Yes, Share Anonymously';

  @override
  String get upgradeConsentDecline => 'No Thanks';

  @override
  String get resetModalTitle => 'Reset All Data?';

  @override
  String get resetModalBody =>
      'This permanently deletes your local episodes, gratitude journal, streaks, and XP. This cannot be undone.';

  @override
  String get resetDeleteCloudCheckbox =>
      'Also delete my anonymous cloud telemetry events';

  @override
  String get resetConfirm => 'Yes, Reset';

  @override
  String get resetCompletedSnack => 'All local data has been reset.';

  @override
  String get fullHistoryTitle => 'Episode History';

  @override
  String get filterAllTriggers => 'All triggers';

  @override
  String filterMinIntensity(int min) {
    return 'Min intensity: $min+';
  }

  @override
  String get confirmDeleteEpisodeTitle => 'Delete episode?';

  @override
  String get confirmDeleteEpisodeBody =>
      'This will remove the episode from your local history and update your stats.';

  @override
  String get episodeDeletedSnack => 'Episode deleted';

  @override
  String get episodeUpdatedSnack => 'Episode updated';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionGoals => 'Goals & Triggers';

  @override
  String get settingsDailyGoal => 'Daily episode goal';

  @override
  String get settingsDailyGoalSubtitle =>
      'Used for streaks, XP, and protective pause alerts';

  @override
  String get settingsCustomTriggers => 'Custom triggers (local only)';

  @override
  String get settingsCustomTriggersSubtitle =>
      'Sent as generic \'custom\' if anonymous telemetry is enabled';

  @override
  String get settingsSectionAppearance => 'Language & Appearance';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLangSystem => 'System';

  @override
  String get settingsLangEn => 'English';

  @override
  String get settingsLangEs => 'Español';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsSectionPrivacy => 'Privacy & Anonymous AI Dataset';

  @override
  String get settingsTelemetryToggle => 'Share anonymous usage data';

  @override
  String get settingsTelemetrySubtitle =>
      'Shares only intensity, hour, generic triggers, and Zen cycles under a random ID.';

  @override
  String settingsPendingQueue(int count) {
    return '$count anonymous events waiting to sync';
  }

  @override
  String get settingsRotateCohort => 'Rotate Anonymous ID';

  @override
  String get settingsRotateCohortSubtitle =>
      'Generates a new random ID so future events cannot be linked to past ones.';

  @override
  String get settingsRotateCohortDone => 'Anonymous ID rotated.';

  @override
  String get settingsDeleteCloud => 'Delete Cloud Anonymous Data';

  @override
  String get settingsDeleteCloudSubtitle =>
      'Requests deletion of all cloud events linked to your current anonymous ID.';

  @override
  String get settingsDeleteCloudDone => 'Cloud deletion queued and synced.';

  @override
  String get settingsSectionBackup => 'Data Portability';

  @override
  String get settingsExportCsv => 'Export Episodes (CSV)';

  @override
  String get settingsExportJson => 'Export Full Backup (JSON)';

  @override
  String get settingsRestoreJson => 'Restore Backup (JSON)';

  @override
  String get settingsRestoreConfirmTitle => 'Replace local data?';

  @override
  String get settingsRestoreConfirmBody =>
      'Restoring a backup replaces all current local episodes, gratitude entries, Zen sessions, and streaks.';

  @override
  String get settingsRestoreSuccess => 'Backup restored successfully.';

  @override
  String get settingsRestoreError =>
      'Could not restore backup: invalid file format.';

  @override
  String get settingsExportSuccess => 'Export ready.';

  @override
  String get settingsExportFailed => 'Export could not be completed.';

  @override
  String get weekdayMon => 'Mon';

  @override
  String get weekdayTue => 'Tue';

  @override
  String get weekdayWed => 'Wed';

  @override
  String get weekdayThu => 'Thu';

  @override
  String get weekdayFri => 'Fri';

  @override
  String get weekdaySat => 'Sat';

  @override
  String get weekdaySun => 'Sun';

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
