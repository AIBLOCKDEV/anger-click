import 'dart:convert';
import '../utils/date_keys.dart';

/// Canonical trigger codes and strict PII sanitization mapping for telemetry.
class TriggerCatalog {
  const TriggerCatalog._();

  static const List<String> canonicalCodes = [
    'work',
    'family',
    'traffic',
    'money',
    'health',
    'sleep',
    'social',
    'other',
  ];

  static const Set<String> telemetryWhitelist = {
    'work',
    'family',
    'traffic',
    'money',
    'health',
    'sleep',
    'social',
    'other',
    'custom',
  };

  static String normalizeTag(String raw) {
    final trimmed = raw.trim();
    final lower = trimmed.toLowerCase();
    if (canonicalCodes.contains(lower)) {
      return lower;
    }
    return trimmed;
  }

  static List<String> normalizeTags(Iterable<String> rawTags) {
    final seen = <String>{};
    final result = <String>[];
    for (final tag in rawTags) {
      final normalized = normalizeTag(tag);
      if (normalized.isNotEmpty && seen.add(normalized)) {
        result.add(normalized);
      }
    }
    return result;
  }

  /// Maps any user-defined custom trigger to `'custom'` so free text never leaves device.
  static String toTelemetryCode(String tag) {
    final lower = tag.trim().toLowerCase();
    if (canonicalCodes.contains(lower)) {
      return lower;
    }
    return 'custom';
  }

  static List<String> toTelemetryCodes(Iterable<String> tags) {
    final seen = <String>{};
    final codes = <String>[];
    for (final tag in tags) {
      final code = toTelemetryCode(tag);
      if (telemetryWhitelist.contains(code) && seen.add(code)) {
        codes.add(code);
      }
    }
    return codes;
  }
}

class RageEpisode {
  final String id;
  final String occurredAtUtc;
  final String localDate;
  final int localHour;
  final int dayOfWeek;
  final int utcOffsetMinutes;
  final int intensity;
  final String? notes;
  final List<String> tags;

  const RageEpisode({
    required this.id,
    required this.occurredAtUtc,
    required this.localDate,
    required this.localHour,
    required this.dayOfWeek,
    required this.utcOffsetMinutes,
    required this.intensity,
    this.notes,
    this.tags = const [],
  });

  RageEpisode copyWith({
    String? id,
    String? occurredAtUtc,
    String? localDate,
    int? localHour,
    int? dayOfWeek,
    int? utcOffsetMinutes,
    int? intensity,
    String? notes,
    bool clearNotes = false,
    List<String>? tags,
  }) {
    return RageEpisode(
      id: id ?? this.id,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      localDate: localDate ?? this.localDate,
      localHour: localHour ?? this.localHour,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
      intensity: intensity ?? this.intensity,
      notes: clearNotes ? null : (notes ?? this.notes),
      tags: tags ?? this.tags,
    );
  }

  Map<String, Object?> toDbMap() {
    return {
      'id': id,
      'occurred_at_utc': occurredAtUtc,
      'local_date': localDate,
      'local_hour': localHour,
      'day_of_week': dayOfWeek,
      'utc_offset_minutes': utcOffsetMinutes,
      'intensity': intensity,
      'notes': notes,
      'tags_json': jsonEncode(tags),
    };
  }

  factory RageEpisode.fromDbMap(Map<String, Object?> map) {
    final rawTags = map['tags_json'] as String? ?? '[]';
    final decodedTags = (jsonDecode(rawTags) as List).cast<String>();
    return RageEpisode(
      id: map['id'] as String,
      occurredAtUtc: map['occurred_at_utc'] as String,
      localDate: map['local_date'] as String,
      localHour: map['local_hour'] as int,
      dayOfWeek: map['day_of_week'] as int,
      utcOffsetMinutes: map['utc_offset_minutes'] as int,
      intensity: map['intensity'] as int,
      notes: map['notes'] as String?,
      tags: List.unmodifiable(decodedTags),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'occurred_at_utc': occurredAtUtc,
      'local_date': localDate,
      'local_hour': localHour,
      'day_of_week': dayOfWeek,
      'utc_offset_minutes': utcOffsetMinutes,
      'intensity': intensity,
      'notes': notes,
      'tags': tags,
    };
  }

  factory RageEpisode.fromJson(Map<String, dynamic> json) {
    final occurredAtUtc = json['occurred_at_utc'] as String;
    if (DateTime.tryParse(occurredAtUtc) == null) {
      throw const FormatException('Invalid occurred_at_utc timestamp');
    }
    final localDate = json['local_date'] as String;
    if (DateKeys.parseIsoDate(localDate) == null) {
      throw const FormatException('Invalid local_date');
    }
    final intensity = json['intensity'] as int;
    if (intensity < 1 || intensity > 10) {
      throw const FormatException('Episode intensity out of range (1..10)');
    }
    final localHour = json['local_hour'] as int;
    if (localHour < 0 || localHour > 23) {
      throw const FormatException('Episode local_hour out of range');
    }
    final dayOfWeek = json['day_of_week'] as int;
    if (dayOfWeek < 1 || dayOfWeek > 7) {
      throw const FormatException('Episode day_of_week out of range');
    }
    final rawTags = json['tags'];
    final tags = rawTags == null
        ? const <String>[]
        : (rawTags as List)
            .map((e) => e is String ? e : throw const FormatException('Invalid tag'))
            .toList();
    return RageEpisode(
      id: json['id'] as String,
      occurredAtUtc: occurredAtUtc,
      localDate: localDate,
      localHour: localHour,
      dayOfWeek: dayOfWeek,
      utcOffsetMinutes: json['utc_offset_minutes'] as int,
      intensity: intensity,
      notes: json['notes'] as String?,
      tags: List.unmodifiable(tags),
    );
  }
}
