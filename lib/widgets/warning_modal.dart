import 'package:flutter/material.dart';

class WarningModal extends StatelessWidget {
  const WarningModal({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('😠', style: TextStyle(fontSize: 48)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'assets/images/cat.jpg',
              height: 150,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 150,
                  color: Colors.grey[200],
                  child: const Center(child: Text('Smile!')),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'SYSTEM LOCKED!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFFF43F5E),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'You\'ve reached the maximum allowed anger episodes for today.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Please go home and rest. The system will reset tomorrow.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF43F5E),
            foregroundColor: Colors.white,
          ),
          child: const Text('I Understand'),
        ),
      ],
    );
  }
}
