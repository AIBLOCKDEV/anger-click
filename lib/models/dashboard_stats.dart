import 'package:flutter/material.dart';

class DailyCountPoint {
  final String localDate;
  final int weekday;
  final int count;

  const DailyCountPoint({
    required this.localDate,
    required this.weekday,
    required this.count,
  });
}

class DashboardStats {
  final int todayCount;
  final int thisWeekCount;
  final int thisMonthCount;
  final int thisYearCount;
  final int totalEpisodes;
  final int currentStreak;
  final int longestStreak;
  final int xp;
  final int level;
  final int lastInsightEpisodeCount;
  final List<DailyCountPoint> last7DaysCounts;
  final List<int> isoWeekDailyCounts;
  final List<int> currentYearMonthlyCounts;
  final Map<String, int> yearlyTotals;
  final Map<String, int> triggerCounts;

  const DashboardStats({
    required this.todayCount,
    required this.thisWeekCount,
    required this.thisMonthCount,
    required this.thisYearCount,
    required this.totalEpisodes,
    required this.currentStreak,
    required this.longestStreak,
    required this.xp,
    required this.level,
    required this.lastInsightEpisodeCount,
    required this.last7DaysCounts,
    required this.isoWeekDailyCounts,
    required this.currentYearMonthlyCounts,
    required this.yearlyTotals,
    required this.triggerCounts,
  });

  factory DashboardStats.empty() {
    return const DashboardStats(
      todayCount: 0,
      thisWeekCount: 0,
      thisMonthCount: 0,
      thisYearCount: 0,
      totalEpisodes: 0,
      currentStreak: 0,
      longestStreak: 0,
      xp: 0,
      level: 1,
      lastInsightEpisodeCount: 0,
      last7DaysCounts: [],
      isoWeekDailyCounts: [0, 0, 0, 0, 0, 0, 0],
      currentYearMonthlyCounts: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      yearlyTotals: {},
      triggerCounts: {},
    );
  }
}

class UserPreferences {
  final int dailyGoal;
  final bool onboardingComplete;
  final bool telemetryOptIn;
  final bool telemetryPrompted;
  final String? anonymousCohortId;
  final String localeOverride; // 'system' | 'es' | 'en'
  final ThemeMode themeMode;
  final List<String> customTriggers;

  const UserPreferences({
    required this.dailyGoal,
    required this.onboardingComplete,
    required this.telemetryOptIn,
    required this.telemetryPrompted,
    this.anonymousCohortId,
    required this.localeOverride,
    required this.themeMode,
    required this.customTriggers,
  });

  factory UserPreferences.defaults() {
    return const UserPreferences(
      dailyGoal: 3,
      onboardingComplete: false,
      telemetryOptIn: false,
      telemetryPrompted: false,
      anonymousCohortId: null,
      localeOverride: 'system',
      themeMode: ThemeMode.system,
      customTriggers: [],
    );
  }
}
