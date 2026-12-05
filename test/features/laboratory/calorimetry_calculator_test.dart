import 'package:chemverse/features/laboratory/domain/calorimetry_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calculates heat absorbed by a warming sample', () {
    final result = CalorimetryCalculator.calculate(
      massGrams: 100,
      specificHeatJPerGramKelvin: 4.184,
      temperatureChangeKelvin: 10,
    );
    expect(result.heatJoules, closeTo(4184, 1e-9));
    expect(result.heatKilojoules, closeTo(4.184, 1e-12));
  });

  test('preserves the negative sign for a cooling sample', () {
    final result = CalorimetryCalculator.calculate(
      massGrams: 100,
      specificHeatJPerGramKelvin: 4.184,
      temperatureChangeKelvin: -10,
    );
    expect(result.heatJoules, closeTo(-4184, 1e-9));
  });

  test('rejects non-positive mass and specific heat', () {
    expect(
      () => CalorimetryCalculator.calculate(
        massGrams: 0,
        specificHeatJPerGramKelvin: 4.184,
        temperatureChangeKelvin: 10,
      ),
      throwsArgumentError,
    );
    expect(
      () => CalorimetryCalculator.calculate(
        massGrams: 100,
        specificHeatJPerGramKelvin: -1,
        temperatureChangeKelvin: 10,
      ),
      throwsArgumentError,
    );
  });
}
