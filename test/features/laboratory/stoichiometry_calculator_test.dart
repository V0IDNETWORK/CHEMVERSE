import 'package:chemverse/features/calculators/domain/molar_mass_calculator.dart';
import 'package:chemverse/features/equation_balancer/domain/equation_balancer.dart';
import 'package:chemverse/features/laboratory/domain/stoichiometry_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_elements.dart';

void main() {
  test('finds limiting reagent and theoretical water yield', () {
    final balanced = ChemicalEquationBalancer(testElements).balance('H2 + O2 -> H2O');
    final calculator = StoichiometryCalculator(MolarMassCalculator(testElements));
    final result = calculator.calculate(
      balancedReaction: balanced,
      reactantMassesGrams: {'H2': 1.008, 'O2': 31.998},
    );

    expect(result.limitingReactant, 'H2');
    expect(result.reactantMoles['H2'], closeTo(0.5, 1e-10));
    expect(result.theoreticalProducts.single.formula, 'H2O');
    expect(result.theoreticalProducts.single.amountMol, closeTo(0.5, 1e-10));
    expect(result.theoreticalProducts.single.massGrams, closeTo(9.0075, 1e-4));
  });

  test('supports phase labels when looking up molar masses', () {
    final balanced = ChemicalEquationBalancer(testElements).balance('H2(g) + O2(g) -> H2O(l)');
    final calculator = StoichiometryCalculator(MolarMassCalculator(testElements));
    final result = calculator.calculate(
      balancedReaction: balanced,
      reactantMassesGrams: {'H2(g)': 1.008, 'O2(g)': 31.998},
    );
    expect(result.theoreticalProducts.single.massGrams, closeTo(9.0075, 1e-4));
  });

  test('rejects missing reactant mass', () {
    final balanced = ChemicalEquationBalancer(testElements).balance('H2 + O2 -> H2O');
    final calculator = StoichiometryCalculator(MolarMassCalculator(testElements));
    expect(
      () => calculator.calculate(balancedReaction: balanced, reactantMassesGrams: {'H2': 1}),
      throwsArgumentError,
    );
  });

  test('rejects reactant masses that overflow theoretical calculations', () {
    final balanced = ChemicalEquationBalancer(testElements).balance('H2 + O2 -> H2O');
    final calculator = StoichiometryCalculator(MolarMassCalculator(testElements));
    expect(
      () => calculator.calculate(
        balancedReaction: balanced,
        reactantMassesGrams: {'H2': 1.7e308, 'O2': 1.7e308},
      ),
      throwsArgumentError,
    );
  });
}

