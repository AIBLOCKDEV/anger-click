import 'package:flutter/material.dart';
import '../services/data_manager.dart';
import '../widgets/current_status_card.dart';
import '../widgets/progress_card.dart';
import '../widgets/charts_section.dart';
import '../widgets/history_section.dart';
import '../widgets/gratitude_card.dart';
import '../widgets/note_modal.dart';
import '../widgets/zen_modal.dart';
import '../widgets/warning_modal.dart';
import '../widgets/onboarding_modal.dart';
import '../widgets/reset_modal.dart';
import '../widgets/intensity_ten_modal.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DataManager _dataManager = DataManager.instance;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
    _checkSystemLock();
  }

  void _checkOnboarding() {
    if (!_dataManager.appState.onboardingComplete) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const OnboardingModal(),
        );
      });
    }
  }

  void _checkSystemLock() {
    final todayCount = _dataManager.getTodayCount();
    if (todayCount >= _dataManager.appState.goals.daily + 4) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const WarningModal(),
        );
      });
    }
  }

  void _refresh() {
    setState(() {});
    _checkSystemLock();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildDashboard(),
              const SizedBox(height: 24),
              ChartsSection(
                  key: ValueKey(_dataManager.appState.history.length)),
              const SizedBox(height: 24),
              _buildHistoryAndGratitude(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Stack(
      children: [
        Column(
          children: [
            const SizedBox(height: 8),
            Image.asset(
              'assets/images/logo.png',
              height: 48,
              errorBuilder: (context, error, stackTrace) {
                return const Text(
                  'Anger Click',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            const Text(
              'Track your anger episodes to improve emotional control',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF1F2937),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        Positioned(
          top: 0,
          right: 0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.download, color: Colors.green),
                onPressed: () => _downloadData(),
                tooltip: 'Download Data',
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _showResetDialog(),
                tooltip: 'Reset All Data',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDashboard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 600) {
          return Row(
            children: [
              Expanded(
                child: CurrentStatusCard(
                  onRageClick: () => _showNoteModal(),
                  onZenClick: () => _showZenModal(),
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                flex: 2,
                child: ProgressCard(),
              ),
            ],
          );
        } else {
          return Column(
            children: [
              CurrentStatusCard(
                onRageClick: () => _showNoteModal(),
                onZenClick: () => _showZenModal(),
              ),
              const SizedBox(height: 16),
              const ProgressCard(),
            ],
          );
        }
      },
    );
  }

  Widget _buildHistoryAndGratitude() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 600) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                flex: 2,
                child: HistorySection(),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: GratitudeCard(),
              ),
            ],
          );
        } else {
          return Column(
            children: [
              const HistorySection(),
              const SizedBox(height: 16),
              const GratitudeCard(),
            ],
          );
        }
      },
    );
  }

  void _showNoteModal() {
    final todayCount = _dataManager.getTodayCount();
    if (todayCount >= _dataManager.appState.goals.daily + 4) {
      showDialog(
        context: context,
        builder: (context) => const WarningModal(),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => NoteModal(
        onSave: () {
          _refresh();
          Navigator.pop(context);

          if (_dataManager.appState.history.isNotEmpty) {
            final lastEpisode = _dataManager.appState.history.last;
            if (lastEpisode.intensity == 10) {
              Future.delayed(const Duration(milliseconds: 300), () {
                if (mounted) {
                  showDialog(
                    context: context,
                    builder: (context) => const IntensityTenModal(),
                  );
                }
              });
            }
          }
        },
      ),
    );
  }

  void _showZenModal() {
    showDialog(
      context: context,
      barrierColor: const Color(0xFF1F2937).withOpacity(0.8),
      builder: (context) => const ZenModal(),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => ResetModal(
        onReset: () {
          _refresh();
          Navigator.pop(context);
        },
      ),
    );
  }

  void _downloadData() {
    // TODO: Implement CSV download
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Download feature coming soon')),
    );
  }
}
