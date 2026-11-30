import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

enum IntensityTenAction { gotIt, openCoach, openZen }

class IntensityTenModal extends StatelessWidget {
  const IntensityTenModal({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.intensityTenTitle,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryRose,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.intensityTenSubtitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/cat.jpg',
                height: 190,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 180,
                    alignment: Alignment.center,
                    color: AppTheme.softRose.withValues(alpha: 0.35),
                    child: Text(l10n.intensityTenSmileFallback),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pop(IntensityTenAction.openCoach),
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    label: Text(l10n.intensityTenActionCoach),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pop(IntensityTenAction.openZen),
                    icon: const Icon(Icons.eco, size: 18),
                    label: Text(l10n.intensityTenActionZen),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.of(context).pop(IntensityTenAction.gotIt),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryRose,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(l10n.intensityTenGotIt),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
