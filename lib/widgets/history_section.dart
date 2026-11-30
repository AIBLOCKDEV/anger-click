import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import '../models/rage_episode.dart';
import '../theme/app_theme.dart';
import '../utils/trigger_localization.dart';

class HistorySection extends StatelessWidget {
  const HistorySection({
    super.key,
    required this.episodes,
    required this.onCoachTap,
    required this.onSeeAllTap,
  });

  final List<RageEpisode> episodes;
  final ValueChanged<RageEpisode> onCoachTap;
  final VoidCallback onSeeAllTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (episodes.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(child: Text(l10n.noRecordsYet)),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l10n.recentHistoryTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onSeeAllTap,
                  child: Text(l10n.seeAllHistory),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: episodes.length,
              itemBuilder: (context, index) {
                return EpisodeTile(
                  episode: episodes[index],
                  onCoachTap: () => onCoachTap(episodes[index]),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class EpisodeTile extends StatelessWidget {
  const EpisodeTile({
    super.key,
    required this.episode,
    required this.onCoachTap,
    this.onEditTap,
    this.onDeleteTap,
  });

  final RageEpisode episode;
  final VoidCallback onCoachTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onDeleteTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final localTime = DateTime.parse(episode.occurredAtUtc).toLocal();
    final dateFormatted = DateFormat.yMMMd(locale).format(localTime);
    final timeFormatted = DateFormat.Hm(locale).format(localTime);

    final Color intensityColor;
    if (episode.intensity <= 3) {
      intensityColor = Colors.green;
    } else if (episode.intensity <= 6) {
      intensityColor = Colors.amber.shade700;
    } else if (episode.intensity <= 8) {
      intensityColor = Colors.orange;
    } else {
      intensityColor = Colors.red;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        dateFormatted,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        timeFormatted,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.auto_awesome,
                    size: 20,
                    color: episode.intensity >= 7
                        ? AppTheme.accentIndigo
                        : Colors.grey,
                  ),
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(),
                  onPressed: onCoachTap,
                  tooltip: l10n.getCoachAdviceTooltip,
                ),
                if (onEditTap != null)
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(),
                    onPressed: onEditTap,
                    tooltip: l10n.actionEdit,
                  ),
                if (onDeleteTap != null)
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: Colors.red,
                    ),
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(),
                    onPressed: onDeleteTap,
                    tooltip: l10n.actionDelete,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 64,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: episode.intensity / 10,
                    child: Container(
                      decoration: BoxDecoration(
                        color: intensityColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text('${episode.intensity}/10'),
              ],
            ),
            if (episode.notes != null && episode.notes!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(episode.notes!),
            ],
            if (episode.tags.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: episode.tags.map((tag) {
                  return Chip(
                    label: Text(
                      localizedTriggerLabel(l10n, tag),
                      style: const TextStyle(fontSize: 11),
                    ),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
