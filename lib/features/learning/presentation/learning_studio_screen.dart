import 'dart:async';

import 'package:chemverse/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/section_heading.dart';
import '../../periodic_table/data/element_providers.dart';
import '../../periodic_table/domain/element.dart';
import '../data/learning_progress_provider.dart';
import '../data/learning_progress_store.dart';
import '../domain/element_quiz_engine.dart';
import 'learning_flashcards_panel.dart';
import 'learning_home_panel.dart';
import 'learning_quiz_panel.dart';
import 'learning_result_panel.dart';

class LearningStudioScreen extends ConsumerStatefulWidget {
  const LearningStudioScreen({
    this.onToggleLocale,
    this.onToggleTheme,
    super.key,
  });

  final VoidCallback? onToggleLocale;
  final VoidCallback? onToggleTheme;

  @override
  ConsumerState<LearningStudioScreen> createState() =>
      _LearningStudioScreenState();
}

enum _LearningMode { home, quiz, flashcards, result }

class _LearningStudioScreenState extends ConsumerState<LearningStudioScreen> {
  _LearningMode _mode = _LearningMode.home;
  int _questionCount = 10;
  int _questionIndex = 0;
  int _correctCount = 0;
  String? _selectedAnswer;
  bool _answerChecked = false;
  List<ElementQuizQuestion> _questions = const [];
  List<ChemicalElement> _flashcards = const [];
  int _flashcardIndex = 0;
  bool _flashcardRevealed = false;
  LearningProgress _progress = const LearningProgress.empty();

  @override
  void initState() {
    super.initState();
    unawaited(_restoreProgress());
  }

  Future<void> _restoreProgress() async {
    final progress = await ref.read(learningProgressStoreProvider).read();
    if (mounted) setState(() => _progress = progress);
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final isPersian = Localizations.localeOf(context).languageCode == 'fa';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final elementsValue = ref.watch(elementsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(localization.learningStudio),
        actions: [
          IconButton(
            tooltip: isPersian
                ? localization.switchToEnglish
                : localization.switchToPersian,
            onPressed: widget.onToggleLocale,
            icon: const Icon(Icons.translate_rounded),
          ),
          IconButton(
            tooltip: isDark
                ? localization.switchToLightTheme
                : localization.switchToDarkTheme,
            onPressed: widget.onToggleTheme,
            icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: elementsValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => const _LearningError(),
        data: (elements) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeading(
                    title: localization.academy,
                    subtitle: localization.learningStudioSubtitle,
                  ),
                  const SizedBox(height: 18),
                  _buildModeContent(elements, isPersian),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModeContent(
    List<ChemicalElement> elements,
    bool isPersian,
  ) => switch (_mode) {
        _LearningMode.home => LearningHomePanel(
            isPersian: isPersian,
            elementCount: elements.length,
            questionCount: _questionCount,
            bestPercentage: _progress.bestPercentage,
            completedQuizzes: _progress.completedQuizzes,
            onQuestionCountChanged: (value) =>
                setState(() => _questionCount = value),
            onStartQuiz: () => _startQuiz(elements),
            onStartFlashcards: () => _startFlashcards(elements),
          ),
        _LearningMode.quiz => LearningQuizPanel(
            isPersian: isPersian,
            question: _questions[_questionIndex],
            questionNumber: _questionIndex + 1,
            totalQuestions: _questions.length,
            selectedAnswer: _selectedAnswer,
            answerChecked: _answerChecked,
            onExit: () => setState(() => _mode = _LearningMode.home),
            onSelectAnswer: (answer) =>
                setState(() => _selectedAnswer = answer),
            onCheckAnswer: _checkAnswer,
            onNext: _nextQuestion,
          ),
        _LearningMode.flashcards => LearningFlashcardsPanel(
            isPersian: isPersian,
            element: _flashcards[_flashcardIndex],
            cardNumber: _flashcardIndex + 1,
            totalCards: _flashcards.length,
            revealed: _flashcardRevealed,
            onBack: () => setState(() => _mode = _LearningMode.home),
            onReveal: () => setState(
              () => _flashcardRevealed = !_flashcardRevealed,
            ),
            onPrevious: () => _moveFlashcard(-1),
            onNext: () => _moveFlashcard(1),
          ),
        _LearningMode.result => LearningResultPanel(
            isPersian: isPersian,
            correctAnswers: _correctCount,
            totalQuestions: _questions.length,
            bestPercentage: _progress.bestPercentage,
            onBack: () => setState(() => _mode = _LearningMode.home),
          ),
      };

  void _startQuiz(List<ChemicalElement> elements) {
    try {
      final questions = ElementQuizEngine.generate(
        elements,
        questionCount: _questionCount,
        seed: DateTime.now().microsecondsSinceEpoch,
      );
      setState(() {
        _questions = questions;
        _questionIndex = 0;
        _correctCount = 0;
        _selectedAnswer = null;
        _answerChecked = false;
        _mode = _LearningMode.quiz;
      });
    } on RangeError {
      _showLearningMessage(
        AppLocalizations.of(context)!.quizGenerationFailed,
      );
    } on ArgumentError {
      _showLearningMessage(
        AppLocalizations.of(context)!.quizGenerationFailed,
      );
    }
  }

  void _checkAnswer() {
    final question = _questions[_questionIndex];
    final answer = _selectedAnswer;
    if (answer == null || _answerChecked) return;
    setState(() {
      _answerChecked = true;
      if (question.isCorrect(answer)) _correctCount++;
    });
  }

  void _nextQuestion() {
    if (!_answerChecked) return;
    if (_questionIndex == _questions.length - 1) {
      setState(() => _mode = _LearningMode.result);
      unawaited(_recordProgress());
      return;
    }
    setState(() {
      _questionIndex++;
      _selectedAnswer = null;
      _answerChecked = false;
    });
  }

  Future<void> _recordProgress() async {
    if (_questions.isEmpty) return;
    final percentage = (_correctCount / _questions.length * 100).round();
    final progress = await ref
        .read(learningProgressStoreProvider)
        .recordResult(percentage);
    if (mounted) setState(() => _progress = progress);
  }

  void _startFlashcards(List<ChemicalElement> elements) {
    if (elements.isEmpty) {
      _showLearningMessage(
        AppLocalizations.of(context)!.learningCatalogueUnavailable,
      );
      return;
    }
    final deck = elements.toList()..shuffle();
    setState(() {
      _flashcards = deck;
      _flashcardIndex = 0;
      _flashcardRevealed = false;
      _mode = _LearningMode.flashcards;
    });
  }

  void _showLearningMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _moveFlashcard(int direction) {
    if (_flashcards.isEmpty) return;
    setState(() {
      _flashcardIndex = direction > 0 &&
              _flashcardIndex == _flashcards.length - 1
          ? 0
          : (_flashcardIndex + direction)
              .clamp(0, _flashcards.length - 1)
              .toInt();
      _flashcardRevealed = false;
    });
  }
}

class _LearningError extends StatelessWidget {
  const _LearningError();

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.storage_rounded, size: 40),
            const SizedBox(height: 12),
            Text(localization.learningDatasetError),
          ],
        ),
      ),
    );
  }
}
