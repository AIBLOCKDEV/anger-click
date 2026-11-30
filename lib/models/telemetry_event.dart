class AnonymousTelemetryEvent {
  final String clientEventId;
  final String cohortId;
  final int clientSeq;
  final String eventType; // 'episode' | 'zen_session'
  final int schemaVersion;
  final int occurredLocalHour;
  final int dayOfWeek;
  final int utcOffsetMinutes;
  final int? minutesSincePrevEvent;
  final int? minutesSincePrevEpisode;
  final int? intensity;
  final List<String> triggerCodes;
  final bool? hasNote;
  final String? zenPattern;
  final int? zenDurationSeconds;
  final int? zenCompletedCycles;
  final int dailyGoalSnapshot;
  final int streakSnapshot;
  final String appPlatform;
  final String appVersion;
  final String localeLang;

  const AnonymousTelemetryEvent({
    required this.clientEventId,
    required this.cohortId,
    required this.clientSeq,
    required this.eventType,
    this.schemaVersion = 1,
    required this.occurredLocalHour,
    required this.dayOfWeek,
    required this.utcOffsetMinutes,
    this.minutesSincePrevEvent,
    this.minutesSincePrevEpisode,
    this.intensity,
    this.triggerCodes = const [],
    this.hasNote,
    this.zenPattern,
    this.zenDurationSeconds,
    this.zenCompletedCycles,
    required this.dailyGoalSnapshot,
    required this.streakSnapshot,
    required this.appPlatform,
    required this.appVersion,
    required this.localeLang,
  });

  Map<String, dynamic> toJson() {
    return {
      'client_event_id': clientEventId,
      'cohort_id': cohortId,
      'client_seq': clientSeq,
      'event_type': eventType,
      'schema_version': schemaVersion,
      'occurred_local_hour': occurredLocalHour,
      'day_of_week': dayOfWeek,
      'utc_offset_minutes': utcOffsetMinutes,
      'minutes_since_prev_event': minutesSincePrevEvent,
      'minutes_since_prev_episode': minutesSincePrevEpisode,
      'intensity': intensity,
      'trigger_codes': triggerCodes,
      'has_note': hasNote,
      'zen_pattern': zenPattern,
      'zen_duration_seconds': zenDurationSeconds,
      'zen_completed_cycles': zenCompletedCycles,
      'daily_goal_snapshot': dailyGoalSnapshot,
      'streak_snapshot': streakSnapshot,
      'app_platform': appPlatform,
      'app_version': appVersion,
      'locale_lang': localeLang,
    };
  }
}
