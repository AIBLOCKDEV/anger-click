import '../models/coach_models.dart';
import '../models/rage_episode.dart';
import '../models/zen_session.dart';

/// Extensible coaching contract ($0 on-device in v1; cloud LLM adapter can implement later).
abstract class CoachService {
  Future<CoachAdvice> adviseForEpisode(
    RageEpisode episode,
    CoachContext context, {
    required String languageCode,
  });

  Future<PatternInsight?> buildPeriodicInsight(
    CoachContext context, {
    required String languageCode,
  });
}

class LocalPatternCoachService implements CoachService {
  const LocalPatternCoachService();

  @override
  Future<CoachAdvice> adviseForEpisode(
    RageEpisode episode,
    CoachContext context, {
    required String languageCode,
  }) async {
    final isEs = languageCode.toLowerCase().startsWith('es');
    final recommendedPattern = switch (episode.intensity) {
      >= 7 => ZenBreathingPattern.deep478,
      >= 4 => ZenBreathingPattern.box4444,
      _ => ZenBreathingPattern.calm446,
    };

    final topTrigger = _dominantTrigger(
      context.recentEpisodes.isEmpty ? [episode] : context.recentEpisodes,
      fallback: episode.tags.isNotEmpty ? episode.tags.first : 'other',
    );
    final peakWindow = _peakThreeHourWindow(
      context.recentEpisodes.isEmpty ? [episode] : context.recentEpisodes,
    );
    final hasZenHistory = context.recentZenSessions.isNotEmpty;

    final headline = _buildHeadline(episode.intensity, isEs);
    final patternObservation = _buildPatternObservation(
      episode: episode,
      topTrigger: topTrigger,
      peakWindow: peakWindow,
      recentCount: context.recentEpisodes.length,
      isEs: isEs,
    );
    final immediateAction = _buildImmediateAction(
      intensity: episode.intensity,
      hasZenHistory: hasZenHistory,
      pattern: recommendedPattern,
      isEs: isEs,
    );

    return CoachAdvice(
      headline: headline,
      patternObservation: patternObservation,
      immediateAction: immediateAction,
      recommendedZenPattern: recommendedPattern,
    );
  }

  @override
  Future<PatternInsight?> buildPeriodicInsight(
    CoachContext context, {
    required String languageCode,
  }) async {
    if ((context.totalEpisodes - context.lastInsightEpisodeCount) < 7 ||
        context.recentEpisodes.length < 7) {
      return null;
    }

    final isEs = languageCode.toLowerCase().startsWith('es');
    final latestSeven = context.recentEpisodes.take(7).toList();
    final previousSeven = context.recentEpisodes.skip(7).take(7).toList();

    final topTrigger = _dominantTrigger(latestSeven, fallback: 'other');
    final peakWindow = _peakThreeHourWindow(latestSeven);

    final recentAvg = latestSeven
            .map((e) => e.intensity)
            .reduce((a, b) => a + b) /
        latestSeven.length;
    final previousAvg = previousSeven.isEmpty
        ? null
        : previousSeven.map((e) => e.intensity).reduce((a, b) => a + b) /
            previousSeven.length;

    final trendNote = _buildTrendNote(recentAvg, previousAvg, isEs);
    final zenCount = context.recentZenSessions.length;
    final localizedTopTrigger = _localizeTrigger(topTrigger, isEs);

    final summaryText = isEs
        ? 'Detonante principal: $localizedTopTrigger. Franja de mayor riesgo: $peakWindow. '
            'Intensidad media reciente: ${recentAvg.toStringAsFixed(1)}/10$trendNote'
        : 'Top trigger: $localizedTopTrigger. Peak risk window: $peakWindow. '
            'Recent average intensity: ${recentAvg.toStringAsFixed(1)}/10$trendNote';

    return PatternInsight(
      topTriggerCode: topTrigger,
      peakWindowLabel: peakWindow,
      recentAvgIntensity: recentAvg,
      previousAvgIntensity: previousAvg,
      zenSessionsCount: zenCount,
      summaryText: summaryText,
    );
  }

