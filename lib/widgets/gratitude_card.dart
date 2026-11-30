import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/gratitude_entry.dart';
import '../theme/app_theme.dart';

class GratitudeCard extends StatefulWidget {
  const GratitudeCard({
    super.key,
    required this.todayEntry,
    required this.yesterdayEntry,
    required this.pastEntries,
    required this.onSave,
    this.resetVersion = 0,
  });

  final GratitudeEntry? todayEntry;
  final GratitudeEntry? yesterdayEntry;
  final List<GratitudeEntry> pastEntries;
  final ValueChanged<String> onSave;
  final int resetVersion;

  @override
  State<GratitudeCard> createState() => _GratitudeCardState();
}

class _GratitudeCardState extends State<GratitudeCard> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _syncFromProps();
  }

  @override
  void didUpdateWidget(covariant GratitudeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetVersion != widget.resetVersion ||
        oldWidget.todayEntry?.text != widget.todayEntry?.text ||
        oldWidget.todayEntry?.id != widget.todayEntry?.id) {
      _syncFromProps();
    }
  }

  void _syncFromProps() {
    final incoming = widget.todayEntry?.text ?? '';
    if (_controller.text != incoming) {
      _controller.text = incoming;
    }
    if (incoming.isEmpty && _focusNode.hasFocus) {
      _focusNode.unfocus();
    }
    _dirty = false;
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _showPastEntriesSheet() {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.gratitudeTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (widget.pastEntries.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: Text(l10n.noPastGratitude)),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: widget.pastEntries.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (_, index) {
                        final item = widget.pastEntries[index];
                        return ListTile(
                          title: Text(item.text),
                          subtitle: Text(item.localDate),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasToday = widget.todayEntry != null;
    final buttonLabel =
        hasToday ? l10n.updateTodayEntry : l10n.saveTodayEntry;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l10n.gratitudeTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _showPastEntriesSheet,
                  child: Text(l10n.viewPastGratitude),
                ),
              ],
            ),
            if (widget.yesterdayEntry != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.yesterdayGratitudeLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.yesterdayEntry!.text,
                      style: const TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              l10n.todayGratitudePrompt,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              minLines: 2,
              maxLines: 3,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _focusNode.unfocus(),
              onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
              onChanged: (_) => setState(() => _dirty = true),
              decoration: InputDecoration(
                hintText: l10n.gratitudeHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _controller.text.trim().isEmpty || (hasToday && !_dirty)
                    ? null
                    : () {
                        final text = _controller.text.trim();
                        if (text.isEmpty) return;
                        FocusManager.instance.primaryFocus?.unfocus();
                        widget.onSave(text);
                        setState(() => _dirty = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.gratitudeSavedSnack)),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentIndigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(buttonLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
