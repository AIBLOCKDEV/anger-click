import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:anger_click/models/zen_session.dart';
import 'package:anger_click/services/anger_click_controller.dart';
import 'package:anger_click/services/coach_service.dart';
import 'package:anger_click/services/export_service.dart';
import 'package:anger_click/services/local_database_repository.dart';
import 'package:anger_click/services/telemetry_sync_service.dart';

void main() {
  sqfliteFfiInit();

  Future<AngerClickController> createController({
    DateTime Function()? nowProvider,
    Map<String, Object> legacyPrefs = const {},
    http.Client? httpClient,
  }) async {
    SharedPreferences.setMockInitialValues(legacyPrefs);
    final prefs = await SharedPreferences.getInstance();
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
      nowProvider: nowProvider ?? () => DateTime(2026, 11, 29, 14, 0),
    );
    final telemetry = TelemetrySyncService(
      repository: repo,
      httpClient: httpClient ?? MockClient((_) async => http.Response('1', 200)),
      supabaseUrl: 'https://example.supabase.co',
      supabaseAnonKey: 'anon-key',
      appPlatform: 'ios',
      appVersion: '2.0.0',
    );
    const coach = LocalPatternCoachService();
    final exporter = ExportService(
      repository: repo,
      shareFileCallback: ({
        required String fileName,
        required String content,
        required String mimeType,
      }) async =>
          true,
      pickBackupFileCallback: () async => null,
    );
    return AngerClickController(
      repository: repo,
      telemetrySync: telemetry,
      coachService: coach,
      exportService: exporter,
      legacyPrefsProvider: () async => prefs,
    );
  }

  group('AngerClickController initialization and prompts', () {
    test('fresh user sees onboarding and upgraded legacy user sees upgrade telemetry prompt', () async {
      final fresh = await createController();
      addTearDown(fresh.disposeResources);
      await fresh.initialize();
      expect(fresh.shouldShowOnboarding, isTrue);
      expect(fresh.shouldShowUpgradeTelemetryPrompt, isFalse);

      await fresh.completeOnboarding(telemetryOptIn: true);
      expect(fresh.shouldShowOnboarding, isFalse);
      expect(fresh.prefs.telemetryOptIn, isTrue);
      expect(fresh.prefs.telemetryPrompted, isTrue);

      final upgraded = await createController(
        legacyPrefs: {
          'rageData': jsonEncode({
            'onboardingComplete': true,
            'goals': {'daily': 3},
            'history': [],
            'gratitude': [],
          }),
        },
      );
      addTearDown(upgraded.disposeResources);
      await upgraded.initialize();
      expect(upgraded.shouldShowOnboarding, isFalse);
      expect(upgraded.shouldShowUpgradeTelemetryPrompt, isTrue);

      await upgraded.acknowledgeTelemetryPrompt(optIn: false);
      expect(upgraded.shouldShowUpgradeTelemetryPrompt, isFalse);
      expect(upgraded.prefs.telemetryOptIn, isFalse);
    });
  });

  group('AngerClickController episodes, cooldown, insights, gratitude, and reset', () {
    test('tracks protective cooldown, periodic insight at 7 episodes, gratitude edits, and reset', () async {
      var notifyCount = 0;
      final controller = await createController();
      addTearDown(controller.disposeResources);
      controller.addListener(() => notifyCount++);

      await controller.initialize();
      await controller.completeOnboarding(telemetryOptIn: true);

      // Default goal = 3 -> cooldown triggers at 3 + 4 = 7 episodes today
      for (var i = 0; i < 6; i++) {
        await controller.addEpisode(intensity: 6, notes: 'Note $i', tags: ['work']);
      }
      expect(controller.isProtectiveCooldownActive, isFalse);
      expect(controller.activeInsight, isNull);

      final seventh = await controller.addEpisode(
        intensity: 8,
        notes: 'Seventh',
        tags: ['work'],
      );
      expect(controller.stats.todayCount, 7);
      expect(controller.isProtectiveCooldownActive, isTrue);
      expect(controller.activeInsight, isNotNull);

      await controller.dismissPeriodicInsight();
      expect(controller.activeInsight, isNull);

      await controller.updateEpisode(seventh.copyWith(intensity: 4));
      expect(controller.allEpisodes.first.intensity, 4);

      await controller.deleteEpisode(seventh.id);
      expect(controller.stats.todayCount, 6);
      expect(controller.isProtectiveCooldownActive, isFalse);

      await controller.saveTodayGratitude('Calm evening');
      expect(controller.todayGratitude?.text, 'Calm evening');
      await controller.saveTodayGratitude('Calm evening & walk');
      expect(controller.todayGratitude?.text, 'Calm evening & walk');

      await controller.recordZenSession(
        pattern: ZenBreathingPattern.deep478,
        durationSeconds: 38,
        completedCycles: 2,
      );

      await controller.updateDailyGoal(5);
      await controller.addCustomTrigger('Meetings');
      await controller.setLocaleOverride('es');
      await controller.setThemeMode(ThemeMode.dark);
      expect(controller.prefs.dailyGoal, 5);
      expect(controller.prefs.customTriggers, contains('Meetings'));
      expect(controller.prefs.localeOverride, 'es');
      expect(controller.prefs.themeMode, ThemeMode.dark);

      final prevCohort = controller.prefs.anonymousCohortId;
      await controller.rotateTelemetryCohortId();
      expect(controller.prefs.anonymousCohortId, isNot(equals(prevCohort)));

      await controller.resetAll(deleteCloudData: false);
      expect(controller.stats.todayCount, 0);
      expect(controller.allEpisodes, isEmpty);
      expect(controller.todayGratitude, isNull);
      expect(notifyCount, greaterThan(5));
    });
  });
}
