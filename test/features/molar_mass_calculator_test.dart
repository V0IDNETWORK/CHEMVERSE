import 'package:chemverse/features/calculators/domain/molar_mass_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_elements.dart';

void main() {
  test('calculates water molar mass from source precision', () {
    final result = MolarMassCalculator(testElements).calculate('H2O');
    expect(result.molarMass.toDecimalString(places: 4), '18.015');
  });

  test('calculates calcium hydroxide molar mass', () {
    final result = MolarMassCalculator(testElements).calculate('Ca(OH)2');
    expect(result.molarMass.toDecimalString(places: 3), '74.092');
  });

  test('does not substitute a representative isotope mass for missing standard weight', () {
    expect(
      () => MolarMassCalculator(testElements).calculate('Tc'),
      throwsA(isA<ElementMassUnavailableException>()),
    );
  });
}
