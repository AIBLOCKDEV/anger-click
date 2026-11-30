import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../models/dashboard_stats.dart';
import '../models/gratitude_entry.dart';
import '../models/rage_episode.dart';
import '../models/zen_session.dart';
import '../utils/date_keys.dart';
import '../utils/uuid_v4.dart';

class OutboxRow {
  final String clientEventId;
  final String eventType;
  final String payloadJson;
  final String createdAtUtc;
  final int attempts;
  final String? lastError;

  const OutboxRow({
    required this.clientEventId,
    required this.eventType,
    required this.payloadJson,
    required this.createdAtUtc,
    required this.attempts,
    this.lastError,
  });

  factory OutboxRow.fromDbMap(Map<String, Object?> map) {
    return OutboxRow(
      clientEventId: map['client_event_id'] as String,
      eventType: map['event_type'] as String,
      payloadJson: map['payload_json'] as String,
      createdAtUtc: map['created_at_utc'] as String,
      attempts: map['attempts'] as int? ?? 0,
      lastError: map['last_error'] as String?,
    );
  }
}

class LocalDatabaseRepository {
  LocalDatabaseRepository._(this._db, {DateTime Function()? nowProvider})
      : _nowProvider = nowProvider ?? DateTime.now;

  final Database _db;
  final DateTime Function() _nowProvider;

  DateTime get now => _nowProvider();

