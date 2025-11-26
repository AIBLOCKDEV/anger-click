import 'package:flutter/material.dart';
import '../services/data_manager.dart';
import '../utils/date_utils.dart' as date_utils;

class GratitudeCard extends StatefulWidget {
  const GratitudeCard({super.key});

  @override
  State<GratitudeCard> createState() => _GratitudeCardState();
}

class _GratitudeCardState extends State<GratitudeCard> {
  final TextEditingController _controller = TextEditingController();
  final DataManager _dataManager = DataManager.instance;
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();
    _loadGratitude();
  }

  void _loadGratitude() {
    final todayStr = date_utils.getFormattedDate(DateTime.now());
    final entry = _dataManager.getGratitudeEntry(todayStr);
    if (entry != null) {
      _controller.text = entry.text;
      _isSaved = true;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final yesterdayStr = date_utils.getFormattedDate(yesterday);
    final yesterdayEntry = _dataManager.getGratitudeEntry(yesterdayStr);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Gratitude Journal',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
            if (yesterdayEntry != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.yellow[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.yellow[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Yesterday you were grateful for:',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.yellow[900],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      yesterdayEntry.text,
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: Colors.yellow[900],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'What are you grateful for today?',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              enabled: !_isSaved,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Write something positive...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaved ? null : _saveGratitude,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isSaved ? Colors.grey : Colors.yellow[600],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(_isSaved ? 'Saved for Today' : "Save Today's Entry"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveGratitude() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      _dataManager.saveGratitudeEntry(text);
      setState(() {
        _isSaved = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gratitude entry saved!')),
      );
    }
  }
}

