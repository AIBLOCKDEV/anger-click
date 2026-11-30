import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

class ResetDecision {
  final bool confirmed;
  final bool deleteCloudData;

  const ResetDecision({
    required this.confirmed,
    required this.deleteCloudData,
  });
}

class ResetModal extends StatefulWidget {
  const ResetModal({super.key, required this.hasTelemetryCohort});

  final bool hasTelemetryCohort;

  @override
  State<ResetModal> createState() => _ResetModalState();
}

class _ResetModalState extends State<ResetModal> {
  bool _deleteCloud = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      icon: const Icon(Icons.delete_forever_outlined, size: 48, color: Colors.red),
      title: Text(l10n.resetModalTitle, textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.resetModalBody,
            textAlign: TextAlign.center,
          ),
          if (widget.hasTelemetryCohort) ...[
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _deleteCloud,
              onChanged: (v) => setState(() => _deleteCloud = v ?? false),
              title: Text(
                l10n.resetDeleteCloudCheckbox,
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(
            const ResetDecision(confirmed: false, deleteCloudData: false),
          ),
          child: Text(l10n.actionCancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(
            ResetDecision(confirmed: true, deleteCloudData: _deleteCloud),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade600,
            foregroundColor: Colors.white,
          ),
          child: Text(l10n.resetConfirm),
        ),
      ],
    );
  }
}