  static Future<LocalDatabaseRepository> open({
    String dbName = 'anger_click.db',
    DateTime Function()? nowProvider,
  }) async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, dbName);
    final db = await openDatabase(
      fullPath,
      version: 1,
      onCreate: onCreateSchema,
    );
    return LocalDatabaseRepository._(db, nowProvider: nowProvider);
  }

  factory LocalDatabaseRepository.withDatabase(
    Database db, {
    DateTime Function()? nowProvider,
  }) {
    return LocalDatabaseRepository._(db, nowProvider: nowProvider);
  }

  static Future<void> onCreateSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE episodes (
        id TEXT PRIMARY KEY,
        occurred_at_utc TEXT NOT NULL,
        local_date TEXT NOT NULL,
        local_hour INTEGER NOT NULL CHECK(local_hour BETWEEN 0 AND 23),
        day_of_week INTEGER NOT NULL CHECK(day_of_week BETWEEN 1 AND 7),
        utc_offset_minutes INTEGER NOT NULL,
        intensity INTEGER NOT NULL CHECK(intensity BETWEEN 1 AND 10),
        notes TEXT,
        tags_json TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_episodes_local_date ON episodes(local_date)',
    );
    await db.execute(
      'CREATE INDEX idx_episodes_occurred_at ON episodes(occurred_at_utc DESC)',
    );

    await db.execute('''
      CREATE TABLE gratitude_entries (
        id TEXT PRIMARY KEY,
        local_date TEXT NOT NULL UNIQUE,
        text TEXT NOT NULL,
        updated_at_utc TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE zen_sessions (
        id TEXT PRIMARY KEY,
        started_at_utc TEXT NOT NULL,
        local_date TEXT NOT NULL,
        pattern_code TEXT NOT NULL,
        duration_seconds INTEGER NOT NULL CHECK(duration_seconds >= 0),
        completed_cycles INTEGER NOT NULL CHECK(completed_cycles >= 0),
        linked_episode_id TEXT
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_zen_local_date ON zen_sessions(local_date)',
    );

    await db.execute('''
      CREATE TABLE telemetry_outbox (
        client_event_id TEXT PRIMARY KEY,
        event_type TEXT NOT NULL,
        payload_json TEXT NOT NULL,
        created_at_utc TEXT NOT NULL,
        attempts INTEGER NOT NULL DEFAULT 0,
        last_error TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE daily_evaluations (
        local_date TEXT PRIMARY KEY,
        goal_used INTEGER NOT NULL CHECK(goal_used >= 1),
        episode_count INTEGER NOT NULL CHECK(episode_count >= 0),
        xp_awarded INTEGER NOT NULL CHECK(xp_awarded >= 0),
        met_goal INTEGER NOT NULL CHECK(met_goal IN (0, 1))
      )
    ''');

    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> close() async {
    await _db.close();
  }

  // ---------------------------------------------------------------------------
  // Settings helpers
  // ---------------------------------------------------------------------------

  Future<String?> getSetting(String key) async {
    final rows = await _db.query(
      'app_settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String;
  }

  Future<void> setSetting(String key, String value) async {
    await _db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _setSettingTxn(Transaction txn, String key, String value) async {
    await txn.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> _getSettingTxn(Transaction txn, String key) async {
    final rows = await txn.query(
      'app_settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String;
  }

  Future<int> _getIntSetting(String key, int fallback) async {
    final raw = await getSetting(key);
    return raw == null ? fallback : (int.tryParse(raw) ?? fallback);
  }

  Future<UserPreferences> loadPreferences() async {
    final dailyGoal = (await _getIntSetting('daily_goal', 3)).clamp(1, 20);
    final onboardingComplete = await getSetting('onboarding_complete') == 'true';
    final telemetryOptIn = await getSetting('telemetry_opt_in') == 'true';
    final telemetryPrompted = await getSetting('telemetry_prompted') == 'true';
    final cohortId = await getSetting('anonymous_cohort_id');
    final localeOverride = await getSetting('locale_override') ?? 'system';
    final themeRaw = await getSetting('theme_mode') ?? 'system';
    final themeMode = switch (themeRaw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final customTriggersRaw = await getSetting('custom_triggers_json') ?? '[]';
    List<String> customTriggers = const [];
    try {
      customTriggers = List<String>.unmodifiable(
        (jsonDecode(customTriggersRaw) as List).cast<String>(),
      );
    } catch (_) {
      customTriggers = const [];
    }

    return UserPreferences(
      dailyGoal: dailyGoal,
      onboardingComplete: onboardingComplete,
      telemetryOptIn: telemetryOptIn,
      telemetryPrompted: telemetryPrompted,
      anonymousCohortId: cohortId,
      localeOverride: localeOverride,
      themeMode: themeMode,
      customTriggers: customTriggers,
    );
  }

  Future<void> updateDailyGoal(int goal) async {
    await setSetting('daily_goal', goal.clamp(1, 20).toString());
  }

  Future<void> addCustomTrigger(String label) async {
    final trimmed = label.trim();
    if (trimmed.isEmpty) return;
    final prefs = await loadPreferences();
    if (prefs.customTriggers.any((e) => e.toLowerCase() == trimmed.toLowerCase()) ||
        TriggerCatalog.canonicalCodes.contains(trimmed.toLowerCase())) {
      return;
    }
    final next = [...prefs.customTriggers, trimmed];
    await setSetting('custom_triggers_json', jsonEncode(next));
  }

  Future<void> removeCustomTrigger(String label) async {
    final prefs = await loadPreferences();
    final next = prefs.customTriggers.where((e) => e != label).toList();
    await setSetting('custom_triggers_json', jsonEncode(next));
  }

  // ---------------------------------------------------------------------------
  // Legacy migration from SharedPreferences('rageData')
  // ---------------------------------------------------------------------------

  Future<void> migrateFromSharedPreferencesIfNeeded(SharedPreferences prefs) async {
    if (await getSetting('legacy_migrated') == 'true') return;

    final raw = prefs.getString('rageData');
    if (raw == null || raw.trim().isEmpty) {
      await setSetting('legacy_migrated', 'true');
      return;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        await setSetting('legacy_migrated', 'true');
        return;
      }

      await _db.transaction((txn) async {
        final history = decoded['history'];
        if (history is List) {
          for (final item in history) {
            if (item is! Map) continue;
            final tsRaw = item['timestamp']?.toString();
            final intensityRaw = item['intensity'];
            if (tsRaw == null || intensityRaw is! num) continue;
            final parsed = DateTime.tryParse(tsRaw);
            if (parsed == null) continue;
            final local = parsed.isUtc ? parsed.toLocal() : parsed;
            final utc = parsed.isUtc ? parsed : parsed.toUtc();
            final intensity = intensityRaw.toInt().clamp(1, 10);
            final notes = item['notes']?.toString();
            final tagsRaw = item['tags'];
            final normalizedTags = tagsRaw is List
                ? TriggerCatalog.normalizeTags(tagsRaw.map((e) => e.toString()))
                : <String>[];

            await txn.insert(
              'episodes',
              RageEpisode(
                id: generateUuidV4(),
                occurredAtUtc: utc.toIso8601String(),
                localDate: DateKeys.toIsoDate(local),
                localHour: local.hour,
                dayOfWeek: local.weekday,
                utcOffsetMinutes: local.timeZoneOffset.inMinutes,
                intensity: intensity,
                notes: (notes != null && notes.trim().isNotEmpty) ? notes : null,
                tags: normalizedTags,
              ).toDbMap(),
              conflictAlgorithm: ConflictAlgorithm.ignore,
            );
          }
        }

        final gratitude = decoded['gratitude'];
        if (gratitude is List) {
          for (final item in gratitude) {
            if (item is! Map) continue;
            final dateRaw = item['date']?.toString();
            final text = item['text']?.toString();
            if (dateRaw == null || text == null || text.trim().isEmpty) continue;
            final isoDate = DateKeys.parseLegacyDdMmYyyy(dateRaw) ??
                (DateKeys.parseIsoDate(dateRaw) != null ? dateRaw : null);
            if (isoDate == null) continue;

            await txn.insert(
              'gratitude_entries',
              GratitudeEntry(
                id: generateUuidV4(),
                localDate: isoDate,
                text: text.trim(),
                updatedAtUtc: now.toUtc().toIso8601String(),
              ).toDbMap(),
              conflictAlgorithm: ConflictAlgorithm.ignore,
            );
          }
        }

        final goals = decoded['goals'];
        if (goals is Map && goals['daily'] is num) {
          final goal = (goals['daily'] as num).toInt().clamp(1, 20);
          await _setSettingTxn(txn, 'daily_goal', goal.toString());
        }

        final profile = decoded['profile'];
        var migratedXp = 0;
        var migratedLevel = 1;
        if (profile is Map) {
          if (profile['xp'] is num) {
            migratedXp = max(0, (profile['xp'] as num).toInt());
          }
          if (profile['level'] is num) {
            migratedLevel = max(1, (profile['level'] as num).toInt());
          }
        }
        final effectiveLevel = max(migratedLevel, DateKeys.levelForXp(migratedXp));
        await _setSettingTxn(txn, 'legacy_xp_baseline', migratedXp.toString());
        await _setSettingTxn(txn, 'xp', migratedXp.toString());
        await _setSettingTxn(txn, 'legacy_level_floor', effectiveLevel.toString());
        await _setSettingTxn(txn, 'level', effectiveLevel.toString());

        final streaks = decoded['streaks'];
        final yesterdayIso = DateKeys.toIsoDate(
          DateKeys.addDays(now, -1),
        );
        var currentStreak = 0;
        var longestStreak = 0;
        String? lastEvalIso;

        if (streaks is Map) {
          if (streaks['current'] is num) {
            currentStreak = max(0, (streaks['current'] as num).toInt());
          }
          if (streaks['longest'] is num) {
            longestStreak = max(currentStreak, (streaks['longest'] as num).toInt());
          }
          final lastUpdateRaw = streaks['lastUpdate']?.toString();
          if (lastUpdateRaw != null) {
            final parsed = DateKeys.parseLegacyDdMmYyyy(lastUpdateRaw);
            if (parsed != null) {
              // Clamp to yesterday so today is never treated as closed
              lastEvalIso = parsed.compareTo(yesterdayIso) > 0
                  ? yesterdayIso
                  : parsed;
            }
          }
        }

        await _setSettingTxn(txn, 'legacy_streak_baseline', currentStreak.toString());
        await _setSettingTxn(txn, 'legacy_longest_streak_baseline', longestStreak.toString());
        await _setSettingTxn(txn, 'current_streak', currentStreak.toString());
        await _setSettingTxn(txn, 'longest_streak', longestStreak.toString());
        await _setSettingTxn(
          txn,
          'last_streak_eval_date',
          lastEvalIso ?? yesterdayIso,
        );

        final onboardingDone = decoded['onboardingComplete'] == true;
        await _setSettingTxn(
          txn,
          'onboarding_complete',
          onboardingDone ? 'true' : 'false',
        );
        await _setSettingTxn(txn, 'telemetry_opt_in', 'false');
        await _setSettingTxn(txn, 'telemetry_prompted', 'false');
        await _setSettingTxn(txn, 'legacy_migrated', 'true');
      });
    } catch (_) {
      await setSetting('legacy_migrated', 'true');
    }
  }

  // ---------------------------------------------------------------------------
  // Episodes CRUD
  // ---------------------------------------------------------------------------

  Future<RageEpisode> insertEpisode({
    required int intensity,
    String? notes,
    required List<String> tags,
    DateTime? occurredAtLocal,
  }) async {
    final local = occurredAtLocal ?? now;
    final utc = local.toUtc();
    final trimmedNotes = notes?.trim();
    final episode = RageEpisode(
      id: generateUuidV4(),
      occurredAtUtc: utc.toIso8601String(),
      localDate: DateKeys.toIsoDate(local),
      localHour: local.hour,
      dayOfWeek: local.weekday,
      utcOffsetMinutes: local.timeZoneOffset.inMinutes,
      intensity: intensity.clamp(1, 10),
      notes: (trimmedNotes != null && trimmedNotes.isNotEmpty) ? trimmedNotes : null,
      tags: List.unmodifiable(TriggerCatalog.normalizeTags(tags)),
    );
    await _db.insert('episodes', episode.toDbMap());
    return episode;
  }

  Future<void> updateEpisode(RageEpisode updated) async {
    await _db.transaction((txn) async {
      final existingRows = await txn.query(
        'episodes',
        where: 'id = ?',
        whereArgs: [updated.id],
        limit: 1,
      );
      if (existingRows.isEmpty) return;
      final oldDate = existingRows.first['local_date'] as String;

      await txn.update(
        'episodes',
        updated.copyWith(
          intensity: updated.intensity.clamp(1, 10),
          tags: List.unmodifiable(TriggerCatalog.normalizeTags(updated.tags)),
        ).toDbMap(),
        where: 'id = ?',
        whereArgs: [updated.id],
      );

      await _reconcileClosedDayIfEvaluatedTxn(txn, oldDate);
      if (updated.localDate != oldDate) {
        await _reconcileClosedDayIfEvaluatedTxn(txn, updated.localDate);
      }
      await _recomputeXpAndStreaksTxn(txn);
    });
  }

  Future<void> deleteEpisode(String id) async {
    await _db.transaction((txn) async {
      final existingRows = await txn.query(
        'episodes',
        columns: ['local_date'],
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existingRows.isEmpty) return;
      final oldDate = existingRows.first['local_date'] as String;

      await txn.delete('episodes', where: 'id = ?', whereArgs: [id]);
      await _reconcileClosedDayIfEvaluatedTxn(txn, oldDate);
      await _recomputeXpAndStreaksTxn(txn);
    });
  }

  Future<List<RageEpisode>> listEpisodes({
    int? limit,
    int? offset,
    int? minIntensity,
    String? triggerFilter,
  }) async {
    final rows = await _db.query(
      'episodes',
      orderBy: 'occurred_at_utc DESC, rowid DESC',
    );
    var list = rows.map(RageEpisode.fromDbMap);
    if (minIntensity != null) {
      list = list.where((e) => e.intensity >= minIntensity);
    }
    if (triggerFilter != null && triggerFilter.isNotEmpty) {
      list = list.where((e) => e.tags.contains(triggerFilter));
    }
    final filtered = list.toList();
    if (offset != null && offset > 0) {
      if (offset >= filtered.length) return [];
      final end = limit != null ? min(filtered.length, offset + limit) : filtered.length;
      return filtered.sublist(offset, end);
    }
    if (limit != null && filtered.length > limit) {
      return filtered.sublist(0, limit);
    }
    return filtered;
  }

  Future<RageEpisode?> getLatestEpisode() async {
    final rows = await _db.query(
      'episodes',
      orderBy: 'occurred_at_utc DESC, rowid DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return RageEpisode.fromDbMap(rows.first);
  }

  // ---------------------------------------------------------------------------
  // Streaks & XP evaluation (daily_evaluations ledger)
  // ---------------------------------------------------------------------------

  Future<void> evaluateClosedDaysUpToYesterday() async {
    final yesterday = DateKeys.addDays(now, -1);
    final yesterdayIso = DateKeys.toIsoDate(yesterday);

    await _db.transaction((txn) async {
      final lastEvalRaw = await _getSettingTxn(txn, 'last_streak_eval_date');
      if (lastEvalRaw == null) {
        // First time initialization: anchor at yesterday without phantom retroactive XP
        await _setSettingTxn(txn, 'last_streak_eval_date', yesterdayIso);
        return;
      }
      final lastEvalDate = DateKeys.parseIsoDate(lastEvalRaw);
      if (lastEvalDate == null || !lastEvalDate.isBefore(yesterday)) {
        return;
      }

      final goalRaw = await _getSettingTxn(txn, 'daily_goal');
      final dailyGoal = (int.tryParse(goalRaw ?? '3') ?? 3).clamp(1, 20);

      var cursor = DateKeys.addDays(lastEvalDate, 1);
      while (!cursor.isAfter(yesterday)) {
        final iso = DateKeys.toIsoDate(cursor);
        final countResult = await txn.rawQuery(
          'SELECT COUNT(*) AS cnt FROM episodes WHERE local_date = ?',
          [iso],
        );
        final count = (countResult.first['cnt'] as int?) ?? 0;
        final eval = _evaluateDay(iso, count, dailyGoal);
        await txn.insert(
          'daily_evaluations',
          eval,
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
        cursor = DateKeys.addDays(cursor, 1);
      }

      await _setSettingTxn(txn, 'last_streak_eval_date', yesterdayIso);
      await _recomputeXpAndStreaksTxn(txn);
    });
  }

  Map<String, Object?> _evaluateDay(String localDate, int count, int goalUsed) {
    final metGoal = count <= goalUsed ? 1 : 0;
    final xpAwarded = count == 0 ? 15 : (count <= goalUsed ? 10 : 0);
    return {
      'local_date': localDate,
      'goal_used': goalUsed,
      'episode_count': count,
      'xp_awarded': xpAwarded,
      'met_goal': metGoal,
    };
  }

  Future<void> _reconcileClosedDayIfEvaluatedTxn(
    Transaction txn,
    String localDate,
  ) async {
    final rows = await txn.query(
      'daily_evaluations',
      where: 'local_date = ?',
      whereArgs: [localDate],
      limit: 1,
    );
    if (rows.isEmpty) return;

    final goalUsed = (rows.first['goal_used'] as int).clamp(1, 20);
    final countResult = await txn.rawQuery(
      'SELECT COUNT(*) AS cnt FROM episodes WHERE local_date = ?',
      [localDate],
    );
    final count = (countResult.first['cnt'] as int?) ?? 0;
    await txn.update(
      'daily_evaluations',
      _evaluateDay(localDate, count, goalUsed),
      where: 'local_date = ?',
      whereArgs: [localDate],
    );
  }

  Future<void> _recomputeXpAndStreaksTxn(Transaction txn) async {
    final baselineRaw = await _getSettingTxn(txn, 'legacy_xp_baseline');
    final baselineXp = int.tryParse(baselineRaw ?? '0') ?? 0;

    final levelFloorRaw = await _getSettingTxn(txn, 'legacy_level_floor');
    final levelFloor = int.tryParse(levelFloorRaw ?? '1') ?? 1;

    final xpSumRows = await txn.rawQuery(
      'SELECT COALESCE(SUM(xp_awarded), 0) AS total_xp FROM daily_evaluations',
    );
    final evalXp = (xpSumRows.first['total_xp'] as int?) ?? 0;
    final totalXp = baselineXp + evalXp;
    final computedLevel = max(levelFloor, DateKeys.levelForXp(totalXp));

    // Recompute streak from daily_evaluations ordered chronologically
    final evalRows = await txn.query(
      'daily_evaluations',
      columns: ['local_date', 'met_goal'],
      orderBy: 'local_date ASC',
    );

    final legacyStreak = int.tryParse(
          (await _getSettingTxn(txn, 'legacy_streak_baseline')) ?? '0',
        ) ??
        0;
    final legacyLongest = int.tryParse(
          (await _getSettingTxn(txn, 'legacy_longest_streak_baseline')) ?? '0',
        ) ??
        0;

    var currentStreak = legacyStreak;
    var longestStreak = max(legacyStreak, legacyLongest);

    for (final row in evalRows) {
      final metGoal = (row['met_goal'] as int) == 1;
      if (metGoal) {
        currentStreak++;
        if (currentStreak > longestStreak) {
          longestStreak = currentStreak;
        }
      } else {
        currentStreak = 0;
      }
    }

    await _setSettingTxn(txn, 'xp', totalXp.toString());
    await _setSettingTxn(txn, 'level', computedLevel.toString());
    await _setSettingTxn(txn, 'current_streak', currentStreak.toString());
    await _setSettingTxn(txn, 'longest_streak', longestStreak.toString());
  }

  // ---------------------------------------------------------------------------
  // Gratitude & Zen Sessions
  // ---------------------------------------------------------------------------

  Future<GratitudeEntry> saveGratitude(String text, {DateTime? dateLocal}) async {
    final targetDate = DateKeys.toIsoDate(dateLocal ?? now);
    final trimmed = text.trim();
    final existing = await getGratitudeForDate(targetDate);
    final entry = GratitudeEntry(
      id: existing?.id ?? generateUuidV4(),
      localDate: targetDate,
      text: trimmed,
      updatedAtUtc: now.toUtc().toIso8601String(),
    );
    await _db.insert(
      'gratitude_entries',
      entry.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return entry;
  }

  Future<GratitudeEntry?> getGratitudeForDate(String isoDate) async {
    final rows = await _db.query(
      'gratitude_entries',
      where: 'local_date = ?',
      whereArgs: [isoDate],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return GratitudeEntry.fromDbMap(rows.first);
  }

  Future<List<GratitudeEntry>> listPastGratitudeEntries({int limit = 30}) async {
    final rows = await _db.query(
      'gratitude_entries',
      orderBy: 'local_date DESC',
      limit: limit,
    );
    return rows.map(GratitudeEntry.fromDbMap).toList();
  }

  Future<ZenSession> insertZenSession({
    required ZenBreathingPattern pattern,
    required int durationSeconds,
    required int completedCycles,
    String? linkedEpisodeId,
    DateTime? startedAtLocal,
  }) async {
    final local = startedAtLocal ?? now;
    final session = ZenSession(
      id: generateUuidV4(),
      startedAtUtc: local.toUtc().toIso8601String(),
      localDate: DateKeys.toIsoDate(local),
      pattern: pattern,
      durationSeconds: max(0, durationSeconds),
      completedCycles: max(0, completedCycles),
      linkedEpisodeId: linkedEpisodeId,
    );
    await _db.insert('zen_sessions', session.toDbMap());
    return session;
  }

  Future<List<ZenSession>> listZenSessions({int? limit}) async {
    final rows = await _db.query(
      'zen_sessions',
      orderBy: 'started_at_utc DESC, rowid DESC',
      limit: limit,
    );
    return rows.map(ZenSession.fromDbMap).toList();
  }

  // ---------------------------------------------------------------------------
  // Dashboard Stats & Charts
  // ---------------------------------------------------------------------------

  Future<DashboardStats> loadDashboardStats() async {
    final current = now;
    final todayIso = DateKeys.toIsoDate(current);
    final weekStart = DateKeys.isoWeekStart(current);
    final weekEnd = DateKeys.addDays(weekStart, 6);
    final weekStartIso = DateKeys.toIsoDate(weekStart);
    final weekEndIso = DateKeys.toIsoDate(weekEnd);
    final monthPrefix = '${current.year.toString().padLeft(4, '0')}-${current.month.toString().padLeft(2, '0')}';
    final yearPrefix = current.year.toString().padLeft(4, '0');

    final todayRows = await _db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM episodes WHERE local_date = ?',
      [todayIso],
    );
    final todayCount = (todayRows.first['cnt'] as int?) ?? 0;

    final weekRows = await _db.rawQuery(
      'SELECT local_date, COUNT(*) AS cnt FROM episodes WHERE local_date >= ? AND local_date <= ? GROUP BY local_date',
      [weekStartIso, weekEndIso],
    );
    final weekMap = <String, int>{};
    var thisWeekCount = 0;
    for (final row in weekRows) {
      final date = row['local_date'] as String;
      final cnt = (row['cnt'] as int?) ?? 0;
      weekMap[date] = cnt;
      thisWeekCount += cnt;
    }
    final isoWeekDailyCounts = List<int>.generate(7, (i) {
      final dateIso = DateKeys.toIsoDate(DateKeys.addDays(weekStart, i));
      return weekMap[dateIso] ?? 0;
    });

    final monthRows = await _db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM episodes WHERE local_date LIKE ?',
      ['$monthPrefix-%'],
    );
    final thisMonthCount = (monthRows.first['cnt'] as int?) ?? 0;

    final yearRows = await _db.rawQuery(
      'SELECT substr(local_date, 6, 2) AS mm, COUNT(*) AS cnt FROM episodes WHERE local_date LIKE ? GROUP BY mm',
      ['$yearPrefix-%'],
    );
    final currentYearMonthlyCounts = List<int>.filled(12, 0);
    var thisYearCount = 0;
    for (final row in yearRows) {
      final mm = int.tryParse(row['mm'] as String? ?? '');
      final cnt = (row['cnt'] as int?) ?? 0;
      if (mm != null && mm >= 1 && mm <= 12) {
        currentYearMonthlyCounts[mm - 1] = cnt;
      }
      thisYearCount += cnt;
    }

    final yearlyRows = await _db.rawQuery(
      'SELECT substr(local_date, 1, 4) AS yyyy, COUNT(*) AS cnt FROM episodes GROUP BY yyyy ORDER BY yyyy ASC',
    );
    final yearlyTotals = <String, int>{};
    for (final row in yearlyRows) {
      final yyyy = row['yyyy'] as String?;
      if (yyyy != null) {
        yearlyTotals[yyyy] = (row['cnt'] as int?) ?? 0;
      }
    }

    // Last 7 days ending today
    final sevenDaysAgoIso = DateKeys.toIsoDate(DateKeys.addDays(current, -6));
    final last7Rows = await _db.rawQuery(
      'SELECT local_date, COUNT(*) AS cnt FROM episodes WHERE local_date >= ? AND local_date <= ? GROUP BY local_date',
      [sevenDaysAgoIso, todayIso],
    );
    final last7Map = <String, int>{
      for (final row in last7Rows)
        row['local_date'] as String: (row['cnt'] as int?) ?? 0,
    };
    final last7DaysCounts = List<DailyCountPoint>.generate(7, (i) {
      final d = DateKeys.addDays(current, -(6 - i));
      final iso = DateKeys.toIsoDate(d);
      return DailyCountPoint(
        localDate: iso,
        weekday: d.weekday,
        count: last7Map[iso] ?? 0,
      );
    });

    final allTagsRows = await _db.query('episodes', columns: ['tags_json']);
    final triggerCounts = <String, int>{};
    for (final row in allTagsRows) {
      final decoded = (jsonDecode(row['tags_json'] as String) as List).cast<String>();
      for (final tag in decoded) {
        triggerCounts[tag] = (triggerCounts[tag] ?? 0) + 1;
      }
    }

    final totalRows = await _db.rawQuery('SELECT COUNT(*) AS cnt FROM episodes');
    final totalEpisodes = (totalRows.first['cnt'] as int?) ?? 0;

    return DashboardStats(
      todayCount: todayCount,
      thisWeekCount: thisWeekCount,
      thisMonthCount: thisMonthCount,
      thisYearCount: thisYearCount,
      totalEpisodes: totalEpisodes,
      currentStreak: await _getIntSetting('current_streak', 0),
      longestStreak: await _getIntSetting('longest_streak', 0),
      xp: await _getIntSetting('xp', 0),
      level: await _getIntSetting('level', 1),
      lastInsightEpisodeCount:
          await _getIntSetting('last_insight_episode_count', 0),
      last7DaysCounts: last7DaysCounts,
      isoWeekDailyCounts: isoWeekDailyCounts,
      currentYearMonthlyCounts: currentYearMonthlyCounts,
      yearlyTotals: yearlyTotals,
      triggerCounts: triggerCounts,
    );
  }

  // ---------------------------------------------------------------------------
  // Telemetry Outbox Helpers
  // ---------------------------------------------------------------------------

  Future<void> enqueueOutbox({
    required String clientEventId,
    required String eventType,
    required Map<String, dynamic> payload,
  }) async {
    await _db.insert(
      'telemetry_outbox',
      {
        'client_event_id': clientEventId,
        'event_type': eventType,
        'payload_json': jsonEncode(payload),
        'created_at_utc': now.toUtc().toIso8601String(),
        'attempts': 0,
        'last_error': null,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<OutboxRow>> listPendingOutbox({int limit = 50}) async {
    final rows = await _db.query(
      'telemetry_outbox',
      orderBy: 'created_at_utc ASC',
      limit: limit,
    );
    return rows.map(OutboxRow.fromDbMap).toList();
  }

  Future<int> countPendingOutbox() async {
    final rows = await _db.rawQuery('SELECT COUNT(*) AS cnt FROM telemetry_outbox');
    return (rows.first['cnt'] as int?) ?? 0;
  }

  Future<void> deleteOutboxItems(List<String> clientEventIds) async {
    if (clientEventIds.isEmpty) return;
    final placeholders = List.filled(clientEventIds.length, '?').join(',');
    await _db.delete(
      'telemetry_outbox',
      where: 'client_event_id IN ($placeholders)',
      whereArgs: clientEventIds,
    );
  }

  Future<void> markOutboxAttemptFailed(
    List<String> clientEventIds,
    String error, {
    int maxAttempts = 10,
  }) async {
    if (clientEventIds.isEmpty) return;
    await _db.transaction((txn) async {
      for (final id in clientEventIds) {
        await txn.rawUpdate(
          'UPDATE telemetry_outbox SET attempts = attempts + 1, last_error = ? WHERE client_event_id = ?',
          [error, id],
        );
      }
      await txn.delete(
        'telemetry_outbox',
        where: "attempts >= ? AND event_type != 'delete_cohort'",
        whereArgs: [maxAttempts],
      );
    });
  }

  Future<void> clearPendingTelemetryEvents() async {
    await _db.delete(
      'telemetry_outbox',
      where: "event_type IN ('episode', 'zen_session')",
    );
  }

  // ---------------------------------------------------------------------------
  // Backup JSON Export, Transactional Restore & Full Reset
  // ---------------------------------------------------------------------------

  static const Set<String> _nonTelemetrySettingKeys = {
    'daily_goal',
    'onboarding_complete',
    'xp',
    'legacy_xp_baseline',
    'legacy_level_floor',
    'legacy_streak_baseline',
    'legacy_longest_streak_baseline',
    'level',
    'current_streak',
    'longest_streak',
    'last_streak_eval_date',
    'last_insight_episode_count',
    'locale_override',
    'theme_mode',
    'custom_triggers_json',
  };

  Future<String> exportBackupJson() async {
    final episodes = await listEpisodes();
    final gratitudeRows = await _db.query('gratitude_entries', orderBy: 'local_date ASC');
    final zenRows = await _db.query('zen_sessions', orderBy: 'started_at_utc ASC');
    final evalRows = await _db.query('daily_evaluations', orderBy: 'local_date ASC');
    final settingRows = await _db.query('app_settings');

    final userSettings = <String, String>{};
    for (final row in settingRows) {
      final key = row['key'] as String;
      if (_nonTelemetrySettingKeys.contains(key)) {
        userSettings[key] = row['value'] as String;
      }
    }

    return jsonEncode({
      'format_version': 1,
      'exported_at_utc': now.toUtc().toIso8601String(),
      'episodes': episodes.map((e) => e.toJson()).toList(),
      'gratitude_entries': gratitudeRows,
      'zen_sessions': zenRows,
      'daily_evaluations': evalRows,
      'user_settings': userSettings,
    });
  }

  Future<void> restoreFromBackupJson(String rawJson) async {
    final dynamic decoded;
    try {
      decoded = jsonDecode(rawJson);
    } catch (_) {
      throw const FormatException('Invalid JSON');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Root JSON must be an object');
    }
    if (decoded['format_version'] != 1) {
      throw const FormatException('Unsupported backup format_version');
    }

    final rawEpisodes = decoded['episodes'];
    final rawGratitude = decoded['gratitude_entries'];
    final rawZen = decoded['zen_sessions'];
    final rawEvals = decoded['daily_evaluations'];
    final rawSettings = decoded['user_settings'];

    if (rawEpisodes is! List ||
        rawGratitude is! List ||
        rawZen is! List ||
        rawEvals is! List ||
        rawSettings is! Map) {
      throw const FormatException('Missing required backup sections');
    }

    final episodes = rawEpisodes
        .map((e) => RageEpisode.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final gratitude = rawGratitude
        .map((e) => GratitudeEntry.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final zenSessions = rawZen
        .map((e) => ZenSession.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    final evaluations = <Map<String, Object?>>[];
    String? maxEvalDate;
    for (final item in rawEvals) {
      final map = Map<String, dynamic>.from(item as Map);
      final localDate = map['local_date'] as String;
      if (DateKeys.parseIsoDate(localDate) == null) {
        throw const FormatException('Invalid daily_evaluation local_date');
      }
      final goalUsed = (map['goal_used'] as num).toInt();
      final episodeCount = (map['episode_count'] as num).toInt();
      final xpAwarded = (map['xp_awarded'] as num).toInt();
      if (goalUsed < 1 || episodeCount < 0 || xpAwarded < 0) {
        throw const FormatException('Invalid daily_evaluation numeric bounds');
      }
      if (maxEvalDate == null || localDate.compareTo(maxEvalDate) > 0) {
        maxEvalDate = localDate;
      }
      evaluations.add({
        'local_date': localDate,
        'goal_used': goalUsed.clamp(1, 20),
        'episode_count': episodeCount,
        'xp_awarded': xpAwarded,
        'met_goal': (map['met_goal'] as num).toInt() == 1 ? 1 : 0,
      });
    }

    final settingsToRestore = <String, String>{};
    rawSettings.forEach((k, v) {
      final key = k.toString();
      if (_nonTelemetrySettingKeys.contains(key)) {
        settingsToRestore[key] = v.toString();
      }
    });

    await _db.transaction((txn) async {
      await txn.delete('episodes');
      await txn.delete('gratitude_entries');
      await txn.delete('zen_sessions');
      await txn.delete('daily_evaluations');

      for (final key in _nonTelemetrySettingKeys) {
        await txn.delete('app_settings', where: 'key = ?', whereArgs: [key]);
      }

      for (final ep in episodes) {
        await txn.insert('episodes', ep.toDbMap());
      }
      for (final g in gratitude) {
        await txn.insert('gratitude_entries', g.toDbMap());
      }
      for (final z in zenSessions) {
        await txn.insert('zen_sessions', z.toDbMap());
      }
      for (final ev in evaluations) {
        await txn.insert('daily_evaluations', ev);
      }
      for (final entry in settingsToRestore.entries) {
        await _setSettingTxn(txn, entry.key, entry.value);
      }
      if (maxEvalDate != null && !settingsToRestore.containsKey('last_streak_eval_date')) {
        await _setSettingTxn(txn, 'last_streak_eval_date', maxEvalDate);
      }
      if (evaluations.isNotEmpty) {
        await _recomputeXpAndStreaksTxn(txn);
      }
      await _setSettingTxn(txn, 'legacy_migrated', 'true');
    });
  }

  Future<void> resetAll({bool preserveTelemetrySettings = true}) async {
    final yesterdayIso = DateKeys.toIsoDate(DateKeys.addDays(now, -1));
    await _db.transaction((txn) async {
      await txn.delete('episodes');
      await txn.delete('gratitude_entries');
      await txn.delete('zen_sessions');
      await txn.delete('daily_evaluations');
      await txn.delete(
        'telemetry_outbox',
        where: "event_type IN ('episode', 'zen_session')",
      );

      for (final key in _nonTelemetrySettingKeys) {
        await txn.delete('app_settings', where: 'key = ?', whereArgs: [key]);
      }

      await _setSettingTxn(txn, 'onboarding_complete', 'true');
      await _setSettingTxn(txn, 'daily_goal', '3');
      await _setSettingTxn(txn, 'xp', '0');
      await _setSettingTxn(txn, 'legacy_xp_baseline', '0');
      await _setSettingTxn(txn, 'legacy_level_floor', '1');
      await _setSettingTxn(txn, 'legacy_streak_baseline', '0');
      await _setSettingTxn(txn, 'legacy_longest_streak_baseline', '0');
      await _setSettingTxn(txn, 'level', '1');
      await _setSettingTxn(txn, 'current_streak', '0');
      await _setSettingTxn(txn, 'longest_streak', '0');
      await _setSettingTxn(txn, 'last_streak_eval_date', yesterdayIso);
      await _setSettingTxn(txn, 'last_insight_episode_count', '0');
      await _setSettingTxn(txn, 'legacy_migrated', 'true');

      if (!preserveTelemetrySettings) {
        await txn.delete('app_settings', where: 'key = ?', whereArgs: ['telemetry_seq']);
        await txn.delete('app_settings', where: 'key = ?', whereArgs: ['last_telemetry_event_utc']);
      }
    });
  }
}
