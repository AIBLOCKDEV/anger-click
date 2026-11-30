import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/coach_models.dart';
import '../models/dashboard_stats.dart';
import '../models/gratitude_entry.dart';
import '../models/rage_episode.dart';
import '../models/zen_session.dart';
import '../utils/date_keys.dart';
import 'coach_service.dart';
import 'export_service.dart';
import 'local_database_repository.dart';
import 'telemetry_sync_service.dart';

typedef LegacyPrefsProvider = Future<SharedPreferences> Function();

class AngerClickController extends ChangeNotifier {
  AngerClickController({
    required LocalDatabaseRepository repository,
    required TelemetrySyncService telemetrySync,
    required CoachService coachService,
    required ExportService exportService,
    LegacyPrefsProvider? legacyPrefsProvider,
  })  : _repository = repository,
        _telemetrySync = telemetrySync,
        _coachService = coachService,
        _exportService = exportService,
        _legacyPrefsProvider =
            legacyPrefsProvider ?? SharedPreferences.getInstance;

  final LocalDatabaseRepository _repository;
  final TelemetrySyncService _telemetrySync;
  final CoachService _coachService;
  final ExportService _exportService;
  final LegacyPrefsProvider _legacyPrefsProvider;

  DashboardStats _stats = DashboardStats.empty();
  UserPreferences _prefs = UserPreferences.defaults();
  List<RageEpisode> _allEpisodes = const [];
  List<ZenSession> _zenSessions = const [];
  GratitudeEntry? _todayGratitude;
  GratitudeEntry? _yesterdayGratitude;
  List<GratitudeEntry> _pastGratitude = const [];
  PatternInsight? _activeInsight;
  int _pendingOutboxCount = 0;
  bool _initialized = false;
  bool _disposed = false;
  Future<void>? _inFlightFlush;

  DashboardStats get stats => _stats;
  UserPreferences get prefs => _prefs;
  List<RageEpisode> get allEpisodes => _allEpisodes;
  List<RageEpisode> get recentEpisodes =>
      _allEpisodes.length > 10 ? _allEpisodes.sublist(0, 10) : _allEpisodes;
  List<ZenSession> get zenSessions => _zenSessions;
  GratitudeEntry? get todayGratitude => _todayGratitude;
  GratitudeEntry? get yesterdayGratitude => _yesterdayGratitude;
  List<GratitudeEntry> get pastGratitude => _pastGratitude;
  PatternInsight? get activeInsight => _activeInsight;
  int get pendingOutboxCount => _pendingOutboxCount;
  bool get isInitialized => _initialized;

  DateTime get now => _repository.now;

  bool get isProtectiveCooldownActive =>
      _stats.todayCount >= _prefs.dailyGoal + 4;

  bool get shouldShowOnboarding => !_prefs.onboardingComplete;

  bool get shouldShowUpgradeTelemetryPrompt =>
      _prefs.onboardingComplete && !_prefs.telemetryPrompted;

  Locale? get effectiveLocale => switch (_prefs.localeOverride) {
        'es' => const Locale('es'),
        'en' => const Locale('en'),
        _ => null,
      };

  String get _effectiveLanguageCode {
    if (_prefs.localeOverride == 'es' || _prefs.localeOverride == 'en') {
      return _prefs.localeOverride;
    }
    final platformLang = PlatformDispatcher.instance.locale.languageCode;
    return platformLang.startsWith('es') ? 'es' : 'en';
  }

  Future<void> initialize() async {
    final sharedPrefs = await _legacyPrefsProvider();
    await _repository.migrateFromSharedPreferencesIfNeeded(sharedPrefs);
    await _repository.evaluateClosedDaysUpToYesterday();
    await refreshState();
    _initialized = true;
    _triggerBackgroundFlush();
    if (!_disposed) notifyListeners();
  }

  void _triggerBackgroundFlush() {
    if (_disposed) return;
    _inFlightFlush = _telemetrySync
        .flushOutbox()
        .then((_) => _refreshOutboxCount())
        .catchError((_) {});
  }

