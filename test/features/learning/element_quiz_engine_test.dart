import 'package:chemverse/features/learning/domain/element_quiz_engine.dart';
import 'package:chemverse/features/periodic_table/domain/element.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_elements.dart';

void main() {
  test('generates the requested number of multiple-choice questions', () {
    final questions = ElementQuizEngine.generate(
      testElements,
      questionCount: 10,
      seed: 41,
    );

    expect(questions, hasLength(10));
    for (final question in questions) {
      expect(question.options, hasLength(4));
      expect(question.options.toSet(), hasLength(4));
      expect(question.options, contains(question.correctAnswer));
      expect(question.isCorrect(question.correctAnswer), isTrue);
      expect(
        question.options.where(question.isCorrect),
        hasLength(1),
      );
    }
  });

  test('same seed produces a reproducible question set', () {
    final first = ElementQuizEngine.generate(testElements, seed: 7);
    final second = ElementQuizEngine.generate(testElements, seed: 7);

    expect(
      first.map((question) => (
        question.kind,
        question.element.atomicNumber,
        question.correctAnswer,
        question.options,
      )).toList(),
      second.map((question) => (
        question.kind,
        question.element.atomicNumber,
        question.correctAnswer,
        question.options,
      )).toList(),
    );
  });

  test('covers all five knowledge areas in a ten-question quiz', () {
    final questions = ElementQuizEngine.generate(
      testElements,
      questionCount: 10,
      seed: 12,
    );

    expect(
      questions.map((question) => question.kind).toSet(),
      ElementQuestionKind.values.toSet(),
    );
  });

  test('group questions only use elements with a declared group', () {
    final questions = ElementQuizEngine.generate(
      testElements,
      questionCount: 20,
      seed: 19,
    );

    for (final question in questions.where(
      (item) => item.kind == ElementQuestionKind.groupFromSymbol,
    )) {
      expect(question.element.group, isNotNull);
      expect(int.parse(question.correctAnswer), inInclusiveRange(1, 18));
    }
  });

  test('omits group questions when the supplied records have no group data', () {
    final fBlockOnly = testElements.take(4).map((element) => ChemicalElement(
          atomicNumber: element.atomicNumber,
          symbol: element.symbol,
          name: element.name,
          nameFa: element.nameFa,
          group: null,
          period: element.period,
          tableRow: element.tableRow,
          tableColumn: element.tableColumn,
          block: 'f',
          category: element.category,
          standardAtomicWeight: element.standardAtomicWeight,
          standardAtomicWeightUncertainty:
              element.standardAtomicWeightUncertainty,
          representativeNuclideMassNumber: element.representativeNuclideMassNumber,
          massSource: element.massSource,
          massSourceUrl: element.massSourceUrl,
          massRetrievedAt: element.massRetrievedAt,
          nuclideNumberSource: element.nuclideNumberSource,
          nuclideNumberSourceUrl: element.nuclideNumberSourceUrl,
          nuclideNumberEditionDate: element.nuclideNumberEditionDate,
        )).toList(growable: false);

    final questions = ElementQuizEngine.generate(
      fBlockOnly,
      questionCount: 5,
      seed: 15,
    );
    expect(questions, hasLength(5));
    expect(
      questions.any((question) =>
          question.kind == ElementQuestionKind.groupFromSymbol),
      isFalse,
    );
  });

  test('rejects duplicated atomic numbers or chemical symbols', () {
    expect(
      () => ElementQuizEngine.generate(
        [...testElements, testElements.first],
        questionCount: 5,
      ),
      throwsArgumentError,
    );
  });

  test('rejects invalid question counts and insufficient catalogues', () {
    expect(
      () => ElementQuizEngine.generate(testElements, questionCount: 0),
      throwsRangeError,
    );
    expect(
      () => ElementQuizEngine.generate(testElements.take(3)),
      throwsArgumentError,
    );
  });
}
