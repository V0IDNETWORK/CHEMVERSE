import 'package:chemverse/features/laboratory/domain/beer_lambert_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calculates absorbance with explicit canonical units', () {
    final result = BeerLambertCalculator.calculateAbsorbance(
      molarAbsorptivityLPerMolCm: 1000,
      pathLengthCm: 1,
      concentrationMolPerL: 0.0005,
    );
    expect(result.absorbance, closeTo(0.5, 1e-12));
  });

  test('calculates concentration from measured absorbance', () {
    final result = BeerLambertCalculator.calculateConcentration(
      absorbance: 0.5,
      molarAbsorptivityLPerMolCm: 1000,
      pathLengthCm: 1,
    );
    expect(result.concentrationMolPerL, closeTo(0.0005, 1e-12));
  });

  test('rejects invalid absorbance and path length', () {
    expect(
      () => BeerLambertCalculator.calculateConcentration(
        absorbance: -0.1,
        molarAbsorptivityLPerMolCm: 1000,
        pathLengthCm: 1,
      ),
      throwsArgumentError,
    );
    expect(
      () => BeerLambertCalculator.calculateAbsorbance(
        molarAbsorptivityLPerMolCm: 1000,
        pathLengthCm: 0,
        concentrationMolPerL: 0.001,
      ),
      throwsArgumentError,
    );
  });
}
