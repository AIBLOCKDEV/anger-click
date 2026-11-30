import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/coach_models.dart';
import '../theme/app_theme.dart';

class PatternInsightCard extends StatelessWidget {
  const PatternInsightCard({
    super.key,
    required this.insight,
    required this.onDismiss,
  });

  final PatternInsight insight;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      color: AppTheme.accentIndigo.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.insights, color: AppTheme.accentIndigo, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.insightTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(insight.summaryText),
                ],
              ),
            ),
            TextButton(
              onPressed: onDismiss,
              child: Text(l10n.insightDismiss),
            ),
          ],
        ),
      ),
    );
  }
}
