import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

class OnboardingModal extends StatefulWidget {
  const OnboardingModal({super.key});

  @override
  State<OnboardingModal> createState() => _OnboardingModalState();
}

class _OnboardingModalState extends State<OnboardingModal> {
  int _currentStep = 0;
  bool _telemetryOptIn = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final steps = [
      (Icons.bolt, l10n.onboardingStep1Title, l10n.onboardingStep1Desc),
      (Icons.show_chart, l10n.onboardingStep2Title, l10n.onboardingStep2Desc),
      (Icons.eco, l10n.onboardingStep3Title, l10n.onboardingStep3Desc),
      (Icons.privacy_tip_outlined, l10n.onboardingStep4Title, l10n.onboardingStep4Desc),
    ];

    final current = steps[_currentStep];
    final isLast = _currentStep == steps.length - 1;

    return AlertDialog(
      title: Row(
        children: [
          Expanded(
            child: Text(
              l10n.onboardingWelcome,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionSkip),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(current.$1, size: 60, color: AppTheme.primaryRose),
            const SizedBox(height: 16),
            Text(
              current.$2,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              current.$3,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (isLast) ...[
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.telemetryOptInSwitch,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                subtitle: Text(
                  l10n.telemetryOptInSubtitle,
                  style: const TextStyle(fontSize: 12),
                ),
                value: _telemetryOptIn,
                onChanged: (val) => setState(() => _telemetryOptIn = val),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                steps.length,
                (index) => Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index == _currentStep
                        ? AppTheme.primaryRose
                        : Colors.grey.withValues(alpha: 0.35),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (_currentStep > 0)
          TextButton(
            onPressed: () => setState(() => _currentStep--),
            child: Text(l10n.actionPrevious),
          ),
        ElevatedButton(
          onPressed: () {
            if (isLast) {
              Navigator.of(context).pop(_telemetryOptIn);
            } else {
              setState(() => _currentStep++);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryRose,
            foregroundColor: Colors.white,
          ),
          child: Text(isLast ? l10n.actionGetStarted : l10n.actionNext),
        ),
      ],
    );
  }
}
