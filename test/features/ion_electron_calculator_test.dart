import 'package:chemverse/features/periodic_table/domain/ion_electron_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_elements.dart';

void main() {
  test('positive ion charge removes electrons', () {
    final result = IonElectronResult.calculate(testElements[6], 2);
    expect(result.electronCount, 24);
    expect(result.symbol, 'Fe²⁺');
  });

  test('negative ion charge adds electrons', () {
    final result = IonElectronResult.calculate(testElements[4], -1);
    expect(result.electronCount, 18);
    expect(result.symbol, 'Cl⁻');
  });

  test('neutral atom keeps atomic number electrons', () {
    final result = IonElectronResult.calculate(testElements[0], 0);
    expect(result.electronCount, 1);
    expect(result.symbol, 'H');
  });

  test('charge outside declared calculator range is rejected', () {
    expect(
      () => IonElectronResult.calculate(testElements[6], 4),
      throwsArgumentError,
    );
  });
}
