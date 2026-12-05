/// Ideal gas law solver. Pressure is kPa, volume is L, amount is mol,
/// temperature is K. R is expressed in kPa·L·mol⁻¹·K⁻¹.
enum GasVariable { pressure, volume, amount, temperature }

class IdealGasCalculator {
  const IdealGasCalculator._();

  static const double gasConstant = 8.31446261815324;

  static double solve({
    required Map<GasVariable, double> known,
    required GasVariable target,
  }) {
    if (known.length != 3 || known.containsKey(target)) {
      throw ArgumentError('Provide exactly three known values and one unknown.');
    }
    for (final variable in GasVariable.values) {
      if (variable == target) continue;
      final value = known[variable];
      if (value == null || !value.isFinite || value <= 0) {
        throw ArgumentError('All known gas variables must be finite and positive.');
      }
    }

    final p = known[GasVariable.pressure];
    final v = known[GasVariable.volume];
    final n = known[GasVariable.amount];
    final t = known[GasVariable.temperature];

    final result = switch (target) {
      GasVariable.pressure => n! * gasConstant * t! / v!,
      GasVariable.volume => n! * gasConstant * t! / p!,
      GasVariable.amount => p! * v! / (gasConstant * t!),
      GasVariable.temperature => p! * v! / (n! * gasConstant),
    };
    if (!result.isFinite || result <= 0) {
      throw ArgumentError('The solved gas variable is outside the supported numeric range.');
    }
    return result;
  }
}
