import 'package:chemverse/features/laboratory/domain/scientific_unit_converter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ScientificUnit unit(String id) =>
      ScientificUnitConverter.units.singleWhere((item) => item.id == id);

  test('converts pressure between atmospheres and kilopascals', () {
    expect(
      ScientificUnitConverter.convert(value: 1, from: unit('atm'), to: unit('kPa')),
      closeTo(101.325, 1e-12),
    );
  });

  test('converts Celsius to Kelvin and Fahrenheit', () {
    expect(
      ScientificUnitConverter.convert(value: 25, from: unit('C'), to: unit('K')),
      closeTo(298.15, 1e-12),
    );
    expect(
      ScientificUnitConverter.convert(value: 0, from: unit('C'), to: unit('F')),
      closeTo(32, 1e-12),
    );
  });

  test('converts volume and amount units', () {
    expect(
      ScientificUnitConverter.convert(value: 250, from: unit('mL'), to: unit('L')),
      closeTo(0.25, 1e-12),
    );
    expect(
      ScientificUnitConverter.convert(value: 125, from: unit('mmol'), to: unit('mol')),
      closeTo(0.125, 1e-12),
    );
  });

  test('rejects negative mass, volume, pressure, and amount values', () {
    for (final id in ['g', 'L', 'kPa', 'mol']) {
      final selected = unit(id);
      expect(
        () => ScientificUnitConverter.convert(
          value: -1,
          from: selected,
          to: selected,
        ),
        throwsArgumentError,
      );
    }
  });

  test('rejects invalid custom unit scales', () {
    const invalid = ScientificUnit(
      id: 'bad',
      dimension: UnitDimension.mass,
      symbol: 'bad',
      factorToBase: 0,
    );
    expect(
      () => ScientificUnitConverter.convert(
        value: 1,
        from: invalid,
        to: unit('g'),
      ),
      throwsArgumentError,
    );
  });

  test('rejects incompatible dimensions and below-zero Kelvin', () {
    expect(
      () => ScientificUnitConverter.convert(value: 1, from: unit('g'), to: unit('L')),
      throwsArgumentError,
    );
    expect(
      () => ScientificUnitConverter.convert(value: -274, from: unit('C'), to: unit('K')),
      throwsArgumentError,
    );
  });
}
