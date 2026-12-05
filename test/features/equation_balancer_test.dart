import 'package:chemverse/features/calculators/domain/chemical_formula_parser.dart';
import 'package:chemverse/features/equation_balancer/domain/equation_balancer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_elements.dart';

void main() {
  late ChemicalEquationBalancer balancer;
  setUp(() => balancer = ChemicalEquationBalancer(testElements));

  test('balances hydrogen combustion with exact integer coefficients', () {
    final result = balancer.balance('H2 + O2 -> H2O');
    expect(result.balancedEquation, '2H2 + O2 → 2H2O');
    expect(result.elementCounts['H'], (4, 4));
    expect(result.elementCounts['O'], (2, 2));
  });

  test('balances iron oxide synthesis', () {
    final result = balancer.balance('Fe + O2 -> Fe2O3');
    expect(result.balancedEquation, '4Fe + 3O2 → 2Fe2O3');
  });

  test('recomputes supplied coefficients instead of trusting them', () {
    final result = balancer.balance('3H2 + 5O2 -> 7H2O');
    expect(result.balancedEquation, '2H2 + O2 → 2H2O');
  });

  test('supports compact neutral species separators', () {
    final result = balancer.balance('H2+O2->H2O');
    expect(result.balancedEquation, '2H2 + O2 → 2H2O');
  });

  test('rejects malformed leading separators without an index error', () {
    expect(
      () => balancer.balance('+H2 + O2 -> H2O'),
      throwsA(isA<FormulaParseException>()),
    );
  });

  test('balances common monatomic cation notation', () {
    final result = balancer.balance('Fe3+ + e- -> Fe2+');
    expect(result.balancedEquation, 'Fe3+ + e- → Fe2+');
  });

  test('balances a polyatomic anion with a parenthesized count', () {
    final result = balancer.balance('Al(OH)4- + H+ -> Al(OH)3 + H2O');
    expect(result.balancedEquation, 'Al(OH)4- + H+ → Al(OH)3 + H2O');
  });

  test('rejects duplicate species instead of creating ambiguous stoichiometry inputs', () {
    expect(
      () => balancer.balance('H2 + H2 + O2 -> H2O'),
      throwsA(isA<EquationBalanceException>()),
    );
  });

  test('balances ionic electron-transfer equations with explicit charges', () {
    final result = balancer.balance('Fe^3+ + e- -> Fe^2+');
    expect(result.balancedEquation, 'Fe^3+ + e- → Fe^2+');
  });

  test('rejects reactions without an arrow', () {
    expect(() => balancer.balance('H2 + O2'), throwsA(isA<EquationBalanceException>()));
  });
}
