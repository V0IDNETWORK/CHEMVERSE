import 'dart:math' as math;

/// Introductory aqueous acid/base calculations.
/// Strong-acid/base calculations assume complete dissociation at 25 °C.
class AcidBaseCalculator {
  const AcidBaseCalculator._();

  static const double pKwAt25C = 14.0;

  static double strongSolutionPh({
    required double concentrationMolPerLitre,
    required bool isAcid,
    int equivalentsPerFormulaUnit = 1,
  }) {
    if (!concentrationMolPerLitre.isFinite || concentrationMolPerLitre <= 0) {
      throw ArgumentError('Concentration must be finite and greater than zero.');
    }
    if (equivalentsPerFormulaUnit < 1 || equivalentsPerFormulaUnit > 6) {
      throw ArgumentError('The number of acid/base equivalents must be from 1 to 6.');
    }
    final analyticalIonConcentration =
        concentrationMolPerLitre * equivalentsPerFormulaUnit;
    if (!analyticalIonConcentration.isFinite) {
      throw ArgumentError('The resulting ion concentration is outside the supported range.');
    }

    // Include water autoionization so very dilute strong solutions approach
    // neutral pH rather than incorrectly producing values below/above 7.
    const kwAt25C = 1e-14;
    final ionConcentration = analyticalIonConcentration >= 1e-7
        ? analyticalIonConcentration *
            (0.5 +
                0.5 * math.sqrt(
                  1 + 4 * kwAt25C /
                      (analyticalIonConcentration * analyticalIonConcentration),
                ))
        : (analyticalIonConcentration +
                math.sqrt(analyticalIonConcentration * analyticalIonConcentration +
                    4 * kwAt25C)) /
            2;
    if (!ionConcentration.isFinite || ionConcentration <= 0) {
      throw ArgumentError('The resulting ion concentration is outside the supported range.');
    }
    final pValue = -math.log(ionConcentration) / math.ln10;
    return isAcid ? pValue : pKwAt25C - pValue;
  }

  /// Solves a monoprotic weak acid/base equilibrium in water at 25 °C.
  /// The positive ion concentration is found from electroneutrality and the
  /// mass-action expression, including water autoionization:
  /// x - Kw/x - C*K/(x+K) = 0.
  /// For acids x=[H+]; for bases x=[OH-].
  /// Activities are approximated by concentrations (ideal dilute solution).
  static double weakSolutionPh({
    required double concentrationMolPerLitre,
    required double equilibriumConstant,
    required bool isAcid,
  }) {
    if (!concentrationMolPerLitre.isFinite || concentrationMolPerLitre <= 0) {
      throw ArgumentError('Concentration must be finite and greater than zero.');
    }
    if (!equilibriumConstant.isFinite || equilibriumConstant <= 0) {
      throw ArgumentError('Ka or Kb must be finite and greater than zero.');
    }

    const kwAt25C = 1e-14;
    const neutralIonConcentration = 1e-7;
    final upper = concentrationMolPerLitre + neutralIonConcentration;
    if (!upper.isFinite) {
      throw ArgumentError('Concentration is outside the supported numeric range.');
    }

    double chargeBalanceResidual(double ionConcentration) {
      final fractionIonized = equilibriumConstant >= ionConcentration
          ? 1 / (1 + ionConcentration / equilibriumConstant)
          : (equilibriumConstant / ionConcentration) /
              (1 + equilibriumConstant / ionConcentration);
      return ionConcentration - kwAt25C / ionConcentration -
          concentrationMolPerLitre * fractionIonized;
    }

    // Search in log-concentration space. This remains well-scaled for very
    // dilute and concentrated inputs while retaining a monotonic bracket.
    var lowerLog = math.log(neutralIonConcentration);
    var upperLog = math.log(upper);
    for (var iteration = 0; iteration < 240; iteration++) {
      final midpointLog = lowerLog + (upperLog - lowerLog) / 2;
      if (midpointLog == lowerLog || midpointLog == upperLog) break;
      final midpoint = math.exp(midpointLog);
      final residual = chargeBalanceResidual(midpoint);
      if (!residual.isFinite) {
        throw ArgumentError('The equilibrium calculation exceeded the numeric range.');
      }
      if (residual > 0) {
        upperLog = midpointLog;
      } else {
        lowerLog = midpointLog;
      }
    }

    final ionConcentration = math.exp(lowerLog + (upperLog - lowerLog) / 2);
    if (!ionConcentration.isFinite || ionConcentration <= 0) {
      throw ArgumentError('The equilibrium calculation did not produce a valid ion concentration.');
    }
    final pValue = -math.log(ionConcentration) / math.ln10;
    final result = isAcid ? pValue : pKwAt25C - pValue;
    if (!result.isFinite) {
      throw ArgumentError('The calculated pH is outside the supported numeric range.');
    }
    return result;
  }

  /// Henderson–Hasselbalch equation for a buffer with positive conjugate
  /// base/acid concentrations. This is an ideal-solution approximation.
  static double bufferPh({
    required double pKa,
    required double conjugateBaseConcentration,
    required double acidConcentration,
  }) {
    if (!pKa.isFinite ||
        !conjugateBaseConcentration.isFinite ||
        !acidConcentration.isFinite ||
        conjugateBaseConcentration <= 0 ||
        acidConcentration <= 0) {
      throw ArgumentError('pKa must be finite and buffer concentrations must be positive.');
    }
    // Difference of logarithms avoids overflow/underflow in B/A.
    final result = pKa +
        (math.log(conjugateBaseConcentration) - math.log(acidConcentration)) /
            math.ln10;
    if (!result.isFinite) {
      throw ArgumentError('The calculated pH is outside the supported numeric range.');
    }
    return result;
  }
}
