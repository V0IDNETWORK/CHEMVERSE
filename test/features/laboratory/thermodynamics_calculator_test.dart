import 'package:chemverse/features/laboratory/domain/thermodynamics_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calculates Gibbs free energy with normalized entropy units', () {
    final result = ThermodynamicsCalculator.gibbsFreeEnergy(
      deltaHkJPerMol: -92.2,
      deltaSkJPerMolKelvin: -0.198,
      temperatureKelvin: 298.15,
    );
    expect(result.deltaGkJPerMol, closeTo(-33.1663, 0.01));
    expect(result.thermodynamicallyFavourableInForwardDirection, isTrue);
    expect(result.atEquilibriumByThisCriterion, isFalse);
  });

  test('accepts zero kelvin but rejects negative temperature and non-finite data', () {
    final zeroKelvin = ThermodynamicsCalculator.gibbsFreeEnergy(
      deltaHkJPerMol: 10,
      deltaSkJPerMolKelvin: 0.1,
      temperatureKelvin: 0,
    );
    expect(zeroKelvin.deltaGkJPerMol, 10);

    expect(
      () => ThermodynamicsCalculator.gibbsFreeEnergy(
        deltaHkJPerMol: 10,
        deltaSkJPerMolKelvin: 0.1,
        temperatureKelvin: -0.01,
      ),
      throwsArgumentError,
    );
    expect(
      () => ThermodynamicsCalculator.gibbsFreeEnergy(
        deltaHkJPerMol: double.nan,
        deltaSkJPerMolKelvin: 0.1,
        temperatureKelvin: 298.15,
      ),
      throwsArgumentError,
    );
  });
}
