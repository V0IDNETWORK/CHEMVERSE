/// Simple constant-specific-heat calorimetry model.
///
/// The caller must supply a specific heat capacity appropriate to the sample
/// and temperature interval. This model does not account for phase changes,
/// heat loss, variable heat capacity, or calorimeter calibration.
class CalorimetryResult {
  const CalorimetryResult({
    required this.massGrams,
    required this.specificHeatJPerGramKelvin,
    required this.temperatureChangeKelvin,
    required this.heatJoules,
  });

  final double massGrams;
  final double specificHeatJPerGramKelvin;
  final double temperatureChangeKelvin;
  final double heatJoules;

  double get heatKilojoules => heatJoules / 1000;
}

class CalorimetryCalculator {
  const CalorimetryCalculator._();

  static CalorimetryResult calculate({
    required double massGrams,
    required double specificHeatJPerGramKelvin,
    required double temperatureChangeKelvin,
  }) {
    if (!massGrams.isFinite || massGrams <= 0 ||
        !specificHeatJPerGramKelvin.isFinite ||
        specificHeatJPerGramKelvin <= 0 ||
        !temperatureChangeKelvin.isFinite) {
      throw ArgumentError(
        'Mass and specific heat must be positive and finite; temperature change must be finite.',
      );
    }
    final heat = massGrams * specificHeatJPerGramKelvin *
        temperatureChangeKelvin;
    if (!heat.isFinite) {
      throw ArgumentError('Calorimetry result is outside the supported range.');
    }
    return CalorimetryResult(
      massGrams: massGrams,
      specificHeatJPerGramKelvin: specificHeatJPerGramKelvin,
      temperatureChangeKelvin: temperatureChangeKelvin,
      heatJoules: heat,
    );
  }
}