  String _dominantTrigger(List<RageEpisode> episodes, {required String fallback}) {
    final counts = <String, int>{};
    for (final ep in episodes) {
      for (final tag in ep.tags) {
        counts[tag] = (counts[tag] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return fallback;
    final sorted = counts.entries.toList()
      ..sort((a, b) {
        final cmp = b.value.compareTo(a.value);
        return cmp != 0 ? cmp : a.key.compareTo(b.key);
      });
    return sorted.first.key;
  }

  String _peakThreeHourWindow(List<RageEpisode> episodes) {
    if (episodes.isEmpty) return '12:00–15:00';
    final hourCounts = List<int>.filled(24, 0);
    for (final ep in episodes) {
      hourCounts[ep.localHour.clamp(0, 23)]++;
    }
    var bestStart = 0;
    var bestWindowSum = -1;
    for (var start = 0; start < 24; start++) {
      final sum = hourCounts[start] +
          hourCounts[(start + 1) % 24] +
          hourCounts[(start + 2) % 24];
      if (sum > bestWindowSum ||
          (sum == bestWindowSum &&
              hourCounts[start] > hourCounts[bestStart])) {
        bestWindowSum = sum;
        bestStart = start;
      }
    }
    final endHour = (bestStart + 3) % 24;
    String fmt(int h) => '${h.toString().padLeft(2, '0')}:00';
    return '${fmt(bestStart)}–${fmt(endHour)}';
  }

  String _buildHeadline(int intensity, bool isEs) {
    if (intensity >= 10) {
      return isEs
          ? 'Pico máximo: primero protege tu calma'
          : 'Peak spike: protect your calm first';
    }
    if (intensity >= 7) {
      return isEs
          ? 'Activación alta: desacelera 90 segundos'
          : 'High arousal: slow down for 90 seconds';
    }
    if (intensity >= 4) {
      return isEs
          ? 'Señal temprana detectada a tiempo'
          : 'Moderate tension caught early';
    }
    return isEs
        ? 'Registro preventivo de baja intensidad'
        : 'Low-intensity awareness check-in';
  }

  String _localizeTrigger(String code, bool isEs) {
    if (isEs) {
      return switch (code) {
        'work' => 'Trabajo',
        'family' => 'Familia',
        'traffic' => 'Tráfico',
        'money' => 'Dinero',
        'health' => 'Salud',
        'sleep' => 'Sueño',
        'social' => 'Social',
        'other' => 'Otro',
        _ => code,
      };
    }
    return switch (code) {
      'work' => 'Work',
      'family' => 'Family',
      'traffic' => 'Traffic',
      'money' => 'Money',
      'health' => 'Health',
      'sleep' => 'Sleep',
      'social' => 'Social',
      'other' => 'Other',
      _ => code,
    };
  }

  String _buildPatternObservation({
    required RageEpisode episode,
    required String topTrigger,
    required String peakWindow,
    required int recentCount,
    required bool isEs,
  }) {
    final localizedTop = _localizeTrigger(topTrigger, isEs);
    final epTriggers = episode.tags.isEmpty
        ? localizedTop
        : episode.tags.map((t) => _localizeTrigger(t, isEs)).join(', ');
    if (isEs) {
      return 'Tus últimos $recentCount registros muestran mayor frecuencia en la franja $peakWindow, '
          'con "$localizedTop" como detonante recurrente (este episodio: $epTriggers).';
    }
    return 'Across your last $recentCount records, spikes cluster around $peakWindow '
        'with "$localizedTop" appearing most often (this episode: $epTriggers).';
  }

  String _buildImmediateAction({
    required int intensity,
    required bool hasZenHistory,
    required ZenBreathingPattern pattern,
    required bool isEs,
  }) {
    if (intensity >= 7) {
      return isEs
          ? 'Aléjate de la pantalla o discusión durante 2 minutos y completa 3 ciclos de respiración 4-7-8 antes de responder.'
          : 'Step away for 2 minutes and run 3 cycles of 4-7-8 breathing before replying or acting.';
    }
    if (intensity >= 4) {
      return isEs
          ? 'Nombra qué necesidad está debajo de la molestia y haz 3 ciclos de respiración cuadrada (4-4-4-4).'
          : 'Name the underlying need behind the frustration and complete 3 Box Breathing (4-4-4-4) cycles.';
    }
    if (hasZenHistory) {
      return isEs
          ? 'Ya usaste Modo Zen antes con éxito: un ciclo rápido de Calma 4-4-6 consolida tu autocontrol.'
          : 'You already have Zen practice logged — one quick Calm 4-4-6 cycle reinforces your streak.';
    }
    return isEs
        ? 'Buen nivel de autoconciencia. Anota una pequeña acción constructiva o prueba Calma 4-4-6.'
        : 'Great self-awareness. Jot down one constructive boundary or try a quick Calm 4-4-6 breath.';
  }

  String _buildTrendNote(double recentAvg, double? previousAvg, bool isEs) {
    if (previousAvg == null) return '.';
    final diff = recentAvg - previousAvg;
    if (diff <= -0.5) {
      return isEs
          ? ' (bajó ${diff.abs().toStringAsFixed(1)} pts frente al bloque anterior).'
          : ' (down ${diff.abs().toStringAsFixed(1)} pts vs. previous block).';
    }
    if (diff >= 0.5) {
      return isEs
          ? ' (subió ${diff.toStringAsFixed(1)} pts frente al bloque anterior).'
          : ' (up ${diff.toStringAsFixed(1)} pts vs. previous block).';
    }
    return isEs ? ' (estable respecto al bloque anterior).' : ' (steady vs. previous block).';
  }
}
