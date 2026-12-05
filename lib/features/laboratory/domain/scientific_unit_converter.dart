/// Small, deterministic unit-conversion core for common chemistry quantities.
/// Each conversion maps through a dimension-specific SI-compatible base unit.
enum UnitDimension { mass, volume, pressure, temperature, amount, energy }

class ScientificUnit {
  const ScientificUnit({
    required this.id,
    required this.dimension,
    required this.symbol,
    required this.factorToBase,
    this.offsetToBase = 0,
  });

  final String id;
  final UnitDimension dimension;
  final String symbol;
  final double factorToBase;
  final double offsetToBase;

  double toBase(double value) => value * factorToBase + offsetToBase;
  double fromBase(double value) => (value - offsetToBase) / factorToBase;
}

class ScientificUnitConverter {
  const ScientificUnitConverter._();

  static const List<ScientificUnit> units = [
    ScientificUnit(id: 'mg', dimension: UnitDimension.mass, symbol: 'mg', factorToBase: 1e-6),
    ScientificUnit(id: 'g', dimension: UnitDimension.mass, symbol: 'g', factorToBase: 1e-3),
    ScientificUnit(id: 'kg', dimension: UnitDimension.mass, symbol: 'kg', factorToBase: 1),
    ScientificUnit(id: 'mL', dimension: UnitDimension.volume, symbol: 'mL', factorToBase: 1e-3),
    ScientificUnit(id: 'L', dimension: UnitDimension.volume, symbol: 'L', factorToBase: 1),
    ScientificUnit(id: 'm3', dimension: UnitDimension.volume, symbol: 'm³', factorToBase: 1000),
    ScientificUnit(id: 'Pa', dimension: UnitDimension.pressure, symbol: 'Pa', factorToBase: 1e-3),
    ScientificUnit(id: 'kPa', dimension: UnitDimension.pressure, symbol: 'kPa', factorToBase: 1),
    ScientificUnit(id: 'bar', dimension: UnitDimension.pressure, symbol: 'bar', factorToBase: 100),
    ScientificUnit(id: 'atm', dimension: UnitDimension.pressure, symbol: 'atm', factorToBase: 101.325),
    ScientificUnit(id: 'mmHg', dimension: UnitDimension.pressure, symbol: 'mmHg', factorToBase: 0.133322387415),
    ScientificUnit(id: 'K', dimension: UnitDimension.temperature, symbol: 'K', factorToBase: 1),
    ScientificUnit(id: 'C', dimension: UnitDimension.temperature, symbol: '°C', factorToBase: 1, offsetToBase: 273.15),
    ScientificUnit(id: 'F', dimension: UnitDimension.temperature, symbol: '°F', factorToBase: 5 / 9, offsetToBase: 255.3722222222222),
    ScientificUnit(id: 'mmol', dimension: UnitDimension.amount, symbol: 'mmol', factorToBase: 1e-3),
    ScientificUnit(id: 'mol', dimension: UnitDimension.amount, symbol: 'mol', factorToBase: 1),
    ScientificUnit(id: 'J', dimension: UnitDimension.energy, symbol: 'J', factorToBase: 1),
    ScientificUnit(id: 'kJ', dimension: UnitDimension.energy, symbol: 'kJ', factorToBase: 1000),
    ScientificUnit(id: 'cal', dimension: UnitDimension.energy, symbol: 'cal', factorToBase: 4.184),
    ScientificUnit(id: 'kcal', dimension: UnitDimension.energy, symbol: 'kcal', factorToBase: 4184),
  ];

  static List<ScientificUnit> forDimension(UnitDimension dimension) =>
      List.unmodifiable(units.where((unit) => unit.dimension == dimension));

  static double convert({
    required double value,
    required ScientificUnit from,
    required ScientificUnit to,
  }) {
    if (!value.isFinite) {
      throw ArgumentError('The input value must be finite.');
    }
    if (from.dimension != to.dimension) {
      throw ArgumentError('Units must belong to the same physical dimension.');
    }
    for (final unit in [from, to]) {
      if (!unit.factorToBase.isFinite || unit.factorToBase <= 0 ||
          !unit.offsetToBase.isFinite) {
        throw ArgumentError('Unit scale and offset must be finite and the scale must be positive.');
      }
    }
    if ({
          UnitDimension.mass,
          UnitDimension.volume,
          UnitDimension.pressure,
          UnitDimension.amount,
        }.contains(from.dimension) &&
        value < 0) {
      throw ArgumentError('This physical quantity cannot be negative.');
    }
    final baseValue = from.toBase(value);
    if (!baseValue.isFinite) {
      throw ArgumentError('Converted value is outside the supported numeric range.');
    }
    if (from.dimension == UnitDimension.temperature && baseValue < 0) {
      throw ArgumentError('Temperature cannot be below absolute zero.');
    }
    final result = to.fromBase(baseValue);
    if (!result.isFinite) {
      throw ArgumentError('Converted value is outside the supported numeric range.');
    }
    return result;
  }
}
