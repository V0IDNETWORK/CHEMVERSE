import 'package:chemverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/chemverse_theme.dart';
import 'learning_formatters.dart';

class LearningHomePanel extends StatelessWidget {
  const LearningHomePanel({
    required this.isPersian,
    required this.elementCount,
    required this.questionCount,
    required this.bestPercentage,
    required this.completedQuizzes,
    required this.onQuestionCountChanged,
    required this.onStartQuiz,
    required this.onStartFlashcards,
    super.key,
  });

  final bool isPersian;
  final int elementCount;
  final int questionCount;
  final int bestPercentage;
  final int completedQuizzes;
  final ValueChanged<int> onQuestionCountChanged;
  final VoidCallback onStartQuiz;
  final VoidCallback onStartFlashcards;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFF14243A), Color(0xFF171B35)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: ChemverseTheme.cyan.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    color: ChemverseTheme.cyan,
                  ),
                  const SizedBox(width: 9),
                  Text(
                    localization.learningHeroKicker,
                    style: const TextStyle(
                      color: ChemverseTheme.cyan,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                localization.learningHeroTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                localization.learningHeroDescription,
                style: const TextStyle(
                  color: Color(0xFFB7C4D9),
                  height: 1.55,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _ProgressMetric(
                icon: Icons.emoji_events_outlined,
                value:
                    '${learningDigits(bestPercentage, isPersian: isPersian)}${isPersian ? '٪' : '%'}',
                label: localization.bestScore,
                accent: ChemverseTheme.mint,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ProgressMetric(
                icon: Icons.history_rounded,
                value: learningDigits(
                  completedQuizzes,
                  isPersian: isPersian,
                ),
                label: localization.completedQuizzes,
                accent: ChemverseTheme.violet,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < 560 ? 1 : 2;
            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: columns == 1 ? 1.4 : 1.6,
              children: [
                _StudyModeCard(
                  icon: Icons.quiz_rounded,
                  accent: ChemverseTheme.violet,
                  title: localization.elementQuiz,
                  description: localization.quizDescription,
                  action: localization.startQuiz,
                  onTap: onStartQuiz,
                ),
                _StudyModeCard(
                  icon: Icons.style_rounded,
                  accent: ChemverseTheme.cyan,
                  title: localization.elementFlashcards,
                  description: localization.flashcardsDescription,
                  action: localization.startReview,
                  onTap: onStartFlashcards,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localization.questionCount,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 10),
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: 5,
                      label: Text(
                        learningDigits(5, isPersian: isPersian),
                      ),
                    ),
                    ButtonSegment(
                      value: 10,
                      label: Text(
                        learningDigits(10, isPersian: isPersian),
                      ),
                    ),
                    ButtonSegment(
                      value: 20,
                      label: Text(
                        learningDigits(20, isPersian: isPersian),
                      ),
                    ),
                  ],
                  selected: {questionCount},
                  onSelectionChanged: (selection) =>
                      onQuestionCountChanged(selection.first),
                ),
                const SizedBox(height: 8),
                Text(
                  localization.questionTopicsDescription,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).hintColor,
                      ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _DatasetFootnote(
          isPersian: isPersian,
          elementCount: elementCount,
        ),
      ],
    );
  }
}

class _StudyModeCard extends StatelessWidget {
  const _StudyModeCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.description,
    required this.action,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String description;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: accent),
              ),
              const Spacer(),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 5),
              Text(
                description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).hintColor,
                      height: 1.4,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      action,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: accent,
                    size: 17,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DatasetFootnote extends StatelessWidget {
  const _DatasetFootnote({
    required this.isPersian,
    required this.elementCount,
  });

  final bool isPersian;
  final int elementCount;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final localizedCount = learningDigits(
      elementCount,
      isPersian: isPersian,
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_outlined,
            color: ChemverseTheme.mint,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              localization.datasetPracticeBasis(localizedCount),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    height: 1.5,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressMetric extends StatelessWidget {
  const _ProgressMetric({
    required this.icon,
    required this.value,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        child: Row(
          children: [
            Icon(icon, color: accent, size: 22),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).hintColor,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
