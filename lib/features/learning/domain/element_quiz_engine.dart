import 'dart:math';

import '../../periodic_table/domain/element.dart';

enum ElementQuestionKind {
  symbolFromAtomicNumber,
  atomicNumberFromSymbol,
  groupFromSymbol,
  periodFromSymbol,
  blockFromSymbol,
}

class ElementQuizQuestion {
  const ElementQuizQuestion({
    required this.kind,
    required this.element,
    required this.correctAnswer,
    required this.options,
  });

  final ElementQuestionKind kind;
  final ChemicalElement element;
  final String correctAnswer;
  final List<String> options;

  bool isCorrect(String answer) => answer == correctAnswer;
}

/// Builds offline questions exclusively from the validated element catalogue.
/// Distractors are drawn from valid values in the same data model; no
/// scientific property is inferred or fabricated by this class.
class ElementQuizEngine {
  const ElementQuizEngine._();

  static const int minimumQuestions = 1;
  static const int maximumQuestions = 30;
  static const List<ElementQuestionKind> _kindCycle = [
    ElementQuestionKind.symbolFromAtomicNumber,
    ElementQuestionKind.atomicNumberFromSymbol,
    ElementQuestionKind.groupFromSymbol,
    ElementQuestionKind.periodFromSymbol,
    ElementQuestionKind.blockFromSymbol,
  ];

  static List<ElementQuizQuestion> generate(
    Iterable<ChemicalElement> source, {
    int questionCount = 10,
    int? seed,
  }) {
    if (questionCount < minimumQuestions ||
        questionCount > maximumQuestions) {
      throw RangeError.range(
        questionCount,
        minimumQuestions,
        maximumQuestions,
        'questionCount',
      );
    }

    final elements = source.toList(growable: false);
    if (elements.length < 4) {
      throw ArgumentError('At least four element records are required.');
    }
    final uniqueAtomicNumbers = elements
        .map((element) => element.atomicNumber)
        .toSet();
    final uniqueSymbols =
        elements.map((element) => element.symbol).toSet();
    if (uniqueAtomicNumbers.length != elements.length ||
        uniqueSymbols.length != elements.length) {
      throw ArgumentError(
        'Element records must have unique atomic numbers and symbols.',
      );
    }

    final random = Random(seed);
    final pools = <ElementQuestionKind, List<ChemicalElement>>{
      for (final kind in _kindCycle)
        kind: elements.where((element) {
          return kind != ElementQuestionKind.groupFromSymbol ||
              element.group != null;
        }).toList()
          ..shuffle(random),
    };

    final availableKinds = _kindCycle
        .where((kind) => pools[kind]!.isNotEmpty)
        .toList(growable: false);
    if (availableKinds.isEmpty) {
      throw ArgumentError(
        'The supplied element catalogue cannot generate questions.',
      );
    }

    final result = <ElementQuizQuestion>[];
    for (var index = 0; index < questionCount; index++) {
      final kind = availableKinds[index % availableKinds.length];
      final pool = pools[kind]!;
      final element =
          pool[(index ~/ availableKinds.length) % pool.length];
      final correct = _correctValue(kind, element);
      final options = _buildOptions(
        kind: kind,
        correct: correct,
        elements: elements,
        random: random,
      );
      result.add(
        ElementQuizQuestion(
          kind: kind,
          element: element,
          correctAnswer: correct,
          options: List.unmodifiable(options),
        ),
      );
    }

    return List.unmodifiable(result);
  }

  static String _correctValue(
    ElementQuestionKind kind,
    ChemicalElement element,
  ) => switch (kind) {
        ElementQuestionKind.symbolFromAtomicNumber => element.symbol,
        ElementQuestionKind.atomicNumberFromSymbol =>
          element.atomicNumber.toString(),
        ElementQuestionKind.groupFromSymbol => element.group!.toString(),
        ElementQuestionKind.periodFromSymbol => element.period.toString(),
        ElementQuestionKind.blockFromSymbol => element.block,
      };

  static List<String> _buildOptions({
    required ElementQuestionKind kind,
    required String correct,
    required List<ChemicalElement> elements,
    required Random random,
  }) {
    final candidates = switch (kind) {
      ElementQuestionKind.symbolFromAtomicNumber =>
        elements.map((element) => element.symbol).toSet().toList(),
      ElementQuestionKind.atomicNumberFromSymbol =>
        elements.map((element) => element.atomicNumber.toString()).toSet().toList(),
      ElementQuestionKind.groupFromSymbol =>
        List<String>.generate(18, (index) => '${index + 1}'),
      ElementQuestionKind.periodFromSymbol =>
        List<String>.generate(7, (index) => '${index + 1}'),
      ElementQuestionKind.blockFromSymbol => ['s', 'p', 'd', 'f'],
    };

    final uniqueCandidates = candidates.toSet().toList(growable: false);
    if (uniqueCandidates.length < 4 ||
        !uniqueCandidates.contains(correct)) {
      throw ArgumentError(
        'The supplied element catalogue does not contain four distinct answers for $kind.',
      );
    }
    final distractors = uniqueCandidates
        .where((value) => value != correct)
        .toList()
      ..shuffle(random);
    final selected = <String>[correct, ...distractors.take(3)]
      ..shuffle(random);
    return selected;
  }
}
