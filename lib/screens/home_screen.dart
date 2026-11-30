import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/dashboard_stats.dart';
import '../models/rage_episode.dart';
import '../models/zen_session.dart';
import '../services/anger_click_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/ai_coach_modal.dart';
import '../widgets/charts_section.dart';
import '../widgets/current_status_card.dart';
import '../widgets/gratitude_card.dart';
import '../widgets/history_section.dart';
import '../widgets/intensity_ten_modal.dart';
import '../widgets/note_modal.dart';
import '../widgets/onboarding_modal.dart';
import '../widgets/pattern_insight_card.dart';
import '../widgets/progress_card.dart';
import '../widgets/reset_modal.dart';
import '../widgets/telemetry_consent_dialog.dart';
import '../widgets/warning_modal.dart';
import '../widgets/zen_modal.dart';
import 'full_history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final AngerClickController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  bool _initialPromptChecked = false;
  int _gratitudeResetVersion = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkLaunchDialogs());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.controller.refreshState();
    }
  }

  Future<void> _checkLaunchDialogs() async {
    if (_initialPromptChecked || !mounted) return;
    _initialPromptChecked = true;

    if (widget.controller.shouldShowOnboarding) {
      final optIn = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const OnboardingModal(),
      );
      if (!mounted) return;
      await widget.controller.completeOnboarding(telemetryOptIn: optIn ?? false);
      return;
    }

    if (widget.controller.shouldShowUpgradeTelemetryPrompt) {
      final optIn = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const TelemetryConsentDialog(),
      );
      if (!mounted) return;
      await widget.controller.acknowledgeTelemetryPrompt(optIn: optIn ?? false);
    }
  }

  void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  Future<void> _handleRageTap() async {
    _dismissKeyboard();
    if (widget.controller.isProtectiveCooldownActive) {
      final action = await showDialog<CooldownAction>(
        context: context,
        builder: (_) => WarningModal(
          todayCount: widget.controller.stats.todayCount,
          dailyGoal: widget.controller.prefs.dailyGoal,
        ),
      );
      if (!mounted) return;
      if (action == CooldownAction.openZen) {
        await _openZenModal(initialPattern: ZenBreathingPattern.deep478);
        return;
      }
      if (action != CooldownAction.logAnyway) {
        return;
      }
    }

    final result = await showModalBottomSheet<EpisodeFormResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NoteModal(
        customTriggers: widget.controller.prefs.customTriggers,
      ),
    );
    if (result == null || !mounted) return;

    for (final customTag in result.newCustomTriggers) {
      await widget.controller.addCustomTrigger(customTag);
    }
    final created = await widget.controller.addEpisode(
      intensity: result.intensity,
      notes: result.notes,
      tags: result.tags,
    );
    if (!mounted) return;

    if (created.intensity == 10) {
      final action = await showDialog<IntensityTenAction>(
        context: context,
        builder: (_) => const IntensityTenModal(),
      );
      if (!mounted) return;
      if (action == IntensityTenAction.openCoach) {
        await _openCoachModal(created);
      } else if (action == IntensityTenAction.openZen) {
        await _openZenModal(
          initialPattern: ZenBreathingPattern.deep478,
          linkedEpisodeId: created.id,
        );
      }
    } else if (created.intensity >= 7) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.highIntensitySnack),
          action: SnackBarAction(
            label: l10n.viewCoachAction,
            onPressed: () {
              if (mounted) {
                _openCoachModal(created);
              }
            },
          ),
        ),
      );
    }
  }

  Future<void> _openZenModal({
    ZenBreathingPattern initialPattern = ZenBreathingPattern.calm446,
    String? linkedEpisodeId,
  }) async {
    _dismissKeyboard();
    final result = await showDialog<ZenSessionResult>(
      context: context,
      barrierColor: const Color(0xFF0F172A).withValues(alpha: 0.85),
      builder: (_) => ZenModal(initialPattern: initialPattern),
    );
    if (result == null || !mounted) return;

    if (result.completedCycles > 0 || result.durationSeconds >= 10) {
      await widget.controller.recordZenSession(
        pattern: result.pattern,
        durationSeconds: result.durationSeconds,
        completedCycles: result.completedCycles,
        linkedEpisodeId: linkedEpisodeId,
      );
    }
  }

  Future<void> _openCoachModal(RageEpisode episode) async {
    _dismissKeyboard();
    final recommendedPattern = await showDialog<ZenBreathingPattern>(
      context: context,
      builder: (_) => AiCoachModal(
        controller: widget.controller,
        episode: episode,
      ),
    );
    if (recommendedPattern != null && mounted) {
      await _openZenModal(
        initialPattern: recommendedPattern,
        linkedEpisodeId: episode.id,
      );
    }
  }

  Future<void> _openResetDialog() async {
    _dismissKeyboard();
    final decision = await showDialog<ResetDecision>(
      context: context,
      builder: (_) => ResetModal(
        hasTelemetryCohort: widget.controller.prefs.anonymousCohortId != null,
      ),
    );
    if (decision == null || !decision.confirmed || !mounted) return;

    await widget.controller.resetAll(deleteCloudData: decision.deleteCloudData);
    _dismissKeyboard();
    if (!mounted) return;
    setState(() => _gratitudeResetVersion++);
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.resetCompletedSnack)),
    );
  }

  Future<void> _handleExportCsv() async {
    _dismissKeyboard();
    final l10n = AppLocalizations.of(context)!;
    try {
      final ok = await widget.controller.exportCsv();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? l10n.settingsExportSuccess : l10n.settingsExportFailed),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsExportFailed)),
      );
    }
  }

  void _openFullHistory() {
    _dismissKeyboard();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FullHistoryScreen(controller: widget.controller),
      ),
    );
  }

  void _openSettings() {
    _dismissKeyboard();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final stats = widget.controller.stats;
        final prefs = widget.controller.prefs;
        final insight = widget.controller.activeInsight;

        return Scaffold(
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _dismissKeyboard,
            child: SafeArea(
              child: RefreshIndicator(
                onRefresh: widget.controller.refreshState,
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(context, l10n),
                      const SizedBox(height: 20),
                      if (insight != null) ...[
                        PatternInsightCard(
                          insight: insight,
                          onDismiss: widget.controller.dismissPeriodicInsight,
                        ),
                        const SizedBox(height: 16),
                      ],
                      _buildDashboard(stats, prefs.dailyGoal),
                      const SizedBox(height: 20),
                      ChartsSection(stats: stats),
                      const SizedBox(height: 20),
                      _buildHistoryAndGratitude(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              icon: const Icon(Icons.download_outlined, color: Colors.green),
              onPressed: _handleExportCsv,
              tooltip: l10n.actionExportCsv,
            ),
            IconButton(
              icon: const Icon(Icons.history),
              onPressed: _openFullHistory,
              tooltip: l10n.actionFullHistory,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppTheme.primaryRose),
              onPressed: _openResetDialog,
              tooltip: l10n.resetModalTitle,
            ),
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: _openSettings,
              tooltip: l10n.actionSettings,
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/logo.png',
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.bolt,
                    size: 32,
                    color: AppTheme.primaryRose,
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                l10n.appTitle,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          l10n.appTagline,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildDashboard(DashboardStats stats, int dailyGoal) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 760) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CurrentStatusCard(
                  todayCount: stats.todayCount,
                  onRageClick: _handleRageTap,
                  onZenClick: _openZenModal,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: ProgressCard(stats: stats, dailyGoal: dailyGoal),
              ),
            ],
          );
        }
        return Column(
          children: [
            CurrentStatusCard(
              todayCount: stats.todayCount,
              onRageClick: _handleRageTap,
              onZenClick: _openZenModal,
            ),
            const SizedBox(height: 16),
            ProgressCard(stats: stats, dailyGoal: dailyGoal),
          ],
        );
      },
    );
  }

  Widget _buildHistoryAndGratitude() {
    final historyWidget = HistorySection(
      episodes: widget.controller.recentEpisodes,
      onCoachTap: _openCoachModal,
      onSeeAllTap: _openFullHistory,
    );
    final gratitudeWidget = GratitudeCard(
      todayEntry: widget.controller.todayGratitude,
      yesterdayEntry: widget.controller.yesterdayGratitude,
      pastEntries: widget.controller.pastGratitude,
      onSave: widget.controller.saveTodayGratitude,
      resetVersion: _gratitudeResetVersion,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 760) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: historyWidget),
              const SizedBox(width: 16),
              Expanded(child: gratitudeWidget),
            ],
          );
        }
        return Column(
          children: [
            historyWidget,
            const SizedBox(height: 16),
            gratitudeWidget,
          ],
        );
      },
    );
  }
}
