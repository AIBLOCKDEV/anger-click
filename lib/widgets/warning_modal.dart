import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

enum CooldownAction { openZen, logAnyway, dismiss }

class WarningModal extends StatelessWidget {
  const WarningModal({
    super.key,
    required this.todayCount,
    required this.dailyGoal,
  });

  final int todayCount;
  final int dailyGoal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Column(
        children: [
          const Icon(
            Icons.pause_circle_filled,
            size: 52,
            color: AppTheme.primaryRose,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.cooldownTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryRose,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              'assets/images/cat.jpg',
              height: 140,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 120,
                  alignment: Alignment.center,
                  color: AppTheme.softRose.withValues(alpha: 0.35),
                  child: Text(l10n.intensityTenSmileFallback),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.cooldownBody(todayCount, dailyGoal),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(CooldownAction.logAnyway),
          child: Text(l10n.cooldownLogAnyway),
        ),
        ElevatedButton.icon(
          onPressed: () => Navigator.of(context).pop(CooldownAction.openZen),
          icon: const Icon(Icons.eco),
          label: Text(l10n.cooldownOpenZen),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accentIndigo,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}
