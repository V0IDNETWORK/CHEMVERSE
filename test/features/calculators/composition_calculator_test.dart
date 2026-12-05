import 'package:chemverse/features/calculators/domain/composition_calculator.dart';
import 'package:chemverse/features/calculators/domain/molar_mass_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_elements.dart';

void main() {
  late CompositionCalculator calculator;

  setUp(() {
    calculator = CompositionCalculator(
      elements: testElements,
      molarMassCalculator: MolarMassCalculator(testElements),
    );
  });

  test('calculates theoretical mass percentages for water', () {
    final result = calculator.percentageComposition('H2O');
    expect(result['H'], closeTo(11.19, 0.02));
    expect(result['O'], closeTo(88.81, 0.02));
    expect(result.values.reduce((a, b) => a + b), closeTo(100, 1e-9));
  });

  test('infers simplest formula CH2O from rounded mass percentages', () {
    final result = calculator.empiricalFormulaFromMassPercentages({
      'C': 40,
      'H': 6.7,
      'O': 53.3,
    });
    expect(result.formula, 'CH2O');
    expect(result.multiplier, 1);
  });

  test('infers Fe2O3 from iron and oxygen mass percentages', () {
    final result = calculator.empiricalFormulaFromMassPercentages({
      'Fe': 69.9,
      'O': 30.1,
    });
    expect(result.formula, 'Fe2O3');
    expect(result.multiplier, 2);
  });

  test('derives a molecular formula from empirical formula and molar mass', () {
    final result = calculator.molecularFormulaFromEmpirical(
      empiricalFormula: 'CH2O',
      molecularMolarMassGPerMol: 180.16,
    );
    expect(result.formula, 'C6H12O6');
    expect(result.multiplier, 6);
    expect(result.massRatio, closeTo(6, 0.002));
  });

  test('rejects a molecular mass that is not a supported integer multiple', () {
    expect(
      () => calculator.molecularFormulaFromEmpirical(
        empiricalFormula: 'CH2O',
        molecularMolarMassGPerMol: 100,
      ),
      throwsArgumentError,
    );
  });

  test('requires a complete percentage total near 100 percent', () {
    expect(
      () => calculator.empiricalFormulaFromMassPercentages({
        'C': 40,
        'H': 6.7,
        'O': 40,
      }),
      throwsArgumentError,
    );
  });

  test('rejects missing standard atomic weight rather than using mass number', () {
    expect(
      () => calculator.empiricalFormulaFromMassPercentages({
        'Tc': 50,
        'O': 50,
      }),
      throwsA(isA<Exception>()),
    );
  });
}
