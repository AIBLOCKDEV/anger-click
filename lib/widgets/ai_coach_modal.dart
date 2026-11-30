import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/coach_models.dart';
import '../models/rage_episode.dart';
import '../models/zen_session.dart';
import '../services/anger_click_controller.dart';
import '../theme/app_theme.dart';
import '../utils/trigger_localization.dart';

class AiCoachModal extends StatefulWidget {
  const AiCoachModal({
    super.key,
    required this.controller,
    required this.episode,
  });

  final AngerClickController controller;
  final RageEpisode episode;

  @override
  State<AiCoachModal> createState() => _AiCoachModalState();
}

class _AiCoachModalState extends State<AiCoachModal> {
  Future<CoachAdvice>? _adviceFuture;
  String? _loadedLocale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = Localizations.localeOf(context).languageCode;
    if (_adviceFuture == null || _loadedLocale != lang) {
      _loadedLocale = lang;
      _adviceFuture = widget.controller.adviseForEpisode(
        widget.episode,
        languageCode: lang,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: FutureBuilder<CoachAdvice>(
          future: _adviceFuture,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final advice = snapshot.data!;
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome,
                        color: AppTheme.accentIndigo,
                        size: 26,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.coachTitle,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              l10n.coachSubtitle,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    advice.headline,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryRose,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.coachPatternLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(advice.patternObservation),
                  const SizedBox(height: 12),
                  Text(
                    l10n.coachActionLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(advice.immediateAction),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(l10n.actionClose),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            final ZenBreathingPattern pattern =
                                advice.recommendedZenPattern;
                            Navigator.of(context).pop(pattern);
                          },
                          icon: const Icon(Icons.eco, size: 18),
                          label: Text(
                            '${l10n.coachTryZen} (${localizedZenPatternLabel(l10n, advice.recommendedZenPattern)})',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentIndigo,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
