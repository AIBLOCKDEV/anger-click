import 'package:flutter/material.dart';
import 'dart:async';

class AiCoachModal extends StatefulWidget {
  const AiCoachModal({super.key});

  @override
  State<AiCoachModal> createState() => _AiCoachModalState();
}

class _AiCoachModalState extends State<AiCoachModal> {
  bool _isLoading = true;
  String? _response;

  @override
  void initState() {
    super.initState();
    _generateResponse();
  }

  void _generateResponse() {
    // Simulate AI thinking time
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _response = _getMockResponse();
        });
      }
    });
  }

  String _getMockResponse() {
    final responses = [
      "It seems like you're feeling overwhelmed. Try taking 5 deep breaths and stepping away from the situation for a moment.",
      "Anger often masks other emotions like sadness or fear. Ask yourself: what is really bothering me right now?",
      "Remember that this feeling is temporary. You have handled difficult situations before, and you can handle this one too.",
      "Physical movement can help release built-up tension. Try a quick walk or some stretching exercises.",
      "Write down exactly what triggered this feeling. Sometimes seeing it on paper makes it feel more manageable."
    ];
    return responses[DateTime.now().millisecond % responses.length];
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Text('✨', style: TextStyle(fontSize: 24)),
                SizedBox(width: 8),
                Text(
                  'AI-Powered Advice',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              constraints: const BoxConstraints(minHeight: 100, maxHeight: 300),
              child: _isLoading
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFFF43F5E)),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Your AI coach is thinking...',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      child: Text(
                        _response ?? '',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF374151),
                          height: 1.5,
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF43F5E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
