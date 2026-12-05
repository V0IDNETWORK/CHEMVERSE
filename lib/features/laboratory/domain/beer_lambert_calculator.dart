/// Beer-Lambert calculations using ε in L·mol⁻¹·cm⁻¹, l in cm,
/// concentration in mol·L⁻¹ and dimensionless absorbance.
///
/// The model assumes a suitable homogeneous sample and a linear measurement
/// regime. It does not correct for stray light, scattering, chemical
/// equilibria, polychromatic radiation, or instrumental effects.
class BeerLambertResult {
  const BeerLambertResult({
    required this.absorbance,
    required this.molarAbsorptivityLPerMolCm,
    required this.pathLengthCm,
    required this.concentrationMolPerL,
  });

  final double absorbance;
  final double molarAbsorptivityLPerMolCm;
  final double pathLengthCm;
  final double concentrationMolPerL;
}

class BeerLambertCalculator {
  const BeerLambertCalculator._();

  static BeerLambertResult calculateAbsorbance({
    required double molarAbsorptivityLPerMolCm,
    required double pathLengthCm,
    required double concentrationMolPerL,
  }) {
    _validate(molarAbsorptivityLPerMolCm, pathLengthCm, concentrationMolPerL);
    final absorbance = molarAbsorptivityLPerMolCm * pathLengthCm *
        concentrationMolPerL;
    if (!absorbance.isFinite) {
      throw ArgumentError('Absorbance is outside the supported numeric range.');
    }
    return BeerLambertResult(
      absorbance: absorbance,
      molarAbsorptivityLPerMolCm: molarAbsorptivityLPerMolCm,
      pathLengthCm: pathLengthCm,
      concentrationMolPerL: concentrationMolPerL,
    );
  }

  static BeerLambertResult calculateConcentration({
    required double absorbance,
    required double molarAbsorptivityLPerMolCm,
    required double pathLengthCm,
  }) {
    if (!absorbance.isFinite || absorbance < 0) {
      throw ArgumentError('Absorbance must be finite and non-negative.');
    }
    if (!molarAbsorptivityLPerMolCm.isFinite ||
        molarAbsorptivityLPerMolCm <= 0 ||
        !pathLengthCm.isFinite || pathLengthCm <= 0) {
      throw ArgumentError('Molar absorptivity and path length must be positive and finite.');
    }
    final concentration = absorbance /
        (molarAbsorptivityLPerMolCm * pathLengthCm);
    if (!concentration.isFinite) {
      throw ArgumentError('Concentration is outside the supported numeric range.');
    }
    return BeerLambertResult(
      absorbance: absorbance,
      molarAbsorptivityLPerMolCm: molarAbsorptivityLPerMolCm,
      pathLengthCm: pathLengthCm,
      concentrationMolPerL: concentration,
    );
  }

  static void _validate(double epsilon, double path, double concentration) {
    if (!epsilon.isFinite || epsilon <= 0 ||
        !path.isFinite || path <= 0 ||
        !concentration.isFinite || concentration < 0) {
      throw ArgumentError(
        'Molar absorptivity and path length must be positive; concentration must be finite and non-negative.',
      );
    }
  }
}
