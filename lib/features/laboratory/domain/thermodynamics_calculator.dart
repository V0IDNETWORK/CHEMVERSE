/// Gibbs free-energy calculation for user-supplied thermodynamic quantities.
///
/// Inputs are normalized to kJ/mol, kJ/(mol·K), and kelvin before applying
/// ΔG = ΔH − TΔS. This class does not fetch or invent reaction data.
class GibbsFreeEnergyResult {
  const GibbsFreeEnergyResult({
    required this.deltaHkJPerMol,
    required this.deltaSkJPerMolKelvin,
    required this.temperatureKelvin,
    required this.deltaGkJPerMol,
  });

  final double deltaHkJPerMol;
  final double deltaSkJPerMolKelvin;
  final double temperatureKelvin;
  final double deltaGkJPerMol;

  bool get thermodynamicallyFavourableInForwardDirection =>
      deltaGkJPerMol < 0;
  bool get atEquilibriumByThisCriterion => deltaGkJPerMol == 0;
}

class ThermodynamicsCalculator {
  const ThermodynamicsCalculator._();

  static GibbsFreeEnergyResult gibbsFreeEnergy({
    required double deltaHkJPerMol,
    required double deltaSkJPerMolKelvin,
    required double temperatureKelvin,
  }) {
    if (!deltaHkJPerMol.isFinite || !deltaSkJPerMolKelvin.isFinite ||
        !temperatureKelvin.isFinite || temperatureKelvin < 0) {
      throw ArgumentError(
        'Enthalpy and entropy changes must be finite; temperature must be finite and at least 0 K.',
      );
    }
    final deltaG =
        deltaHkJPerMol - temperatureKelvin * deltaSkJPerMolKelvin;
    if (!deltaG.isFinite) {
      throw ArgumentError('Gibbs free-energy result is outside the supported range.');
    }
    return GibbsFreeEnergyResult(
      deltaHkJPerMol: deltaHkJPerMol,
      deltaSkJPerMolKelvin: deltaSkJPerMolKelvin,
      temperatureKelvin: temperatureKelvin,
      deltaGkJPerMol: deltaG,
    );
  }
}
