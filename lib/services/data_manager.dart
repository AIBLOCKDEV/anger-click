import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_state.dart';
import '../models/rage_episode.dart';
import '../utils/date_utils.dart' as date_utils;

class DataManager {
  static final DataManager instance = DataManager._internal();
  factory DataManager() => instance;
  DataManager._internal();

  AppState _appState = AppState(
    daily: [],
    weekly: List.filled(7, 0),
    monthly: List.filled(12, 0),
    yearly: {},
    history: [],
    goals: Goals(daily: 3),
    streaks: Streaks(current: 0, longest: 0, lastUpdate: null),
    profile: Profile(level: 1, xp: 0, lastAnalysisCount: 0),
    gratitude: [],
    onboardingComplete: false,
  );

  AppState get appState => _appState;

  Future<void> initialize() async {
    await load();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString('rageData');
    if (savedData != null) {
      try {
        _appState = AppState.fromJson(jsonDecode(savedData));
      } catch (e) {
        // If parsing fails, use default state
      }
    }
    updateStreak();
    updateProfile();
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('rageData', jsonEncode(_appState.toJson()));
  }

  void addRageEpisode(int intensity, String? notes, List<String>? tags) {
    final now = DateTime.now();
    final todayStr = date_utils.getFormattedDate(now);

    var dayEntry = _appState.daily.firstWhere(
      (entry) => entry.date == todayStr,
      orElse: () => DailyEntry(date: todayStr, count: 0),
    );

    if (dayEntry.count > 0) {
      final index = _appState.daily.indexOf(dayEntry);
      _appState.daily[index] =
          DailyEntry(date: todayStr, count: dayEntry.count + 1);
    } else {
      _appState.daily.add(DailyEntry(date: todayStr, count: 1));
    }

    final dayOfWeek = now.weekday % 7;
    _appState.weekly[dayOfWeek] = _appState.weekly[dayOfWeek] + 1;

    final month = now.month - 1;
    _appState.monthly[month] = _appState.monthly[month] + 1;

    final year = now.year.toString();
    _appState.yearly[year] = (_appState.yearly[year] ?? 0) + 1;

    _appState.history.add(RageEpisode(
      timestamp: now.toIso8601String(),
      intensity: intensity,
      notes: notes,
      tags: tags,
    ));

    save();
  }

  int getTodayCount() {
    final todayStr = date_utils.getFormattedDate(DateTime.now());
    final entry = _appState.daily.firstWhere(
      (entry) => entry.date == todayStr,
      orElse: () => DailyEntry(date: todayStr, count: 0),
    );
    return entry.count;
  }

  void updateStreak() {
    final today = DateTime.now();
    final todayStr = date_utils.getFormattedDate(today);
    if (_appState.streaks.lastUpdate == todayStr) return;

    final yesterday = today.subtract(const Duration(days: 1));
    final yesterdayStr = date_utils.getFormattedDate(yesterday);
    final yesterdayEntry = _appState.daily.firstWhere(
      (entry) => entry.date == yesterdayStr,
      orElse: () => DailyEntry(date: yesterdayStr, count: 0),
    );

    if (yesterdayEntry.count > 0 &&
        yesterdayEntry.count <= _appState.goals.daily) {
      _appState.streaks.current++;
    } else if (yesterdayEntry.count > 0) {
      _appState.streaks.current = 0;
    }

    if (getTodayCount() == 0 && _appState.streaks.current == 0) {
      _appState.streaks.current = 1;
    }

    if (_appState.streaks.current > _appState.streaks.longest) {
      _appState.streaks.longest = _appState.streaks.current;
    }

    _appState.streaks.lastUpdate = todayStr;
    save();
  }

  void updateProfile() {
    final todayStr = date_utils.getFormattedDate(DateTime.now());
    if (_appState.profile.lastXpUpdate == todayStr) return;

    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final yesterdayStr = date_utils.getFormattedDate(yesterday);
    final yesterdayEntry = _appState.daily.firstWhere(
      (entry) => entry.date == yesterdayStr,
      orElse: () => DailyEntry(date: yesterdayStr, count: 0),
    );

    if (yesterdayEntry.count > 0 &&
        yesterdayEntry.count <= _appState.goals.daily) {
      _appState.profile.xp += 10;
      final xpForNextLevel = getXPForLevel(_appState.profile.level + 1);
      if (_appState.profile.xp >= xpForNextLevel) {
        _appState.profile.level++;
        _appState.profile.justLeveledUp = true;
      }
    }

    _appState.profile.lastXpUpdate = todayStr;
    save();
  }

  int getXPForLevel(int level) {
    if (level == 1) return 0;
    return (100 * pow(1.5, level - 2)).floor();
  }

  bool needsAnalysis() {
    final newEntries =
        _appState.history.length - _appState.profile.lastAnalysisCount;
    return newEntries >= 7;
  }

  void saveGratitudeEntry(String text) {
    final todayStr = date_utils.getFormattedDate(DateTime.now());
    final entryIndex =
        _appState.gratitude.indexWhere((e) => e.date == todayStr);
    if (entryIndex > -1) {
      _appState.gratitude[entryIndex] =
          GratitudeEntry(date: todayStr, text: text);
    } else {
      _appState.gratitude.add(GratitudeEntry(date: todayStr, text: text));
    }
    save();
  }

  GratitudeEntry? getGratitudeEntry(String dateStr) {
    try {
      return _appState.gratitude.firstWhere((e) => e.date == dateStr);
    } catch (e) {
      return null;
    }
  }

  void completeOnboarding() {
    _appState.onboardingComplete = true;
    save();
  }

  void resetAll() {
    _appState = AppState(
      daily: [],
      weekly: List.filled(7, 0),
      monthly: List.filled(12, 0),
      yearly: {},
      history: [],
      goals: Goals(daily: 3),
      streaks: Streaks(current: 0, longest: 0, lastUpdate: null),
      profile: Profile(level: 1, xp: 0, lastAnalysisCount: 0),
      gratitude: [],
      onboardingComplete: true,
    );
    save();
  }
}

extension IntExtension on int {
  double pow(int exponent) {
    double result = 1.0;
    for (int i = 0; i < exponent; i++) {
      result *= this.toDouble();
    }
    return result;
  }
}
