import 'package:flutter/material.dart';
import '../services/data_manager.dart';
import '../models/rage_episode.dart';
import 'package:intl/intl.dart';
import 'ai_coach_modal.dart';

class HistorySection extends StatelessWidget {
  const HistorySection({super.key});

  @override
  Widget build(BuildContext context) {
    final dataManager = DataManager.instance;
    final history = dataManager.appState.history;

    if (history.isEmpty) {
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: Text('No records yet'),
          ),
        ),
      );
    }

    final sortedHistory = List<RageEpisode>.from(history)
      ..sort((a, b) =>
          DateTime.parse(b.timestamp).compareTo(DateTime.parse(a.timestamp)));

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent History',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 400,
              child: ListView.builder(
                itemCount:
                    sortedHistory.length > 10 ? 10 : sortedHistory.length,
                itemBuilder: (context, index) {
                  final entry = sortedHistory[index];
                  return _buildHistoryItem(context, entry);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(BuildContext context, RageEpisode entry) {
    final date = DateTime.parse(entry.timestamp);
    final dateFormat = DateFormat('MM/dd/yyyy');
    final timeFormat = DateFormat('HH:mm');

    Color intensityColor;
    if (entry.intensity <= 3) {
      intensityColor = Colors.green;
    } else if (entry.intensity <= 6) {
      intensityColor = Colors.yellow;
    } else if (entry.intensity <= 8) {
      intensityColor = Colors.orange;
    } else {
      intensityColor = Colors.red;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Row(
          children: [
            Text(dateFormat.format(date)),
            const SizedBox(width: 8),
            Text(
              timeFormat.format(date),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: entry.intensity >= 7
            ? IconButton(
                icon: const Text('✨', style: TextStyle(fontSize: 20)),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => const AiCoachModal(),
                  );
                },
                tooltip: 'Get AI Advice',
              )
            : null,
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  width: 60,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: entry.intensity / 10,
                    child: Container(
                      decoration: BoxDecoration(
                        color: intensityColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text('${entry.intensity}/10'),
              ],
            ),
            if (entry.notes != null && entry.notes!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(entry.notes!),
            ],
            if (entry.tags != null && entry.tags!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                children: entry.tags!.map((tag) {
                  return Chip(
                    label: Text(tag, style: const TextStyle(fontSize: 10)),
                    backgroundColor: Colors.indigo[100],
                    labelStyle: const TextStyle(color: Colors.indigo),
                    padding: EdgeInsets.zero,
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
