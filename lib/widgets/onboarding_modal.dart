import 'package:flutter/material.dart';
import '../services/data_manager.dart';

class OnboardingModal extends StatefulWidget {
  const OnboardingModal({super.key});

  @override
  State<OnboardingModal> createState() => _OnboardingModalState();
}

class _OnboardingModalState extends State<OnboardingModal> {
  int _currentStep = 0;
  final List<Map<String, dynamic>> _steps = [
    {
      'icon': Icons.bolt,
      'title': 'Log Your Episodes',
      'description': 'Press the red button whenever you feel angry. Add notes and triggers to better understand your patterns.',
    },
    {
      'icon': Icons.show_chart,
      'title': 'Visualize Your Progress',
      'description': 'See your trends on the charts and keep your streak of days under control to level up.',
    },
    {
      'icon': Icons.eco,
      'title': 'Use the Tools',
      'description': 'Use "Zen Mode" to calm down with breathing exercises and the gratitude journal to focus on the positive.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Welcome to AngerClick!'),
          TextButton(
            onPressed: _finish,
            child: const Text('Skip'),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _steps[_currentStep]['icon'] as IconData,
            size: 64,
            color: const Color(0xFFF43F5E),
          ),
          const SizedBox(height: 16),
          Text(
            _steps[_currentStep]['title'] as String,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _steps[_currentStep]['description'] as String,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _steps.length,
              (index) => Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: index == _currentStep
                      ? const Color(0xFFF43F5E)
                      : Colors.grey[300],
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        if (_currentStep > 0)
          TextButton(
            onPressed: _prev,
            child: const Text('Previous'),
          ),
        const Spacer(),
        ElevatedButton(
          onPressed: _currentStep == _steps.length - 1 ? _finish : _next,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF43F5E),
            foregroundColor: Colors.white,
          ),
          child: Text(_currentStep == _steps.length - 1 ? 'Get Started' : 'Next'),
        ),
      ],
    );
  }

  void _next() {
    setState(() {
      _currentStep++;
    });
  }

  void _prev() {
    setState(() {
      _currentStep--;
    });
  }

  void _finish() {
    DataManager.instance.completeOnboarding();
    Navigator.pop(context);
  }
}

