import 'rage_episode.dart';

class AppState {
  List<DailyEntry> daily;
  List<int> weekly;
  List<int> monthly;
  Map<String, int> yearly;
  List<RageEpisode> history;
  Goals goals;
  Streaks streaks;
  Profile profile;
  List<GratitudeEntry> gratitude;
  bool onboardingComplete;

  AppState({
    required this.daily,
    required this.weekly,
    required this.monthly,
    required this.yearly,
    required this.history,
    required this.goals,
    required this.streaks,
    required this.profile,
    required this.gratitude,
    required this.onboardingComplete,
  });

  Map<String, dynamic> toJson() {
    return {
      'daily': daily.map((e) => e.toJson()).toList(),
      'weekly': weekly,
      'monthly': monthly,
      'yearly': yearly,
      'history': history.map((e) => e.toJson()).toList(),
      'goals': goals.toJson(),
      'streaks': streaks.toJson(),
      'profile': profile.toJson(),
      'gratitude': gratitude.map((e) => e.toJson()).toList(),
      'onboardingComplete': onboardingComplete,
    };
  }

  factory AppState.fromJson(Map<String, dynamic> json) {
    return AppState(
      daily: (json['daily'] as List?)
          ?.map((e) => DailyEntry.fromJson(e))
          .toList() ?? [],
      weekly: (json['weekly'] as List?)?.map((e) => e as int).toList() ??
          List.filled(7, 0),
      monthly: (json['monthly'] as List?)?.map((e) => e as int).toList() ??
          List.filled(12, 0),
      yearly: (json['yearly'] as Map?)?.map((k, v) => MapEntry(k.toString(), v as int)) ?? {},
      history: (json['history'] as List?)
          ?.map((e) => RageEpisode.fromJson(e))
          .toList() ?? [],
      goals: json['goals'] != null
          ? Goals.fromJson(json['goals'])
          : Goals(daily: 3),
      streaks: json['streaks'] != null
          ? Streaks.fromJson(json['streaks'])
          : Streaks(current: 0, longest: 0, lastUpdate: null),
      profile: json['profile'] != null
          ? Profile.fromJson(json['profile'])
          : Profile(level: 1, xp: 0, lastAnalysisCount: 0),
      gratitude: (json['gratitude'] as List?)
          ?.map((e) => GratitudeEntry.fromJson(e))
          .toList() ?? [],
      onboardingComplete: json['onboardingComplete'] as bool? ?? false,
    );
  }
}

class DailyEntry {
  final String date;
  final int count;

  DailyEntry({required this.date, required this.count});

  Map<String, dynamic> toJson() => {'date': date, 'count': count};

  factory DailyEntry.fromJson(Map<String, dynamic> json) {
    return DailyEntry(
      date: json['date'] as String,
      count: json['count'] as int,
    );
  }
}

class Goals {
  final int daily;

  Goals({required this.daily});

  Map<String, dynamic> toJson() => {'daily': daily};

  factory Goals.fromJson(Map<String, dynamic> json) {
    return Goals(daily: json['daily'] as int? ?? 3);
  }
}

class Streaks {
  int current;
  int longest;
  String? lastUpdate;

  Streaks({required this.current, required this.longest, this.lastUpdate});

  Map<String, dynamic> toJson() => {
        'current': current,
        'longest': longest,
        'lastUpdate': lastUpdate,
      };

  factory Streaks.fromJson(Map<String, dynamic> json) {
    return Streaks(
      current: json['current'] as int? ?? 0,
      longest: json['longest'] as int? ?? 0,
      lastUpdate: json['lastUpdate'] as String?,
    );
  }
}

class Profile {
  int level;
  int xp;
  int lastAnalysisCount;
  String? lastXpUpdate;
  bool? justLeveledUp;

  Profile({
    required this.level,
    required this.xp,
    required this.lastAnalysisCount,
    this.lastXpUpdate,
    this.justLeveledUp,
  });

  Map<String, dynamic> toJson() => {
        'level': level,
        'xp': xp,
        'lastAnalysisCount': lastAnalysisCount,
        'lastXpUpdate': lastXpUpdate,
      };

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      level: json['level'] as int? ?? 1,
      xp: json['xp'] as int? ?? 0,
      lastAnalysisCount: json['lastAnalysisCount'] as int? ?? 0,
      lastXpUpdate: json['lastXpUpdate'] as String?,
    );
  }
}

class GratitudeEntry {
  final String date;
  final String text;

  GratitudeEntry({required this.date, required this.text});

  Map<String, dynamic> toJson() => {'date': date, 'text': text};

  factory GratitudeEntry.fromJson(Map<String, dynamic> json) {
    return GratitudeEntry(
      date: json['date'] as String,
      text: json['text'] as String,
    );
  }
}