  Future<void> refreshState() async {
    await _repository.evaluateClosedDaysUpToYesterday();
    _prefs = await _repository.loadPreferences();
    _stats = await _repository.loadDashboardStats();
    _allEpisodes = await _repository.listEpisodes();
    _zenSessions = await _repository.listZenSessions(limit: 50);

    final todayIso = DateKeys.toIsoDate(now);
    final yesterdayIso = DateKeys.toIsoDate(
      DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1)),
    );
    _todayGratitude = await _repository.getGratitudeForDate(todayIso);
    _yesterdayGratitude = await _repository.getGratitudeForDate(yesterdayIso);
    _pastGratitude = await _repository.listPastGratitudeEntries(limit: 30);
    _pendingOutboxCount = await _repository.countPendingOutbox();

    _activeInsight = await _coachService.buildPeriodicInsight(
      CoachContext(
        recentEpisodes: _allEpisodes.take(20).toList(),
        recentZenSessions: _zenSessions,
        dailyGoal: _prefs.dailyGoal,
        totalEpisodes: _stats.totalEpisodes,
        lastInsightEpisodeCount: _stats.lastInsightEpisodeCount,
      ),
      languageCode: _effectiveLanguageCode,
    );
    notifyListeners();
  }

  Future<void> _refreshOutboxCount() async {
    if (_disposed) return;
    final nextCount = await _repository.countPendingOutbox();
    if (!_disposed && nextCount != _pendingOutboxCount) {
      _pendingOutboxCount = nextCount;
      notifyListeners();
    }
  }

  Future<void> completeOnboarding({required bool telemetryOptIn}) async {
    await _repository.setSetting('onboarding_complete', 'true');
    await _telemetrySync.setOptIn(telemetryOptIn);
    await refreshState();
  }

  Future<void> acknowledgeTelemetryPrompt({required bool optIn}) async {
    await _telemetrySync.setOptIn(optIn);
    await refreshState();
  }

  Future<RageEpisode> addEpisode({
    required int intensity,
    String? notes,
    required List<String> tags,
  }) async {
    final created = await _repository.insertEpisode(
      intensity: intensity,
      notes: notes,
      tags: tags,
    );
    await refreshState();
    await _telemetrySync.recordEpisodeIfOptedIn(
      episode: created,
      dailyGoal: _prefs.dailyGoal,
      currentStreak: _stats.currentStreak,
      localeLang: _effectiveLanguageCode,
    );
    await _refreshOutboxCount();
    _triggerBackgroundFlush();
    return created;
  }

  Future<void> updateEpisode(RageEpisode updated) async {
    await _repository.updateEpisode(updated);
    await refreshState();
  }

  Future<void> deleteEpisode(String id) async {
    await _repository.deleteEpisode(id);
    await refreshState();
  }

  Future<void> saveTodayGratitude(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    await _repository.saveGratitude(trimmed);
    await refreshState();
  }

  Future<void> recordZenSession({
    required ZenBreathingPattern pattern,
    required int durationSeconds,
    required int completedCycles,
    String? linkedEpisodeId,
  }) async {
    final session = await _repository.insertZenSession(
      pattern: pattern,
      durationSeconds: durationSeconds,
      completedCycles: completedCycles,
      linkedEpisodeId: linkedEpisodeId,
    );
    await refreshState();
    await _telemetrySync.recordZenSessionIfOptedIn(
      session: session,
      dailyGoal: _prefs.dailyGoal,
      currentStreak: _stats.currentStreak,
      localeLang: _effectiveLanguageCode,
    );
    await _refreshOutboxCount();
    _triggerBackgroundFlush();
  }

  Future<CoachAdvice> adviseForEpisode(
    RageEpisode episode, {
    String? languageCode,
  }) {
    return _coachService.adviseForEpisode(
      episode,
      CoachContext(
        recentEpisodes: _allEpisodes.take(30).toList(),
        recentZenSessions: _zenSessions,
        dailyGoal: _prefs.dailyGoal,
        totalEpisodes: _stats.totalEpisodes,
        lastInsightEpisodeCount: _stats.lastInsightEpisodeCount,
      ),
      languageCode: languageCode ?? _effectiveLanguageCode,
    );
  }

  Future<void> dismissPeriodicInsight() async {
    await _repository.setSetting(
      'last_insight_episode_count',
      _stats.totalEpisodes.toString(),
    );
    _activeInsight = null;
    await refreshState();
  }

  Future<void> updateDailyGoal(int goal) async {
    await _repository.updateDailyGoal(goal);
    await refreshState();
  }

  Future<void> addCustomTrigger(String label) async {
    await _repository.addCustomTrigger(label);
    await refreshState();
  }

  Future<void> removeCustomTrigger(String label) async {
    await _repository.removeCustomTrigger(label);
    await refreshState();
  }

  Future<void> setLocaleOverride(String mode) async {
    await _repository.setSetting('locale_override', mode);
    await refreshState();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final raw = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _repository.setSetting('theme_mode', raw);
    await refreshState();
  }

  Future<void> setTelemetryOptIn(
    bool enabled, {
    bool deleteCloudData = false,
  }) async {
    await _telemetrySync.setOptIn(enabled, deleteCloudData: deleteCloudData);
    await refreshState();
  }

  Future<void> rotateTelemetryCohortId() async {
    await _telemetrySync.rotateCohortId();
    await refreshState();
  }

  Future<void> requestCloudDeletion() async {
    await _telemetrySync.requestCloudCohortDeletion();
    await refreshState();
  }

  Future<bool> exportCsv() => _exportService.exportEpisodesCsv();

  Future<bool> exportBackupJson() => _exportService.exportBackupJson();

  Future<bool> pickAndRestoreBackupJson() async {
    final content = await _exportService.pickBackupJsonContent();
    if (content == null) return false;
    await restoreBackupJsonFromContent(content);
    return true;
  }

  Future<void> restoreBackupJsonFromContent(String jsonContent) async {
    await _repository.restoreFromBackupJson(jsonContent);
    await refreshState();
  }

  Future<void> resetAll({required bool deleteCloudData}) async {
    if (deleteCloudData) {
      await _telemetrySync.requestCloudCohortDeletion();
    }
    await _repository.resetAll(preserveTelemetrySettings: !deleteCloudData);
    await refreshState();
  }

  Future<void> disposeResources() async {
    _disposed = true;
    await _inFlightFlush;
    await _repository.close();
  }
}
