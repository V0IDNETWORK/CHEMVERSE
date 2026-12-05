import 'package:chemverse/features/laboratory/domain/ideal_gas_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('solves pressure at one mole and standard temperature/volume', () {
    final pressure = IdealGasCalculator.solve(
      known: {
        GasVariable.volume: 22.414,
        GasVariable.amount: 1,
        GasVariable.temperature: 273.15,
      },
      target: GasVariable.pressure,
    );
    expect(pressure, closeTo(101.3, 0.2));
  });

  test('solves amount of substance', () {
    final amount = IdealGasCalculator.solve(
      known: {
        GasVariable.pressure: 101.325,
        GasVariable.volume: 22.414,
        GasVariable.temperature: 273.15,
      },
      target: GasVariable.amount,
    );
    expect(amount, closeTo(1, 0.002));
  });

  test('requires exactly three positive known values', () {
    expect(
      () => IdealGasCalculator.solve(known: {GasVariable.volume: 1, GasVariable.amount: 1}, target: GasVariable.pressure),
      throwsArgumentError,
    );
    expect(
      () => IdealGasCalculator.solve(known: {GasVariable.volume: 1, GasVariable.amount: 1, GasVariable.temperature: -5}, target: GasVariable.pressure),
      throwsArgumentError,
    );
  });
}
