import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../models/zen_session.dart';
import '../theme/app_theme.dart';
import '../utils/trigger_localization.dart';

class ZenSessionResult {
  final ZenBreathingPattern pattern;
  final int durationSeconds;
  final int completedCycles;

  const ZenSessionResult({
    required this.pattern,
    required this.durationSeconds,
    required this.completedCycles,
  });
}

enum _ZenPhase { inhale, hold, exhale, restHold }

class ZenModal extends StatefulWidget {
  const ZenModal({
    super.key,
    this.initialPattern = ZenBreathingPattern.calm446,
  });

  final ZenBreathingPattern initialPattern;

  @override
  State<ZenModal> createState() => _ZenModalState();
}

class _ZenModalState extends State<ZenModal>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  late ZenBreathingPattern _pattern;

  Timer? _ticker;
  _ZenPhase _phase = _ZenPhase.inhale;
  int _phaseSecondRemaining = 0;
  int _totalElapsedSeconds = 0;
  int _completedCycles = 0;

  @override
  void initState() {
    super.initState();
    _pattern = widget.initialPattern;
    _animController = AnimationController(
      duration: Duration(seconds: _pattern.inhaleSec),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.45).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
    _enterPhase(_ZenPhase.inhale, haptic: false);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void _selectPattern(ZenBreathingPattern nextPattern) {
    if (_pattern == nextPattern) return;
    setState(() {
      _pattern = nextPattern;
      _enterPhase(_ZenPhase.inhale, haptic: false);
    });
  }

  void _enterPhase(_ZenPhase phase, {bool haptic = true}) {
    _phase = phase;
    if (haptic) {
      HapticFeedback.selectionClick();
    }
    switch (phase) {
      case _ZenPhase.inhale:
        _phaseSecondRemaining = _pattern.inhaleSec;
        _animController.duration = Duration(seconds: _pattern.inhaleSec);
        _animController.forward(from: 0);
      case _ZenPhase.hold:
        _phaseSecondRemaining = _pattern.holdSec;
        _animController.value = 1.0;
      case _ZenPhase.exhale:
        _phaseSecondRemaining = _pattern.exhaleSec;
        _animController.duration = Duration(seconds: _pattern.exhaleSec);
        _animController.reverse(from: 1.0);
      case _ZenPhase.restHold:
        _phaseSecondRemaining = _pattern.restHoldSec;
        _animController.value = 0.0;
    }
  }

  void _onTick() {
    if (!mounted) return;
    setState(() {
      _totalElapsedSeconds++;
      if (_phaseSecondRemaining > 1) {
        _phaseSecondRemaining--;
        return;
      }

      switch (_phase) {
        case _ZenPhase.inhale:
          if (_pattern.holdSec > 0) {
            _enterPhase(_ZenPhase.hold);
          } else {
            _enterPhase(_ZenPhase.exhale);
          }
        case _ZenPhase.hold:
          _enterPhase(_ZenPhase.exhale);
        case _ZenPhase.exhale:
          if (_pattern.restHoldSec > 0) {
            _enterPhase(_ZenPhase.restHold);
          } else {
            _completedCycles++;
            _enterPhase(_ZenPhase.inhale);
          }
        case _ZenPhase.restHold:
          _completedCycles++;
          _enterPhase(_ZenPhase.inhale);
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _ticker = null;
    _animController.dispose();
    super.dispose();
  }

  String _phaseLabel(AppLocalizations l10n) {
    return switch (_phase) {
      _ZenPhase.inhale => l10n.zenInhale,
      _ZenPhase.hold || _ZenPhase.restHold => l10n.zenHold,
      _ZenPhase.exhale => l10n.zenExhale,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: ZenBreathingPattern.values.map((p) {
              final selected = p == _pattern;
              return ChoiceChip(
                label: Text(localizedZenPatternLabel(l10n, p)),
                selected: selected,
                onSelected: (_) => _selectPattern(p),
                selectedColor: AppTheme.accentIndigo,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 36),
          AnimatedBuilder(
            animation: _scaleAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: child,
              );
            },
            child: Container(
              width: 140,
              height: 140,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppTheme.accentIndigo,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$_phaseSecondRemaining',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            _phaseLabel(l10n),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.zenCyclesCompleted(_completedCycles),
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(
              ZenSessionResult(
                pattern: _pattern,
                durationSeconds: _totalElapsedSeconds,
                completedCycles: _completedCycles,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF1F2937),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
            ),
            child: Text(l10n.actionClose),
          ),
        ],
      ),
    );
  }
}
