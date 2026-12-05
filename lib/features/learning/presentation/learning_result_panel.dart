import 'package:chemverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/chemverse_theme.dart';
import 'learning_formatters.dart';

class LearningResultPanel extends StatelessWidget {
  const LearningResultPanel({
    required this.isPersian,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.bestPercentage,
    required this.onBack,
    super.key,
  });

  final bool isPersian;
  final int correctAnswers;
  final int totalQuestions;
  final int bestPercentage;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final safeTotal = totalQuestions < 1 ? 1 : totalQuestions;
    final percent =
        (correctAnswers.clamp(0, safeTotal) / safeTotal * 100).round();
    final accent = percent >= 80
        ? ChemverseTheme.mint
        : (percent >= 50 ? ChemverseTheme.cyan : ChemverseTheme.violet);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.12),
                border: Border.all(
                  color: accent.withValues(alpha: 0.6),
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${learningDigits(percent, isPersian: isPersian)}${isPersian ? '٪' : '%'}',
                    style: TextStyle(
                      color: accent,
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    localization.score,
                    style: TextStyle(color: accent, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              localization.quizCompleted,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              localization.correctAnswersSummary(
                learningDigits(correctAnswers, isPersian: isPersian),
                learningDigits(totalQuestions, isPersian: isPersian),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              localization.bestScoreSummary(
                learningDigits(bestPercentage, isPersian: isPersian),
              ),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).hintColor,
                  ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.replay_rounded),
                label: Text(
                    localization.tryAgain),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
