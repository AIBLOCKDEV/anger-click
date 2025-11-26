import 'dart:async';
import 'package:flutter/material.dart';

class ZenModal extends StatefulWidget {
  const ZenModal({super.key});

  @override
  State<ZenModal> createState() => _ZenModalState();
}

class _ZenModalState extends State<ZenModal> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  String _instruction = 'Inhale...';
  Timer? _cycleTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _startCycle();
  }

  void _startCycle() {
    _controller.forward();
    setState(() => _instruction = 'Inhale...');
    
    Timer(const Duration(seconds: 4), () {
      setState(() => _instruction = 'Hold...');
    });
    
    Timer(const Duration(seconds: 8), () {
      setState(() => _instruction = 'Exhale...');
      _controller.reverse();
    });
    
    _cycleTimer = Timer(const Duration(seconds: 14), () {
      _startCycle();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _cycleTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _scaleAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: const BoxDecoration(
                    color: Color(0xFF6366F1),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            _instruction,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 48),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF1F2937),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

