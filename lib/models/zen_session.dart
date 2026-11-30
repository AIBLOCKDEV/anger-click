import '../utils/date_keys.dart';

enum ZenBreathingPattern {
  box4444(code: 'box_4444', inhaleSec: 4, holdSec: 4, exhaleSec: 4, restHoldSec: 4),
  calm446(code: 'calm_446', inhaleSec: 4, holdSec: 4, exhaleSec: 6, restHoldSec: 0),
  deep478(code: 'deep_478', inhaleSec: 4, holdSec: 7, exhaleSec: 8, restHoldSec: 0);

  const ZenBreathingPattern({
    required this.code,
    required this.inhaleSec,
    required this.holdSec,
    required this.exhaleSec,
    required this.restHoldSec,
  });

  final String code;
  final int inhaleSec;
  final int holdSec;
  final int exhaleSec;
  final int restHoldSec;

  int get cycleSeconds => inhaleSec + holdSec + exhaleSec + restHoldSec;

  static ZenBreathingPattern fromCode(String code) {
    return ZenBreathingPattern.values.firstWhere(
      (p) => p.code == code,
      orElse: () => ZenBreathingPattern.calm446,
    );
  }
}

class ZenSession {
  final String id;
  final String startedAtUtc;
  final String localDate;
  final ZenBreathingPattern pattern;
  final int durationSeconds;
  final int completedCycles;
  final String? linkedEpisodeId;

  const ZenSession({
    required this.id,
    required this.startedAtUtc,
    required this.localDate,
    required this.pattern,
    required this.durationSeconds,
    required this.completedCycles,
    this.linkedEpisodeId,
  });

  Map<String, Object?> toDbMap() {
    return {
      'id': id,
      'started_at_utc': startedAtUtc,
      'local_date': localDate,
      'pattern_code': pattern.code,
      'duration_seconds': durationSeconds,
      'completed_cycles': completedCycles,
      'linked_episode_id': linkedEpisodeId,
    };
  }

  factory ZenSession.fromDbMap(Map<String, Object?> map) {
    return ZenSession(
      id: map['id'] as String,
      startedAtUtc: map['started_at_utc'] as String,
      localDate: map['local_date'] as String,
      pattern: ZenBreathingPattern.fromCode(map['pattern_code'] as String),
      durationSeconds: map['duration_seconds'] as int,
      completedCycles: map['completed_cycles'] as int,
      linkedEpisodeId: map['linked_episode_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'started_at_utc': startedAtUtc,
        'local_date': localDate,
        'pattern_code': pattern.code,
        'duration_seconds': durationSeconds,
        'completed_cycles': completedCycles,
        'linked_episode_id': linkedEpisodeId,
      };

  factory ZenSession.fromJson(Map<String, dynamic> json) {
    final startedAtUtc = json['started_at_utc'] as String;
    if (DateTime.tryParse(startedAtUtc) == null) {
      throw const FormatException('Invalid Zen started_at_utc');
    }
    final localDate = json['local_date'] as String;
    if (DateKeys.parseIsoDate(localDate) == null) {
      throw const FormatException('Invalid Zen local_date');
    }
    final duration = json['duration_seconds'] as int;
    final cycles = json['completed_cycles'] as int;
    if (duration < 0 || cycles < 0) {
      throw const FormatException('Invalid Zen session durations');
    }
    return ZenSession(
      id: json['id'] as String,
      startedAtUtc: startedAtUtc,
      localDate: localDate,
      pattern: ZenBreathingPattern.fromCode(json['pattern_code'] as String),
      durationSeconds: duration,
      completedCycles: cycles,
      linkedEpisodeId: json['linked_episode_id'] as String?,
    );
  }
}
