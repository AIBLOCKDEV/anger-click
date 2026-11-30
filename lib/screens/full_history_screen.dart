import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/rage_episode.dart';
import '../models/zen_session.dart';
import '../services/anger_click_controller.dart';
import '../utils/trigger_localization.dart';
import '../widgets/ai_coach_modal.dart';
import '../widgets/history_section.dart';
import '../widgets/note_modal.dart';
import '../widgets/zen_modal.dart';

class FullHistoryScreen extends StatefulWidget {
  const FullHistoryScreen({super.key, required this.controller});

  final AngerClickController controller;

  @override
  State<FullHistoryScreen> createState() => _FullHistoryScreenState();
}

class _FullHistoryScreenState extends State<FullHistoryScreen> {
  String? _selectedTrigger;
  int _minIntensity = 1;

  Future<void> _editEpisode(RageEpisode episode) async {
    final result = await showModalBottomSheet<EpisodeFormResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NoteModal(
        customTriggers: widget.controller.prefs.customTriggers,
        initialEpisode: episode,
      ),
    );
    if (result == null || !mounted) return;

    for (final customTag in result.newCustomTriggers) {
      await widget.controller.addCustomTrigger(customTag);
    }
    await widget.controller.updateEpisode(
      episode.copyWith(
        intensity: result.intensity,
        notes: result.notes,
        clearNotes: result.notes == null,
        tags: result.tags,
      ),
    );
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.episodeUpdatedSnack)),
    );
  }

  Future<void> _deleteEpisode(RageEpisode episode) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.confirmDeleteEpisodeTitle),
        content: Text(l10n.confirmDeleteEpisodeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.actionCancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await widget.controller.deleteEpisode(episode.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.episodeDeletedSnack)),
    );
  }

  Future<void> _openCoach(RageEpisode episode) async {
    final pattern = await showDialog<ZenBreathingPattern>(
      context: context,
      builder: (_) => AiCoachModal(
        controller: widget.controller,
        episode: episode,
      ),
    );
    if (pattern != null && mounted) {
      final result = await showDialog<ZenSessionResult>(
        context: context,
        barrierColor: const Color(0xFF0F172A).withValues(alpha: 0.85),
        builder: (_) => ZenModal(initialPattern: pattern),
      );
      if (result != null &&
          mounted &&
          (result.completedCycles > 0 || result.durationSeconds >= 10)) {
        await widget.controller.recordZenSession(
          pattern: result.pattern,
          durationSeconds: result.durationSeconds,
          completedCycles: result.completedCycles,
          linkedEpisodeId: episode.id,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final triggers = <String>{
          ...TriggerCatalog.canonicalCodes,
          ...widget.controller.prefs.customTriggers,
        }.toList();

        final filtered = widget.controller.allEpisodes.where((ep) {
          if (ep.intensity < _minIntensity) return false;
          if (_selectedTrigger != null && !ep.tags.contains(_selectedTrigger)) {
            return false;
          }
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(title: Text(l10n.fullHistoryTitle)),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: Text(l10n.filterAllTriggers),
                              selected: _selectedTrigger == null,
                              onSelected: (_) =>
                                  setState(() => _selectedTrigger = null),
                            ),
                            const SizedBox(width: 6),
                            ...triggers.map((t) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text(localizedTriggerLabel(l10n, t)),
                                  selected: _selectedTrigger == t,
                                  onSelected: (selected) => setState(
                                    () => _selectedTrigger = selected ? t : null,
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            l10n.filterMinIntensity(_minIntensity),
                            style: const TextStyle(fontSize: 12),
                          ),
                          Expanded(
                            child: Slider(
                              value: _minIntensity.toDouble(),
                              min: 1,
                              max: 10,
                              divisions: 9,
                              onChanged: (v) =>
                                  setState(() => _minIntensity = v.round()),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(child: Text(l10n.noRecordsYet))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final ep = filtered[index];
                            return EpisodeTile(
                              episode: ep,
                              onCoachTap: () => _openCoach(ep),
                              onEditTap: () => _editEpisode(ep),
                              onDeleteTap: () => _deleteEpisode(ep),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
