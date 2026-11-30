import '../utils/date_keys.dart';

class GratitudeEntry {
  final String id;
  final String localDate;
  final String text;
  final String updatedAtUtc;

  const GratitudeEntry({
    required this.id,
    required this.localDate,
    required this.text,
    required this.updatedAtUtc,
  });

  Map<String, Object?> toDbMap() {
    return {
      'id': id,
      'local_date': localDate,
      'text': text,
      'updated_at_utc': updatedAtUtc,
    };
  }

  factory GratitudeEntry.fromDbMap(Map<String, Object?> map) {
    return GratitudeEntry(
      id: map['id'] as String,
      localDate: map['local_date'] as String,
      text: map['text'] as String,
      updatedAtUtc: map['updated_at_utc'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'local_date': localDate,
        'text': text,
        'updated_at_utc': updatedAtUtc,
      };

  factory GratitudeEntry.fromJson(Map<String, dynamic> json) {
    final localDate = json['local_date'] as String;
    if (DateKeys.parseIsoDate(localDate) == null) {
      throw const FormatException('Invalid gratitude local_date');
    }
    final updatedAtUtc = json['updated_at_utc'] as String;
    if (DateTime.tryParse(updatedAtUtc) == null) {
      throw const FormatException('Invalid gratitude updated_at_utc');
    }
    return GratitudeEntry(
      id: json['id'] as String,
      localDate: localDate,
      text: json['text'] as String,
      updatedAtUtc: updatedAtUtc,
    );
  }
}
