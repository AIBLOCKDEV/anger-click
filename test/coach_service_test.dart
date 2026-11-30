import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:anger_click/models/coach_models.dart';
import 'package:anger_click/models/rage_episode.dart';
import 'package:anger_click/models/zen_session.dart';
import 'package:anger_click/services/coach_service.dart';
import 'package:anger_click/services/export_service.dart';
import 'package:anger_click/services/local_database_repository.dart';

void main() {
  sqfliteFfiInit();

  group('LocalPatternCoachService (\$0 on-device engine)', () {
    const coach = LocalPatternCoachService();

    RageEpisode makeEp({
      required String id,
      required int intensity,
      required int hour,
      required String date,
      List<String> tags = const ['work'],
    }) {
      return RageEpisode(
        id: id,
        occurredAtUtc: '${date}T${hour.toString().padLeft(2, '0')}:00:00.000Z',
        localDate: date,
        localHour: hour,
        dayOfWeek: 1,
        utcOffsetMinutes: 0,
        intensity: intensity,
        tags: tags,
      );
    }

    test('recommends 4-7-8 breathing and identifies trigger/peak hour for high intensity in es and en', () async {
      final target = makeEp(id: 'ep-7', intensity: 9, hour: 18, date: '2026-11-29', tags: ['work']);
      final history = [
        target,
        makeEp(id: 'ep-6', intensity: 7, hour: 17, date: '2026-11-28', tags: ['work']),
        makeEp(id: 'ep-5', intensity: 8, hour: 18, date: '2026-11-27', tags: ['work']),
        makeEp(id: 'ep-4', intensity: 5, hour: 19, date: '2026-11-26', tags: ['traffic']),
      ];

      final context = CoachContext(
        recentEpisodes: history,
        recentZenSessions: const [],
        dailyGoal: 3,
        totalEpisodes: history.length,
        lastInsightEpisodeCount: 0,
      );

      final adviceEs = await coach.adviseForEpisode(target, context, languageCode: 'es');
      expect(adviceEs.recommendedZenPattern, ZenBreathingPattern.deep478);
      expect(adviceEs.patternObservation.toLowerCase(), contains('trabajo'));
      expect(adviceEs.patternObservation, contains('17:00'));

      final adviceEn = await coach.adviseForEpisode(target, context, languageCode: 'en');
      expect(adviceEn.recommendedZenPattern, ZenBreathingPattern.deep478);
      expect(adviceEn.patternObservation, contains('Work'));
      expect(adviceEn.headline, isNotEmpty);
      expect(adviceEn.immediateAction, isNotEmpty);
    });

    test('returns periodic insight only once 7+ new episodes accumulate', () async {
      final episodes = List.generate(
        7,
        (i) => makeEp(
          id: 'ep-$i',
          intensity: i < 4 ? 8 : 4,
          hour: 18,
          date: '2026-11-${(20 + i).toString().padLeft(2, '0')}',
          tags: i.isEven ? ['traffic'] : ['work'],
        ),
      );

      final notEnough = await coach.buildPeriodicInsight(
        CoachContext(
          recentEpisodes: episodes.take(6).toList(),
          recentZenSessions: const [],
          dailyGoal: 3,
          totalEpisodes: 6,
          lastInsightEpisodeCount: 0,
        ),
        languageCode: 'en',
      );
      expect(notEnough, isNull);

      final ready = await coach.buildPeriodicInsight(
        CoachContext(
          recentEpisodes: episodes,
          recentZenSessions: const [
            ZenSession(
              id: 'z-1',
              startedAtUtc: '2026-11-26T18:10:00.000Z',
              localDate: '2026-11-26',
              pattern: ZenBreathingPattern.deep478,
              durationSeconds: 57,
              completedCycles: 3,
            ),
          ],
          dailyGoal: 3,
          totalEpisodes: 7,
          lastInsightEpisodeCount: 0,
        ),
        languageCode: 'es',
      );
      expect(ready, isNotNull);
      expect(ready!.topTriggerCode, 'traffic');
      expect(ready.peakWindowLabel, contains('18:00'));
    });
  });

  group('ExportService CSV and JSON backup', () {
    test('exports CSV and JSON backup through injected file handler', () async {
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
        nowProvider: () => DateTime(2026, 11, 29, 15, 0),
      );
      addTearDown(repo.close);

      await repo.insertEpisode(intensity: 6, notes: 'Loud meeting', tags: ['work']);

      String? capturedFilename;
      String? capturedContent;
      final exporter = ExportService(
        repository: repo,
        shareFileCallback: ({
          required String fileName,
          required String content,
          required String mimeType,
        }) async {
          capturedFilename = fileName;
          capturedContent = content;
          return true;
        },
        pickBackupFileCallback: () async => null,
      );

      final csvOk = await exporter.exportEpisodesCsv();
      expect(csvOk, isTrue);
      expect(capturedFilename, endsWith('.csv'));
      expect(capturedContent, contains('Loud meeting'));

      final jsonOk = await exporter.exportBackupJson();
      expect(jsonOk, isTrue);
      expect(capturedFilename, endsWith('.json'));
      final parsed = jsonDecode(capturedContent!) as Map<String, dynamic>;
      expect(parsed['format_version'], 1);
      expect((parsed['episodes'] as List), hasLength(1));
    });
  });
}
