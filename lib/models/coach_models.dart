import 'rage_episode.dart';
import 'zen_session.dart';

class CoachContext {
  final List<RageEpisode> recentEpisodes;
  final List<ZenSession> recentZenSessions;
  final int dailyGoal;
  final int totalEpisodes;
  final int lastInsightEpisodeCount;

  const CoachContext({
    required this.recentEpisodes,
    required this.recentZenSessions,
    required this.dailyGoal,
    required this.totalEpisodes,
    required this.lastInsightEpisodeCount,
  });
}

class CoachAdvice {
  final String headline;
  final String patternObservation;
  final String immediateAction;
  final ZenBreathingPattern recommendedZenPattern;

  const CoachAdvice({
    required this.headline,
    required this.patternObservation,
    required this.immediateAction,
    required this.recommendedZenPattern,
  });
}

class PatternInsight {
  final String topTriggerCode;
  final String peakWindowLabel;
  final double recentAvgIntensity;
  final double? previousAvgIntensity;
  final int zenSessionsCount;
  final String summaryText;

  const PatternInsight({
    required this.topTriggerCode,
    required this.peakWindowLabel,
    required this.recentAvgIntensity,
    this.previousAvgIntensity,
    required this.zenSessionsCount,
    required this.summaryText,
  });
}
