import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/rage_episode.dart';
import '../theme/app_theme.dart';
import '../utils/trigger_localization.dart';

class EpisodeFormResult {
  final int intensity;
  final String? notes;
  final List<String> tags;
  final List<String> newCustomTriggers;

  const EpisodeFormResult({
    required this.intensity,
    required this.notes,
    required this.tags,
    this.newCustomTriggers = const [],
  });
}

class NoteModal extends StatefulWidget {
  const NoteModal({
    super.key,
    required this.customTriggers,
    this.initialEpisode,
  });

  final List<String> customTriggers;
  final RageEpisode? initialEpisode;

  @override
  State<NoteModal> createState() => _NoteModalState();
}

class _NoteModalState extends State<NoteModal> {
  late double _intensity;
  late TextEditingController _notesController;
  final TextEditingController _customTriggerController = TextEditingController();
  late List<String> _availableCustomTriggers;
  late List<String> _selectedTags;
  final List<String> _newCustomTriggers = [];

  @override
  void initState() {
    super.initState();
    final ep = widget.initialEpisode;
    _intensity = (ep?.intensity ?? 5).toDouble();
    _notesController = TextEditingController(text: ep?.notes ?? '');
    _selectedTags = List<String>.from(ep?.tags ?? const []);
    _availableCustomTriggers = List<String>.from(widget.customTriggers);
    for (final tag in _selectedTags) {
      if (!TriggerCatalog.canonicalCodes.contains(tag) &&
          !_availableCustomTriggers.contains(tag)) {
        _availableCustomTriggers.add(tag);
      }
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _customTriggerController.dispose();
    super.dispose();
  }

  void _addCustomTag() {
    final raw = _customTriggerController.text.trim();
    if (raw.isEmpty) return;
    final normalized = TriggerCatalog.normalizeTag(raw);
    setState(() {
      if (!TriggerCatalog.canonicalCodes.contains(normalized) &&
          !_availableCustomTriggers.contains(normalized)) {
        _availableCustomTriggers.add(normalized);
        _newCustomTriggers.add(normalized);
      }
      if (!_selectedTags.contains(normalized)) {
        _selectedTags.add(normalized);
      }
      _customTriggerController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final allTriggers = [
      ...TriggerCatalog.canonicalCodes,
      ..._availableCustomTriggers,
    ];
    final isEdit = widget.initialEpisode != null;
    final viewInsetsBottom = MediaQuery.of(context).viewInsets.bottom;
    final viewPaddingBottom = MediaQuery.of(context).viewPadding.bottom;
    final bottomPadding =
        (viewInsetsBottom > 0 ? viewInsetsBottom : viewPaddingBottom) + 16;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: bottomPadding,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEdit ? l10n.editEpisodeTitle : l10n.recordEpisodeTitle,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.intensityLabel,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: _intensity,
                    min: 1,
                    max: 10,
                    divisions: 9,
                    label: _intensity.round().toString(),
                    onChanged: (value) => setState(() => _intensity = value),
                  ),
                ),
                SizedBox(
                  width: 40,
                  child: Text(
                    _intensity.round().toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryRose,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.notesOptionalLabel,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              minLines: 2,
              maxLines: 3,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
              onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
              decoration: InputDecoration(
                hintText: l10n.notesHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.triggersLabel,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: allTriggers.map((tag) {
                final isSelected = _selectedTags.contains(tag);
                return FilterChip(
                  label: Text(localizedTriggerLabel(l10n, tag)),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedTags.add(tag);
                      } else {
                        _selectedTags.remove(tag);
                      }
                    });
                  },
                  selectedColor: AppTheme.accentIndigo,
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _customTriggerController,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addCustomTag(),
                    onTapOutside: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    decoration: InputDecoration(
                      hintText: l10n.addCustomTriggerHint,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: _addCustomTag,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                    Navigator.of(context).pop();
                  },
                  child: Text(l10n.actionCancel),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                    final notesText = _notesController.text.trim();
                    Navigator.of(context).pop(
                      EpisodeFormResult(
                        intensity: _intensity.round(),
                        notes: notesText.isEmpty ? null : notesText,
                        tags: List<String>.unmodifiable(_selectedTags),
                        newCustomTriggers:
                            List<String>.unmodifiable(_newCustomTriggers),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryRose,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(l10n.actionSave),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
