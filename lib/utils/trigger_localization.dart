import '../l10n/app_localizations.dart';
import '../models/zen_session.dart';

String localizedTriggerLabel(AppLocalizations l10n, String code) {
  return switch (code) {
    'work' => l10n.triggerWork,
    'family' => l10n.triggerFamily,
    'traffic' => l10n.triggerTraffic,
    'money' => l10n.triggerMoney,
    'health' => l10n.triggerHealth,
    'sleep' => l10n.triggerSleep,
    'social' => l10n.triggerSocial,
    'other' => l10n.triggerOther,
    _ => code,
  };
}

String localizedZenPatternLabel(
  AppLocalizations l10n,
  ZenBreathingPattern pattern,
) {
  return switch (pattern) {
    ZenBreathingPattern.box4444 => l10n.zenPatternBox,
    ZenBreathingPattern.calm446 => l10n.zenPatternCalm,
    ZenBreathingPattern.deep478 => l10n.zenPatternDeep,
  };
}
