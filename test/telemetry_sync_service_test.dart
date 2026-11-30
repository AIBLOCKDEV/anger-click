import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:anger_click/models/zen_session.dart';
import 'package:anger_click/services/local_database_repository.dart';
import 'package:anger_click/services/telemetry_sync_service.dart';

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

  group('TelemetrySyncService privacy and outbox behavior', () {
    test('does not enqueue events when telemetry_opt_in is false', () async {
      final repo = await createInMemoryRepo(nowProvider: () => DateTime(2026, 11, 29, 10, 0));
      addTearDown(repo.close);

      final service = TelemetrySyncService(
        repository: repo,
        httpClient: MockClient((_) async => http.Response('1', 200)),
        supabaseUrl: 'https://example.supabase.co',
        supabaseAnonKey: 'anon-key',
        appPlatform: 'ios',
        appVersion: '2.0.0',
      );

      final ep = await repo.insertEpisode(
        intensity: 8,
        notes: 'Private note with real name John',
        tags: ['work', 'My Custom Trigger'],
      );
      await service.recordEpisodeIfOptedIn(
        episode: ep,
        dailyGoal: 3,
        currentStreak: 2,
        localeLang: 'en',
      );

      expect(await repo.countPendingOutbox(), 0);
    });

    test('enqueues PII-free payloads with monotonic client_seq and maps custom triggers to custom', () async {
      var currentNow = DateTime(2026, 11, 29, 10, 0);
      final repo = await createInMemoryRepo(nowProvider: () => currentNow);
      addTearDown(repo.close);

      final service = TelemetrySyncService(
        repository: repo,
        httpClient: MockClient((_) async => http.Response('2', 200)),
        supabaseUrl: '',
        supabaseAnonKey: '',
        appPlatform: 'android',
        appVersion: '2.0.0',
      );

      await service.setOptIn(true);

      final ep = await repo.insertEpisode(
        intensity: 9,
        notes: 'Secret diary text Juan Perez',
        tags: ['Work', 'Boss shouted at me'],
      );
      await service.recordEpisodeIfOptedIn(
        episode: ep,
        dailyGoal: 3,
        currentStreak: 4,
        localeLang: 'es',
      );

      currentNow = currentNow.add(const Duration(minutes: 15));
      final zen = await repo.insertZenSession(
        pattern: ZenBreathingPattern.deep478,
        durationSeconds: 57,
        completedCycles: 3,
        linkedEpisodeId: ep.id,
      );
      await service.recordZenSessionIfOptedIn(
        session: zen,
        dailyGoal: 3,
        currentStreak: 4,
        localeLang: 'es',
      );

      final outbox = await repo.listPendingOutbox();
      expect(outbox, hasLength(2));

      final firstPayload = jsonDecode(outbox[0].payloadJson) as Map<String, dynamic>;
      expect(firstPayload['client_seq'], 1);
      expect(firstPayload['event_type'], 'episode');
      expect(firstPayload['trigger_codes'], ['work', 'custom']);
      expect(firstPayload['has_note'], isTrue);
      expect(firstPayload.containsKey('notes'), isFalse);
      expect(firstPayload.containsKey('occurred_at_utc'), isFalse);
      expect(firstPayload.containsKey('local_date'), isFalse);
      expect(outbox[0].payloadJson.contains('Juan Perez'), isFalse);
      expect(outbox[0].payloadJson.contains('Boss shouted'), isFalse);

      final secondPayload = jsonDecode(outbox[1].payloadJson) as Map<String, dynamic>;
      expect(secondPayload['client_seq'], 2);
      expect(secondPayload['event_type'], 'zen_session');
      expect(secondPayload['minutes_since_prev_event'], 15);
      expect(secondPayload['zen_pattern'], 'deep_478');
      expect(secondPayload['zen_completed_cycles'], 3);
    });

    test('flushes outbox in order to Supabase RPC and retains on server failure', () async {
      final repo = await createInMemoryRepo(nowProvider: () => DateTime(2026, 11, 29, 12, 0));
      addTearDown(repo.close);

      var failFirstCall = true;
      final sentBodies = <Map<String, dynamic>>[];

      final mockClient = MockClient((request) async {
        expect(request.url.toString(), 'https://example.supabase.co/rest/v1/rpc/ingest_anonymous_events');
        expect(request.headers['apikey'], 'anon-key');
        sentBodies.add(jsonDecode(request.body) as Map<String, dynamic>);
        if (failFirstCall) {
          failFirstCall = false;
          return http.Response('Server busy', 503);
        }
        return http.Response('1', 200);
      });

      final service = TelemetrySyncService(
        repository: repo,
        httpClient: mockClient,
        supabaseUrl: 'https://example.supabase.co',
        supabaseAnonKey: 'anon-key',
        appPlatform: 'ios',
        appVersion: '2.0.0',
      );

      await service.setOptIn(true);
      final ep = await repo.insertEpisode(intensity: 6, notes: null, tags: ['traffic']);
      await service.recordEpisodeIfOptedIn(
        episode: ep,
        dailyGoal: 3,
        currentStreak: 1,
        localeLang: 'en',
      );

      // First flush fails (503) -> stays in outbox with attempts = 1
      await service.flushOutbox();
      final pendingAfterFail = await repo.listPendingOutbox();
      expect(pendingAfterFail, hasLength(1));
      expect(pendingAfterFail.first.attempts, 1);

      // Second flush succeeds (200) -> outbox emptied
      await service.flushOutbox();
      expect(await repo.countPendingOutbox(), 0);
      expect(sentBodies, hasLength(2));
    });

    test('opt-out with deleteCloudData clears local events, rotates cohort ID, and calls delete_cohort_events RPC', () async {
      final repo = await createInMemoryRepo(nowProvider: () => DateTime(2026, 11, 29, 12, 0));
      addTearDown(repo.close);

      String? deletedCohortArg;
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/delete_cohort_events')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          deletedCohortArg = body['p_cohort_id'] as String?;
          return http.Response('3', 200);
        }
        return http.Response('0', 200);
      });

      final service = TelemetrySyncService(
        repository: repo,
        httpClient: mockClient,
        supabaseUrl: 'https://example.supabase.co',
        supabaseAnonKey: 'anon-key',
        appPlatform: 'android',
        appVersion: '2.0.0',
      );

      await service.setOptIn(true);
      final oldCohortId = await repo.getSetting('anonymous_cohort_id');
      expect(oldCohortId, isNotNull);

      final ep = await repo.insertEpisode(intensity: 7, notes: null, tags: ['money']);
      await service.recordEpisodeIfOptedIn(
        episode: ep,
        dailyGoal: 3,
        currentStreak: 0,
        localeLang: 'es',
      );
      expect(await repo.countPendingOutbox(), 1);

      await service.setOptIn(false, deleteCloudData: true);

      expect(deletedCohortArg, oldCohortId);
      expect(await repo.countPendingOutbox(), 0);
      expect(await repo.getSetting('telemetry_opt_in'), 'false');
      expect(await repo.getSetting('anonymous_cohort_id'), isNot(equals(oldCohortId)));
    });
  });
}
