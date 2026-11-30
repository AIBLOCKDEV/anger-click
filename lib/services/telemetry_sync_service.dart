import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/rage_episode.dart';
import '../models/telemetry_event.dart';
import '../models/zen_session.dart';
import '../utils/uuid_v4.dart';
import 'local_database_repository.dart';

class TelemetrySyncService {
  TelemetrySyncService({
    required LocalDatabaseRepository repository,
    http.Client? httpClient,
    String? supabaseUrl,
    String? supabaseAnonKey,
    String? appPlatform,
    this.appVersion = '2.0.0',
  })  : _repository = repository,
        _httpClient = httpClient ?? http.Client(),
        _supabaseUrl = (supabaseUrl ??
                const String.fromEnvironment('SUPABASE_URL'))
            .trim()
            .replaceAll(RegExp(r'/+$'), ''),
        _supabaseAnonKey = (supabaseAnonKey ??
                const String.fromEnvironment('SUPABASE_ANON_KEY'))
            .trim(),
        _appPlatform = appPlatform ?? _detectPlatform();

  final LocalDatabaseRepository _repository;
  final http.Client _httpClient;
  final String _supabaseUrl;
  final String _supabaseAnonKey;
  final String _appPlatform;
  final String appVersion;
  Future<void>? _activeFlush;

  bool get isConfigured =>
      _supabaseUrl.isNotEmpty && _supabaseAnonKey.isNotEmpty;

