/// Pure date and progression math helpers with deterministic local-calendar keys.
class DateKeys {
  const DateKeys._();

  static String toIsoDate(DateTime local) {
    final year = local.year.toString().padLeft(4, '0');
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static DateTime? parseIsoDate(String isoDate) {
    final parts = isoDate.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    final candidate = DateTime(year, month, day);
    if (candidate.year != year ||
        candidate.month != month ||
        candidate.day != day) {
      return null;
    }
    return candidate;
  }

  /// Adds [days] calendar days in local time without 24-hour DST drift.
  static DateTime addDays(DateTime local, int days) {
    return DateTime(local.year, local.month, local.day + days);
  }

  /// Returns Monday 00:00 of the ISO week containing [local].
  static DateTime isoWeekStart(DateTime local) {
    return addDays(local, -(local.weekday - DateTime.monday));
  }

  /// Parses legacy `DD/MM/YYYY` strings into `YYYY-MM-DD`, returning null if invalid.
  static String? parseLegacyDdMmYyyy(String raw) {
    final parts = raw.trim().split('/');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    if (year < 1970 || year > 2200) return null;
    final candidate = DateTime(year, month, day);
    if (candidate.year != year ||
        candidate.month != month ||
        candidate.day != day) {
      return null;
    }
    return toIsoDate(candidate);
  }

  /// Cumulative XP threshold required to reach [level].
  /// Level 1 -> 0, Level 2 -> 100, Level 3 -> 250, Level 4 -> 450, ...
  static int xpThresholdForLevel(int level) {
    if (level <= 1) return 0;
    final n = level - 1;
    return 100 * n + 25 * n * (n - 1);
  }

  /// Returns the highest level unlocked for a given cumulative [xp].
  static int levelForXp(int xp) {
    if (xp < 100) return 1;
    var level = 1;
    while (xpThresholdForLevel(level + 1) <= xp) {
      level++;
    }
    return level;
  }
}
