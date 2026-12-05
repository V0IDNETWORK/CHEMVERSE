import 'package:chemverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/chemverse_theme.dart';
import '../../periodic_table/domain/element.dart';
import '../domain/element_quiz_engine.dart';
import 'learning_formatters.dart';

class LearningQuizPanel extends StatelessWidget {
  const LearningQuizPanel({
    required this.isPersian,
    required this.question,
    required this.questionNumber,
    required this.totalQuestions,
    required this.selectedAnswer,
    required this.answerChecked,
    required this.onExit,
    required this.onSelectAnswer,
    required this.onCheckAnswer,
    required this.onNext,
    super.key,
  });

  final bool isPersian;
  final ElementQuizQuestion question;
  final int questionNumber;
  final int totalQuestions;
  final String? selectedAnswer;
  final bool answerChecked;
  final VoidCallback onExit;
  final ValueChanged<String> onSelectAnswer;
  final VoidCallback onCheckAnswer;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final fa = isPersian;
    final localization = AppLocalizations.of(context)!;
    final safeTotal = totalQuestions < 1 ? 1 : totalQuestions;
    final progress =
        ((questionNumber - 1 + (answerChecked ? 1 : 0)) / safeTotal)
            .clamp(0.0, 1.0)
            .toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton.filledTonal(
              tooltip: localization.quizExit,
              onPressed: onExit,
              icon: const Icon(Icons.close_rounded),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: LinearProgressIndicator(value: progress, minHeight: 8),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${learningDigits(questionNumber, isPersian: fa)}/${learningDigits(totalQuestions, isPersian: fa)}',
              textDirection: TextDirection.ltr,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _topicLabel(question.kind, localization),
                  style: const TextStyle(
                    color: ChemverseTheme.cyan,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _prompt(question, localization, fa),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.35,
                      ),
                ),
                const SizedBox(height: 20),
                for (var index = 0; index < question.options.length; index++)
                  _AnswerOption(
                    label: _optionLabel(
                      question.kind,
                      question.options[index],
                      localization,
                      fa,
                    ),
                    marker: String.fromCharCode(65 + index),
                    selected: selectedAnswer == question.options[index],
                    correct: question.options[index] == question.correctAnswer,
                    reveal: answerChecked,
                    onTap: answerChecked
                        ? null
                        : () => onSelectAnswer(question.options[index]),
                  ),
                if (answerChecked) ...[
                  const SizedBox(height: 14),
                  _ExplanationSurface(
                    isCorrect: question.isCorrect(selectedAnswer!),
                    title: question.isCorrect(selectedAnswer!)
                        ? localization.correctAnswer
                        : localization.notQuite,
                    text: _explanation(question, localization, fa),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: answerChecked
                        ? onNext
                        : (selectedAnswer == null ? null : onCheckAnswer),
                    icon: Icon(answerChecked
                        ? (questionNumber == totalQuestions
                            ? Icons.flag_rounded
                            : Icons.arrow_forward_rounded)
                        : Icons.check_rounded),
                    label: Text(
                      answerChecked
                          ? (questionNumber == totalQuestions
                              ? localization.viewResult
                              : localization.nextQuestion)
                          : localization.checkAnswer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

String _topicLabel(
  ElementQuestionKind kind,
  AppLocalizations localization,
) => switch (kind) {
      ElementQuestionKind.symbolFromAtomicNumber => localization.chemicalSymbol,
      ElementQuestionKind.atomicNumberFromSymbol => localization.atomicNumber,
      ElementQuestionKind.groupFromSymbol => localization.periodicGroup,
      ElementQuestionKind.periodFromSymbol => localization.period,
      ElementQuestionKind.blockFromSymbol => localization.elementBlock,
    };

String _prompt(
  ElementQuizQuestion question,
  AppLocalizations localization,
  bool isPersian,
) {
  final element = question.element;
  final elementName = element.displayName(persian: isPersian);
  return switch (question.kind) {
    ElementQuestionKind.symbolFromAtomicNumber =>
      localization.quizPromptSymbolFromAtomicNumber(
        learningDigits(element.atomicNumber, isPersian: isPersian),
      ),
    ElementQuestionKind.atomicNumberFromSymbol =>
      localization.quizPromptAtomicNumberFromSymbol(
        element.symbol,
        elementName,
      ),
    ElementQuestionKind.groupFromSymbol =>
      localization.quizPromptGroupFromSymbol(elementName, element.symbol),
    ElementQuestionKind.periodFromSymbol =>
      localization.quizPromptPeriodFromSymbol(elementName, element.symbol),
    ElementQuestionKind.blockFromSymbol =>
      localization.quizPromptBlockFromSymbol(elementName, element.symbol),
  };
}

String _optionLabel(
  ElementQuestionKind kind,
  String value,
  AppLocalizations localization,
  bool isPersian,
) {
  if (kind == ElementQuestionKind.blockFromSymbol) {
    return localization.quizOptionBlock(value.toUpperCase());
  }
  return learningDigits(value, isPersian: isPersian);
}

String _explanation(
  ElementQuizQuestion question,
  AppLocalizations localization,
  bool isPersian,
) {
  final element = question.element;
  return switch (question.kind) {
    ElementQuestionKind.symbolFromAtomicNumber =>
      localization.quizExplanationSymbolFromAtomicNumber(
        element.symbol,
        learningDigits(element.atomicNumber, isPersian: isPersian),
        element.displayName(persian: isPersian),
      ),
    ElementQuestionKind.atomicNumberFromSymbol =>
      localization.quizExplanationAtomicNumberFromSymbol(
        element.symbol,
        learningDigits(element.atomicNumber, isPersian: isPersian),
      ),
    ElementQuestionKind.groupFromSymbol =>
      localization.quizExplanationGroupFromSymbol(
        element.symbol,
        element.group == null
            ? localization.notAvailable
            : learningDigits(element.group!, isPersian: isPersian),
      ),
    ElementQuestionKind.periodFromSymbol =>
      localization.quizExplanationPeriodFromSymbol(
        element.symbol,
        learningDigits(element.period, isPersian: isPersian),
      ),
    ElementQuestionKind.blockFromSymbol =>
      localization.quizExplanationBlockFromSymbol(
        element.symbol,
        element.block.toUpperCase(),
      ),
  };
}

class _AnswerOption extends StatelessWidget {
  const _AnswerOption({
    required this.label,
    required this.marker,
    required this.selected,
    required this.correct,
    required this.reveal,
    required this.onTap,
  });

  final String label;
  final String marker;
  final bool selected;
  final bool correct;
  final bool reveal;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final highlight = reveal && correct
        ? ChemverseTheme.mint
        : (reveal && selected ? theme.colorScheme.error : ChemverseTheme.cyan);
    final active = selected || (reveal && correct);
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: active
            ? highlight.withValues(alpha: 0.10)
            : theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: active
                    ? highlight.withValues(alpha: 0.65)
                    : theme.colorScheme.outlineVariant,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: active
                      ? highlight.withValues(alpha: 0.18)
                      : theme.colorScheme.surfaceContainerHighest,
                  foregroundColor:
                      active ? highlight : theme.colorScheme.onSurface,
                  child: Text(marker,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (reveal && correct)
                  const Icon(Icons.check_circle_rounded,
                      color: ChemverseTheme.mint)
                else if (reveal && selected)
                  Icon(Icons.cancel_rounded, color: theme.colorScheme.error),
                if (!reveal && selected)
                  const Icon(Icons.radio_button_checked_rounded,
                      color: ChemverseTheme.cyan),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExplanationSurface extends StatelessWidget {
  const _ExplanationSurface({
    required this.isCorrect,
    required this.title,
    required this.text,
  });
  final bool isCorrect;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = isCorrect ? ChemverseTheme.mint : Theme.of(context).colorScheme.error;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.38)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCorrect ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                color: color,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }
}
