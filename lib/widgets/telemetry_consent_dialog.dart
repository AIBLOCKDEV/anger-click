import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

class TelemetryConsentDialog extends StatelessWidget {
  const TelemetryConsentDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      icon: const Icon(
        Icons.shield_outlined,
        size: 44,
        color: AppTheme.accentIndigo,
      ),
      title: Text(l10n.upgradeConsentTitle, textAlign: TextAlign.center),
      content: Text(
        l10n.upgradeConsentBody,
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.upgradeConsentDecline),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accentIndigo,
            foregroundColor: Colors.white,
          ),
          child: Text(l10n.upgradeConsentAccept),
        ),
      ],
    );
  }
}
