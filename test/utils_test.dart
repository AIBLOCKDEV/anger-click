import 'package:flutter_test/flutter_test.dart';
import 'package:anger_click/models/rage_episode.dart';
import 'package:anger_click/utils/csv_codec.dart';
import 'package:anger_click/utils/date_keys.dart';
import 'package:anger_click/utils/uuid_v4.dart';

void main() {
  group('generateUuidV4', () {
    test('generates valid RFC 4122 v4 UUIDs that are unique', () {
      final uuidRegex = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      );
      final generated = <String>{};
      for (var i = 0; i < 50; i++) {
        final id = generateUuidV4();
        expect(uuidRegex.hasMatch(id), isTrue, reason: 'Invalid UUID: $id');
        expect(generated.add(id), isTrue);
      }
    });
  });

  group('DateKeys & XP math', () {
    test('formats ISO dates and calculates ISO week Monday correctly', () {
      final sunday = DateTime(2026, 11, 29, 22, 15); // Sunday
      expect(DateKeys.toIsoDate(sunday), '2026-11-29');
      expect(DateKeys.toIsoDate(DateKeys.isoWeekStart(sunday)), '2026-11-23');

      final monday = DateTime(2026, 11, 23, 0, 5);
      expect(DateKeys.toIsoDate(DateKeys.isoWeekStart(monday)), '2026-11-23');
    });

    test('parses legacy DD/MM/YYYY strings safely', () {
      expect(DateKeys.parseLegacyDdMmYyyy('25/11/2025'), '2025-11-25');
      expect(DateKeys.parseLegacyDdMmYyyy('03/02/2026'), '2026-02-03');
      expect(DateKeys.parseLegacyDdMmYyyy('invalid'), isNull);
      expect(DateKeys.parseLegacyDdMmYyyy('31/02/2026'), isNull);
    });

    test('computes monotonic level thresholds and inverse level lookup', () {
      expect(DateKeys.xpThresholdForLevel(1), 0);
      expect(DateKeys.xpThresholdForLevel(2), 100);
      expect(DateKeys.xpThresholdForLevel(3), 250);
      expect(DateKeys.xpThresholdForLevel(4), 450);

      expect(DateKeys.levelForXp(0), 1);
      expect(DateKeys.levelForXp(99), 1);
      expect(DateKeys.levelForXp(100), 2);
      expect(DateKeys.levelForXp(249), 2);
      expect(DateKeys.levelForXp(250), 3);
      expect(DateKeys.levelForXp(450), 4);
    });
  });

  group('TriggerCatalog & CsvCodec', () {
    test('normalizes legacy tags and maps custom triggers to custom telemetry code', () {
      expect(TriggerCatalog.normalizeTag('Work'), 'work');
      expect(TriggerCatalog.normalizeTag('  Family '), 'family');
      expect(TriggerCatalog.normalizeTag('Boss yelled'), 'Boss yelled');

      expect(TriggerCatalog.toTelemetryCode('work'), 'work');
      expect(TriggerCatalog.toTelemetryCode('Traffic'), 'traffic');
      expect(TriggerCatalog.toTelemetryCode('Boss yelled'), 'custom');
    });

    test('encodes episodes strictly according to RFC 4180 CSV', () {
      final episodes = [
        const RageEpisode(
          id: 'ep-1',
          occurredAtUtc: '2026-11-29T14:30:00.000Z',
          localDate: '2026-11-29',
          localHour: 10,
          dayOfWeek: 7,
          utcOffsetMinutes: -240,
          intensity: 8,
          notes: 'Comma, "quote",\nnewline',
          tags: ['work', 'traffic'],
        ),
      ];

      final csv = CsvCodec.encodeEpisodes(episodes);
      expect(
        csv,
        'id,occurred_at_utc,local_date,local_hour,intensity,triggers,notes\r\n'
        'ep-1,2026-11-29T14:30:00.000Z,2026-11-29,10,8,work;traffic,"Comma, ""quote"",\nnewline"\r\n',
      );
    });
  });
}
