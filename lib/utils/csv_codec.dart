import '../models/rage_episode.dart';

/// RFC 4180 CSV encoder for local episode exports.
class CsvCodec {
  const CsvCodec._();

  static String encodeEpisodes(List<RageEpisode> episodes) {
    final buffer = StringBuffer();
    buffer.write('id,occurred_at_utc,local_date,local_hour,intensity,triggers,notes\r\n');
    for (final ep in episodes) {
      final row = [
        _escapeField(ep.id),
        _escapeField(ep.occurredAtUtc),
        _escapeField(ep.localDate),
        ep.localHour.toString(),
        ep.intensity.toString(),
        _escapeField(ep.tags.join(';')),
        _escapeField(ep.notes ?? ''),
      ];
      buffer.write(row.join(','));
      buffer.write('\r\n');
    }
    return buffer.toString();
  }

  static String _escapeField(String value) {
    final needsQuotes = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuotes) return value;
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }
}
