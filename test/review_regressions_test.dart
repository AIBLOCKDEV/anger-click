import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:anger_click/main.dart';
import 'package:anger_click/screens/full_history_screen.dart';
import 'package:anger_click/services/anger_click_controller.dart';
import 'package:anger_click/services/coach_service.dart';
import 'package:anger_click/services/export_service.dart';
import 'package:anger_click/services/local_database_repository.dart';
import 'package:anger_click/services/telemetry_sync_service.dart';
import 'package:anger_click/utils/date_keys.dart';
import 'package:anger_click/widgets/ai_coach_modal.dart';
import 'package:anger_click/widgets/zen_modal.dart';

void main() {
  sqfliteFfiInit();

  test('Critical #1: Android res files and real iOS/image assets exist', () {
    expect(File('android/app/src/main/res/values/styles.xml').existsSync(), isTrue);
    expect(File('android/app/src/main/res/values-night/styles.xml').existsSync(), isTrue);
    expect(File('android/app/src/main/res/drawable/launch_background.xml').existsSync(), isTrue);
    expect(File('android/app/src/main/res/mipmap-hdpi/ic_launcher.png').existsSync(), isTrue);

    final catBytes = File('assets/images/cat.jpg').readAsBytesSync();
    expect(catBytes.length, greaterThan(1000));
    expect(catBytes[0], 0xFF);
    expect(catBytes[1], 0xD8);
    expect(
      File('ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png')
          .existsSync(),
      isTrue,
    );
  });

  test('Critical #2: requestCloudCohortDeletion clears pending episodes and preserves delete_cohort past 10 failures', () async {
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        singleInstance: false,
        onCreate: LocalDatabaseRepository.onCreateSchema,
      ),
    );
    final repo = LocalDatabaseRepository.withDatabase(
      db,
      nowProvider: () => DateTime(2026, 11, 29, 14, 0),
    );
    addTearDown(repo.close);

    final calledPaths = <String>[];
    var failNetwork = true;
    final client = MockClient((req) async {
      calledPaths.add(req.url.path);
      if (failNetwork) {
        return http.Response('offline', 503);
      }
      return http.Response('1', 200);
    });

    final telemetry = TelemetrySyncService(
      repository: repo,
      httpClient: client,
      supabaseUrl: 'https://example.supabase.co',
      supabaseAnonKey: 'anon-key',
      appPlatform: 'android',
      appVersion: '2.0.0',
    );

    await telemetry.setOptIn(true);
    final ep = await repo.insertEpisode(intensity: 7, notes: null, tags: ['work']);
    await telemetry.recordEpisodeIfOptedIn(
      episode: ep,
      dailyGoal: 3,
      currentStreak: 0,
      localeLang: 'en',
    );
    expect(await repo.countPendingOutbox(), 1);

    // Request deletion while offline (503) -> pending episode must be wiped so it is NEVER uploaded!
    await telemetry.requestCloudCohortDeletion();
    expect(calledPaths.any((p) => p.endsWith('/ingest_anonymous_events')), isFalse);

    // Retry 11 more times while still offline -> delete_cohort must NOT be dropped!
    for (var i = 0; i < 11; i++) {
      await telemetry.flushOutbox();
    }
    final remaining = await repo.listPendingOutbox();
    expect(remaining, hasLength(1));
    expect(remaining.first.eventType, 'delete_cohort');

    // Network comes back -> delete_cohort succeeds and drains
    failNetwork = false;
    await telemetry.flushOutbox();
    expect(await repo.countPendingOutbox(), 0);
  });

  test('Important #1 & #2: DateKeys.addDays avoids 24h drift and resetAll clears legacy_streak_baseline', () async {
    expect(DateKeys.toIsoDate(DateKeys.addDays(DateTime(2026, 3, 9), -1)), '2026-03-08');
    expect(DateKeys.toIsoDate(DateKeys.addDays(DateTime(2026, 11, 1), 1)), '2026-11-02');

    var currentNow = DateTime(2026, 11, 29, 10, 0);
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        singleInstance: false,
        onCreate: LocalDatabaseRepository.onCreateSchema,
      ),
    );
    final repo = LocalDatabaseRepository.withDatabase(db, nowProvider: () => currentNow);
    addTearDown(repo.close);

    SharedPreferences.setMockInitialValues({
      'rageData': jsonEncode({
        'onboardingComplete': true,
        'streaks': {'current': 12, 'longest': 12, 'lastUpdate': '28/11/2026'},
        'profile': {'level': 2, 'xp': 120},
        'history': [],
        'gratitude': [],
      }),
    });
    await repo.migrateFromSharedPreferencesIfNeeded(await SharedPreferences.getInstance());

    // Reset all local data
    await repo.resetAll();
    expect((await repo.loadDashboardStats()).currentStreak, 0);

    // Advance 1 day -> streak must start fresh at 1, NOT 13!
    currentNow = DateTime(2026, 11, 30, 10, 0);
    await repo.evaluateClosedDaysUpToYesterday();
    final statsAfter = await repo.loadDashboardStats();
    expect(statsAfter.currentStreak, 1);
    expect(statsAfter.longestStreak, 1);
  });

  test('Important #3: restoreFromBackupJson rejects invalid dates/timestamps and recomputes partial settings', () async {
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        singleInstance: false,
        onCreate: LocalDatabaseRepository.onCreateSchema,
      ),
    );
    final repo = LocalDatabaseRepository.withDatabase(
      db,
      nowProvider: () => DateTime(2026, 11, 29, 10, 0),
    );
    addTearDown(repo.close);

    await expectLater(
      repo.restoreFromBackupJson(jsonEncode({
        'format_version': 1,
        'episodes': [
          {
            'id': '1',
            'occurred_at_utc': 'not-a-timestamp',
            'local_date': '2026-11-29',
            'local_hour': 10,
            'day_of_week': 7,
            'utc_offset_minutes': 0,
            'intensity': 5,
            'tags': ['work'],
          }
        ],
        'gratitude_entries': [],
        'zen_sessions': [],
        'daily_evaluations': [],
        'user_settings': {},
      })),
      throwsFormatException,
    );

    // Valid backup with daily_evaluations but empty user_settings recomputes XP/streak
    await repo.restoreFromBackupJson(jsonEncode({
      'format_version': 1,
      'episodes': [],
      'gratitude_entries': [],
      'zen_sessions': [],
      'daily_evaluations': [
        {
          'local_date': '2026-11-28',
          'goal_used': 3,
          'episode_count': 0,
          'xp_awarded': 15,
          'met_goal': 1,
        }
      ],
      'user_settings': {},
    }));
    final stats = await repo.loadDashboardStats();
    expect(stats.xp, 15);
    expect(stats.currentStreak, 1);
  });

  testWidgets('Important #4 & #5: AiCoachModal fits 320px phone without overflow and FullHistory records Zen',
      timeout: const Timeout(Duration(seconds: 15)), (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        singleInstance: false,
        onCreate: LocalDatabaseRepository.onCreateSchema,
      ),
    );
    final repo = LocalDatabaseRepository.withDatabase(
      db,
      nowProvider: () => DateTime(2026, 11, 29, 15, 0),
    );
    final controller = AngerClickController(
      repository: repo,
      telemetrySync: TelemetrySyncService(
        repository: repo,
        httpClient: MockClient((_) async => http.Response('1', 200)),
        supabaseUrl: '',
        supabaseAnonKey: '',
      ),
      coachService: const LocalPatternCoachService(),
      exportService: ExportService(
        repository: repo,
        shareFileCallback: ({required String fileName, required String content, required String mimeType}) async => true,
        pickBackupFileCallback: () async => null,
      ),
      legacyPrefsProvider: () async => prefs,
    );
    await controller.initialize();
    await controller.completeOnboarding(telemetryOptIn: false);
    await controller.addEpisode(intensity: 9, notes: 'Too loud', tags: const ['work']);

    await tester.pumpWidget(AngerClickApp(controller: controller));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    await tester.tap(find.byTooltip('Full History'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    await tester.tap(find.descendant(
      of: find.byType(FullHistoryScreen),
      matching: find.byTooltip('Get Coach Advice'),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(AiCoachModal), findsOneWidget);

    // Launch Zen from Coach
    final zenBtn = find.byIcon(Icons.eco);
    await tester.ensureVisible(zenBtn);
    await tester.pump();
    await tester.tap(zenBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(ZenModal), findsOneWidget);

    // Run 19s (1 full 4-7-8 cycle) and close
    await tester.pump(const Duration(seconds: 19));
    await tester.tap(find.text('Close'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(controller.zenSessions, hasLength(1));

    await controller.disposeResources();
  });
}