  static String _detectPlatform() {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      TargetPlatform.macOS => 'macos',
      _ => 'other',
    };
  }

  Future<bool> isOptedIn() async {
    return (await _repository.getSetting('telemetry_opt_in')) == 'true';
  }

  Future<String> _ensureCohortId() async {
    final existing = await _repository.getSetting('anonymous_cohort_id');
    if (existing != null && existing.isNotEmpty) return existing;
    final generated = generateUuidV4();
    await _repository.setSetting('anonymous_cohort_id', generated);
    return generated;
  }

  Future<String> rotateCohortId() async {
    final fresh = generateUuidV4();
    await _repository.setSetting('anonymous_cohort_id', fresh);
    await _repository.setSetting('telemetry_seq', '0');
    await _repository.setSetting('last_telemetry_event_utc', '');
    await _repository.setSetting('last_telemetry_episode_utc', '');
    return fresh;
  }

  Future<void> setOptIn(bool enabled, {bool deleteCloudData = false}) async {
    await _repository.setSetting('telemetry_opt_in', enabled ? 'true' : 'false');
    await _repository.setSetting('telemetry_prompted', 'true');

    if (enabled) {
      await _ensureCohortId();
      return;
    }

    await _repository.clearPendingTelemetryEvents();
    if (deleteCloudData) {
      await requestCloudCohortDeletion();
    }
  }

  Future<void> requestCloudCohortDeletion() async {
    await _repository.clearPendingTelemetryEvents();
    final cohortId = await _repository.getSetting('anonymous_cohort_id');
    if (cohortId != null && cohortId.isNotEmpty) {
      await _repository.enqueueOutbox(
        clientEventId: generateUuidV4(),
        eventType: 'delete_cohort',
        payload: {'p_cohort_id': cohortId},
      );
      await rotateCohortId();
      await flushOutbox();
    }
  }

  Future<int> _nextSeq() async {
    final raw = await _repository.getSetting('telemetry_seq');
    final next = (int.tryParse(raw ?? '0') ?? 0) + 1;
    await _repository.setSetting('telemetry_seq', next.toString());
    return next;
  }

  Future<int?> _minutesSinceSetting(String settingKey, DateTime currentUtc) async {
    final raw = await _repository.getSetting(settingKey);
    if (raw == null || raw.isEmpty) return null;
    final prev = DateTime.tryParse(raw);
    if (prev == null) return null;
    return max(0, currentUtc.difference(prev).inMinutes);
  }

  String _normalizeLocale(String localeLang) {
    final code = localeLang.trim().toLowerCase();
    if (code == 'es' || code == 'en') return code;
    return 'other';
  }

  Future<void> recordEpisodeIfOptedIn({
    required RageEpisode episode,
    required int dailyGoal,
    required int currentStreak,
    required String localeLang,
  }) async {
    if (!await isOptedIn()) return;

    final cohortId = await _ensureCohortId();
    final seq = await _nextSeq();
    final eventUtc = DateTime.parse(episode.occurredAtUtc).toUtc();

    final minSincePrevEvent =
        await _minutesSinceSetting('last_telemetry_event_utc', eventUtc);
    final minSincePrevEpisode =
        await _minutesSinceSetting('last_telemetry_episode_utc', eventUtc);

    await _repository.setSetting(
      'last_telemetry_event_utc',
      eventUtc.toIso8601String(),
    );
    await _repository.setSetting(
      'last_telemetry_episode_utc',
      eventUtc.toIso8601String(),
    );

    final event = AnonymousTelemetryEvent(
      clientEventId: generateUuidV4(),
      cohortId: cohortId,
      clientSeq: seq,
      eventType: 'episode',
      occurredLocalHour: episode.localHour,
      dayOfWeek: episode.dayOfWeek,
      utcOffsetMinutes: episode.utcOffsetMinutes,
      minutesSincePrevEvent: minSincePrevEvent,
      minutesSincePrevEpisode: minSincePrevEpisode,
      intensity: episode.intensity,
      triggerCodes: TriggerCatalog.toTelemetryCodes(episode.tags),
      hasNote: episode.notes != null && episode.notes!.trim().isNotEmpty,
      dailyGoalSnapshot: dailyGoal,
      streakSnapshot: currentStreak,
      appPlatform: _appPlatform,
      appVersion: appVersion,
      localeLang: _normalizeLocale(localeLang),
    );

    await _repository.enqueueOutbox(
      clientEventId: event.clientEventId,
      eventType: 'episode',
      payload: event.toJson(),
    );
  }

  Future<void> recordZenSessionIfOptedIn({
    required ZenSession session,
    required int dailyGoal,
    required int currentStreak,
    required String localeLang,
  }) async {
    if (!await isOptedIn()) return;

    final cohortId = await _ensureCohortId();
    final seq = await _nextSeq();
    final startedUtc = DateTime.parse(session.startedAtUtc).toUtc();
    final local = startedUtc.toLocal();

    final minSincePrevEvent =
        await _minutesSinceSetting('last_telemetry_event_utc', startedUtc);
    await _repository.setSetting(
      'last_telemetry_event_utc',
      startedUtc.toIso8601String(),
    );

    final event = AnonymousTelemetryEvent(
      clientEventId: generateUuidV4(),
      cohortId: cohortId,
      clientSeq: seq,
      eventType: 'zen_session',
      occurredLocalHour: local.hour,
      dayOfWeek: local.weekday,
      utcOffsetMinutes: local.timeZoneOffset.inMinutes,
      minutesSincePrevEvent: minSincePrevEvent,
      zenPattern: session.pattern.code,
      zenDurationSeconds: session.durationSeconds,
      zenCompletedCycles: session.completedCycles,
      dailyGoalSnapshot: dailyGoal,
      streakSnapshot: currentStreak,
      appPlatform: _appPlatform,
      appVersion: appVersion,
      localeLang: _normalizeLocale(localeLang),
    );

    await _repository.enqueueOutbox(
      clientEventId: event.clientEventId,
      eventType: 'zen_session',
      payload: event.toJson(),
    );
  }

  Future<void> flushOutbox() {
    if (_activeFlush != null) return _activeFlush!;
    final future = _runFlushLoop().whenComplete(() {
      _activeFlush = null;
    });
    _activeFlush = future;
    return future;
  }

  Future<void> _runFlushLoop() async {
    if (!isConfigured) return;

    for (var batch = 0; batch < 5; batch++) {
      final pending = await _repository.listPendingOutbox(limit: 50);
      if (pending.isEmpty) return;

      final deletions =
          pending.where((e) => e.eventType == 'delete_cohort').toList();
      final events =
          pending.where((e) => e.eventType != 'delete_cohort').toList();

      var anyFailure = false;

      for (final del in deletions) {
        try {
          final response = await _httpClient.post(
            Uri.parse('$_supabaseUrl/rest/v1/rpc/delete_cohort_events'),
            headers: _headers(),
            body: del.payloadJson,
          );
          if (response.statusCode >= 200 && response.statusCode < 300) {
            await _repository.deleteOutboxItems([del.clientEventId]);
          } else {
            anyFailure = true;
            await _repository.markOutboxAttemptFailed(
              [del.clientEventId],
              'HTTP ${response.statusCode}',
            );
          }
        } catch (e) {
          anyFailure = true;
          await _repository.markOutboxAttemptFailed(
            [del.clientEventId],
            e.toString(),
          );
        }
      }

      if (events.isNotEmpty) {
        final payloads = events
            .map((row) => jsonDecode(row.payloadJson) as Map<String, dynamic>)
            .toList()
          ..sort(
            (a, b) => (a['client_seq'] as int).compareTo(b['client_seq'] as int),
          );
        final ids = events.map((e) => e.clientEventId).toList();

        try {
          final response = await _httpClient.post(
            Uri.parse('$_supabaseUrl/rest/v1/rpc/ingest_anonymous_events'),
            headers: _headers(),
            body: jsonEncode({'p_events': payloads}),
          );
          if (response.statusCode >= 200 && response.statusCode < 300) {
            await _repository.deleteOutboxItems(ids);
          } else {
            anyFailure = true;
            await _repository.markOutboxAttemptFailed(
              ids,
              'HTTP ${response.statusCode}',
            );
          }
        } catch (e) {
          anyFailure = true;
          await _repository.markOutboxAttemptFailed(ids, e.toString());
        }
      }

      if (anyFailure || pending.length < 50) {
        return;
      }
    }
  }

  Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'apikey': _supabaseAnonKey,
      'Authorization': 'Bearer $_supabaseAnonKey',
    };
  }
}
