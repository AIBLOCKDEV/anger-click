import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../services/anger_click_controller.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});

  final AngerClickController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _customTriggerController = TextEditingController();

  @override
  void dispose() {
    _customTriggerController.dispose();
    super.dispose();
  }

  void _addCustomTrigger() {
    final text = _customTriggerController.text.trim();
    if (text.isEmpty) {
      FocusManager.instance.primaryFocus?.unfocus();
      return;
    }
    widget.controller.addCustomTrigger(text);
    _customTriggerController.clear();
    FocusManager.instance.primaryFocus?.unfocus();
  }

  Future<void> _restoreBackup() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsRestoreConfirmTitle),
        content: Text(l10n.settingsRestoreConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.actionCancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.actionSave),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      final restored = await widget.controller.pickAndRestoreBackupJson();
      if (!mounted || !restored) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsRestoreSuccess)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsRestoreError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final prefs = widget.controller.prefs;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.settingsTitle)),
          body: SafeArea(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(16),
              children: [
                _SectionHeader(title: l10n.settingsSectionGoals),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.settingsDailyGoal,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    l10n.settingsDailyGoalSubtitle,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: prefs.dailyGoal > 1
                                      ? () => widget.controller
                                          .updateDailyGoal(prefs.dailyGoal - 1)
                                      : null,
                                  icon: const Icon(Icons.remove_circle_outline),
                                ),
                                Text(
                                  '${prefs.dailyGoal}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryRose,
                                  ),
                                ),
                                IconButton(
                                  onPressed: prefs.dailyGoal < 20
                                      ? () => widget.controller
                                          .updateDailyGoal(prefs.dailyGoal + 1)
                                      : null,
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        Text(
                          l10n.settingsCustomTriggers,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          l10n.settingsCustomTriggersSubtitle,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: prefs.customTriggers.map((tag) {
                            return InputChip(
                              label: Text(tag),
                              onDeleted: () =>
                                  widget.controller.removeCustomTrigger(tag),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _customTriggerController,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _addCustomTrigger(),
                                onTapOutside: (_) =>
                                    FocusManager.instance.primaryFocus?.unfocus(),
                                decoration: InputDecoration(
                                  hintText: l10n.addCustomTriggerHint,
                                  isDense: true,
                                  border: const OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filledTonal(
                              onPressed: _addCustomTrigger,
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _SectionHeader(title: l10n.settingsSectionAppearance),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsLanguage,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                          segments: [
                            ButtonSegment(
                              value: 'system',
                              label: Text(l10n.settingsLangSystem),
                            ),
                            ButtonSegment(
                              value: 'en',
                              label: Text(l10n.settingsLangEn),
                            ),
                            ButtonSegment(
                              value: 'es',
                              label: Text(l10n.settingsLangEs),
                            ),
                          ],
                          selected: {prefs.localeOverride},
                          onSelectionChanged: (sel) =>
                              widget.controller.setLocaleOverride(sel.first),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.settingsTheme,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<ThemeMode>(
                          segments: [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text(l10n.settingsThemeSystem),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text(l10n.settingsThemeLight),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text(l10n.settingsThemeDark),
                            ),
                          ],
                          selected: {prefs.themeMode},
                          onSelectionChanged: (sel) =>
                              widget.controller.setThemeMode(sel.first),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _SectionHeader(title: l10n.settingsSectionPrivacy),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(l10n.settingsTelemetryToggle),
                        subtitle: Text(l10n.settingsTelemetrySubtitle),
                        value: prefs.telemetryOptIn,
                        onChanged: (val) =>
                            widget.controller.setTelemetryOptIn(val),
                      ),
                      if (widget.controller.pendingOutboxCount > 0)
                        ListTile(
                          leading: const Icon(Icons.cloud_upload_outlined),
                          title: Text(
                            l10n.settingsPendingQueue(
                              widget.controller.pendingOutboxCount,
                            ),
                          ),
                        ),
                      ListTile(
                        leading: const Icon(Icons.refresh),
                        title: Text(l10n.settingsRotateCohort),
                        subtitle: Text(l10n.settingsRotateCohortSubtitle),
                        onTap: () async {
                          await widget.controller.rotateTelemetryCohortId();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.settingsRotateCohortDone)),
                          );
                        },
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.delete_sweep_outlined,
                          color: Colors.red,
                        ),
                        title: Text(l10n.settingsDeleteCloud),
                        subtitle: Text(l10n.settingsDeleteCloudSubtitle),
                        onTap: () async {
                          await widget.controller.requestCloudDeletion();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.settingsDeleteCloudDone)),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _SectionHeader(title: l10n.settingsSectionBackup),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.table_chart_outlined),
                        title: Text(l10n.settingsExportCsv),
                        onTap: () async {
                          final ok = await widget.controller.exportCsv();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? l10n.settingsExportSuccess
                                    : l10n.settingsExportFailed,
                              ),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.backup_outlined),
                        title: Text(l10n.settingsExportJson),
                        onTap: () async {
                          final ok = await widget.controller.exportBackupJson();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? l10n.settingsExportSuccess
                                    : l10n.settingsExportFailed,
                              ),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.restore_outlined),
                        title: Text(l10n.settingsRestoreJson),
                        onTap: _restoreBackup,
                      ),
                    ],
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppTheme.accentIndigo,
        ),
      ),
    );
  }
}
