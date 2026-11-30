import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:anger_click/models/zen_session.dart';
import 'package:anger_click/services/local_database_repository.dart';

void main() {
  sqfliteFfiInit();

  Future<LocalDatabaseRepository> createInMemoryRepo({
    required DateTime Function() nowProvider,
  }) async {
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        singleInstance: false,
        onCreate: LocalDatabaseRepository.onCreateSchema,
      ),
    );
    return LocalDatabaseRepository.withDatabase(db, nowProvider: nowProvider);
  }

  group('Legacy migration from SharedPreferences', () {
    test('migrates rageData idempotently without demoting level and sets telemetry_prompted=false', () async {
      final now = DateTime(2026, 11, 29, 14, 0);
      final repo = await createInMemoryRepo(nowProvider: () => now);
      addTearDown(repo.close);

      SharedPreferences.setMockInitialValues({
        'rageData': jsonEncode({
          'daily': [
            {'date': '28/11/2026', 'count': 2}
          ],
          'weekly': [0, 0, 0, 0, 0, 0, 2],
          'monthly': List.filled(12, 0),
          'yearly': {'2026': 2},
          'history': [
            {
              'timestamp': '2026-11-28T15:30:00.000',
              'intensity': 7,
              'notes': 'Traffic jam',
              'tags': ['Traffic', 'Work'],
            }
          ],
          'goals': {'daily': 4},
          'streaks': {'current': 5, 'longest': 9, 'lastUpdate': '28/11/2026'},
          'profile': {
            'level': 3,
            'xp': 160, // Legacy level 3 was 150 XP; new curve level 3 is 250 XP
            'lastAnalysisCount': 0,
          },
          'gratitude': [
            {'date': '28/11/2026', 'text': 'Coffee with friend'}
          ],
          'onboardingComplete': true,
        }),
      });

      final prefs = await SharedPreferences.getInstance();
      await repo.migrateFromSharedPreferencesIfNeeded(prefs);
      // Idempotency: second call must not duplicate rows or fail
      await repo.migrateFromSharedPreferencesIfNeeded(prefs);

      final episodes = await repo.listEpisodes();
      expect(episodes, hasLength(1));
      expect(episodes.first.intensity, 7);
      expect(episodes.first.notes, 'Traffic jam');
      expect(episodes.first.tags, ['traffic', 'work']);
      expect(episodes.first.localDate, '2026-11-28');

      final gratitude = await repo.getGratitudeForDate('2026-11-28');
      expect(gratitude?.text, 'Coffee with friend');

      final userPrefs = await repo.loadPreferences();
      expect(userPrefs.dailyGoal, 4);
      expect(userPrefs.onboardingComplete, isTrue);
      expect(userPrefs.telemetryOptIn, isFalse);
      expect(userPrefs.telemetryPrompted, isFalse);

      final stats = await repo.loadDashboardStats();
      expect(stats.xp, 160);
      expect(stats.level, 3); // Never demoted
      expect(stats.currentStreak, 5);
      expect(stats.longestStreak, 9);
    });

    test('handles corrupt legacy JSON gracefully without throwing', () async {
      final repo = await createInMemoryRepo(nowProvider: () => DateTime(2026, 11, 29));
      addTearDown(repo.close);

      SharedPreferences.setMockInitialValues({'rageData': '{corrupt-json'});
      final prefs = await SharedPreferences.getInstance();

      await repo.migrateFromSharedPreferencesIfNeeded(prefs);

      expect(await repo.listEpisodes(), isEmpty);
      expect(await repo.getSetting('legacy_migrated'), 'true');
    });
  });

  group('Deterministic stats, ISO rollovers, streaks, and XP ledger', () {
    test('evaluates missed closed days sequentially and rewards 0-episode days with +15 XP', () async {
      var currentNow = DateTime(2026, 11, 25, 10, 0);
      final repo = await createInMemoryRepo(nowProvider: () => currentNow);
      addTearDown(repo.close);

      // Initialize on Nov 25: last_streak_eval_date = 2026-11-24
      await repo.evaluateClosedDaysUpToYesterday();
      // Add 1 episode on Nov 25 (within dailyGoal=3 -> +10 XP when Nov 25 closes)
      await repo.insertEpisode(intensity: 5, notes: null, tags: ['work']);

      // Advance clock to Nov 28 (Nov 25 had 1 episode -> +10 XP; Nov 26 had 0 -> +15 XP; Nov 27 had 0 -> +15 XP)
      currentNow = DateTime(2026, 11, 28, 9, 0);
      await repo.evaluateClosedDaysUpToYesterday();

      final stats = await repo.loadDashboardStats();
      expect(stats.currentStreak, 3);
      expect(stats.longestStreak, 3);
      expect(stats.xp, 40);
      expect(stats.todayCount, 0);
    });

    test('changing daily_goal does not strip locked XP from closed days', () async {
      var currentNow = DateTime(2026, 11, 25, 10, 0);
      final repo = await createInMemoryRepo(nowProvider: () => currentNow);
      addTearDown(repo.close);

      await repo.evaluateClosedDaysUpToYesterday();
      await repo.insertEpisode(intensity: 4, notes: null, tags: ['work']);
      await repo.insertEpisode(intensity: 5, notes: null, tags: ['work']);
      // Nov 25 closes with goal=3 and 2 episodes (+10 XP, met_goal=1)
      currentNow = DateTime(2026, 11, 26, 10, 0);
      await repo.evaluateClosedDaysUpToYesterday();
      expect((await repo.loadDashboardStats()).xp, 10);

      // Change daily_goal to 1 on Nov 26 -> must NOT penalize Nov 25
      await repo.updateDailyGoal(1);
      final statsAfterGoalChange = await repo.loadDashboardStats();
      expect(statsAfterGoalChange.xp, 10);
      expect(statsAfterGoalChange.currentStreak, 1);
    });

    test('editing or deleting an episode on a closed day updates only that day and recomputes streaks', () async {
      var currentNow = DateTime(2026, 11, 25, 10, 0);
      final repo = await createInMemoryRepo(nowProvider: () => currentNow);
      addTearDown(repo.close);

      await repo.updateDailyGoal(1);
      await repo.evaluateClosedDaysUpToYesterday();
      final ep1 = await repo.insertEpisode(intensity: 6, notes: 'First', tags: ['work']);
      final ep2 = await repo.insertEpisode(intensity: 7, notes: 'Second', tags: ['work']);

      // Close Nov 25 with 2 episodes (> goal 1 -> met_goal=0, xp=0, streak=0)
      currentNow = DateTime(2026, 11, 26, 10, 0);
      await repo.evaluateClosedDaysUpToYesterday();
      var stats = await repo.loadDashboardStats();
      expect(stats.xp, 0);
      expect(stats.currentStreak, 0);

      // Delete ep2 from closed day Nov 25 -> count becomes 1 <= goal_used(1) -> +10 XP, streak=1
      await repo.deleteEpisode(ep2.id);
      stats = await repo.loadDashboardStats();
      expect(stats.xp, 10);
      expect(stats.currentStreak, 1);

      // Edit ep1 intensity
      await repo.updateEpisode(ep1.copyWith(intensity: 3, notes: 'Edited'));
      final updated = (await repo.listEpisodes()).single;
      expect(updated.intensity, 3);
      expect(updated.notes, 'Edited');
    });

    test('scopes weekly and monthly charts strictly to current ISO week and current year', () async {
      var currentNow = DateTime(2026, 11, 29, 12, 0); // Sunday, week 2026-11-23..29
      final repo = await createInMemoryRepo(nowProvider: () => currentNow);
      addTearDown(repo.close);

      await repo.insertEpisode(intensity: 5, notes: null, tags: ['work']);
      var stats = await repo.loadDashboardStats();
      expect(stats.thisWeekCount, 1);
      expect(stats.isoWeekDailyCounts, [0, 0, 0, 0, 0, 0, 1]);

      // Advance to Monday Nov 30 (new ISO week) -> weekly counts reset to 0!
      currentNow = DateTime(2026, 11, 30, 8, 0);
      stats = await repo.loadDashboardStats();
      expect(stats.thisWeekCount, 0);
      expect(stats.isoWeekDailyCounts, [0, 0, 0, 0, 0, 0, 0]);
      expect(stats.thisMonthCount, 1); // Still November 2026

      // Advance to Jan 2, 2027 -> monthly & yearly counts for 2027 start at 0
      currentNow = DateTime(2027, 1, 2, 9, 0);
      stats = await repo.loadDashboardStats();
      expect(stats.thisMonthCount, 0);
      expect(stats.thisYearCount, 0);
      expect(stats.currentYearMonthlyCounts, List.filled(12, 0));
      expect(stats.yearlyTotals['2026'], 1);
    });
  });

  group('JSON backup export and transactional restore', () {
    test('rejects invalid backup JSON without altering existing database', () async {
      final repo = await createInMemoryRepo(nowProvider: () => DateTime(2026, 11, 29, 10, 0));
      addTearDown(repo.close);

      await repo.insertEpisode(intensity: 6, notes: 'Keep me', tags: ['family']);

      await expectLater(
        repo.restoreFromBackupJson(jsonEncode({'format_version': 999})),
        throwsFormatException,
      );

      final episodes = await repo.listEpisodes();
      expect(episodes, hasLength(1));
      expect(episodes.first.notes, 'Keep me');
    });

    test('replaces local tables atomically without re-enqueuing telemetry_outbox', () async {
      final repo = await createInMemoryRepo(nowProvider: () => DateTime(2026, 11, 29, 10, 0));
      addTearDown(repo.close);

      await repo.setSetting('telemetry_opt_in', 'true');
      await repo.setSetting('anonymous_cohort_id', 'device-cohort-uuid');

      await repo.insertEpisode(intensity: 8, notes: 'Before backup', tags: ['work']);
      await repo.saveGratitude('Grateful for health');
      await repo.insertZenSession(
        pattern: ZenBreathingPattern.deep478,
        durationSeconds: 57,
        completedCycles: 3,
      );

      final backupJson = await repo.exportBackupJson();

      // Mutate current state before restoring
      await repo.resetAll();
      expect(await repo.listEpisodes(), isEmpty);

      await repo.restoreFromBackupJson(backupJson);

      expect((await repo.listEpisodes()).single.notes, 'Before backup');
      expect((await repo.getGratitudeForDate('2026-11-29'))?.text, 'Grateful for health');
      expect((await repo.listZenSessions()).single.completedCycles, 3);
      expect(await repo.countPendingOutbox(), 0);
      expect(await repo.getSetting('anonymous_cohort_id'), 'device-cohort-uuid');
    });
  });
}
