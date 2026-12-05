/// Deterministic solution calculations using litres, moles and mol/L.
class SolutionCalculator {
  const SolutionCalculator._();

  static const double avogadroConstant = 6.02214076e23;

  static double molarity({required double moles, required double volumeLitres}) {
    _requirePositive(moles, 'Amount of substance');
    _requirePositive(volumeLitres, 'Solution volume');
    final result = moles / volumeLitres;
    _requirePositive(result, 'Calculated molarity');
    return result;
  }

  static double amountFromMolarity({required double molarity, required double volumeLitres}) {
    _requirePositive(molarity, 'Molarity');
    _requirePositive(volumeLitres, 'Solution volume');
    final result = molarity * volumeLitres;
    _requirePositive(result, 'Calculated amount of substance');
    return result;
  }

  static double massForSolution({
    required double molarity,
    required double volumeLitres,
    required double molarMassGramsPerMol,
  }) {
    _requirePositive(molarity, 'Molarity');
    _requirePositive(volumeLitres, 'Solution volume');
    _requirePositive(molarMassGramsPerMol, 'Molar mass');
    final result = molarity * volumeLitres * molarMassGramsPerMol;
    _requirePositive(result, 'Calculated solute mass');
    return result;
  }

  static DilutionResult dilute({
    required double stockMolarity,
    required double stockVolumeLitres,
    required double finalVolumeLitres,
  }) {
    _requirePositive(stockMolarity, 'Stock molarity');
    _requirePositive(stockVolumeLitres, 'Stock volume');
    _requirePositive(finalVolumeLitres, 'Final volume');
    if (stockVolumeLitres > finalVolumeLitres) {
      throw ArgumentError('Stock volume cannot exceed final solution volume.');
    }
    final finalMolarity = stockMolarity * (stockVolumeLitres / finalVolumeLitres);
    _requirePositive(finalMolarity, 'Calculated final molarity');
    final solventVolume = finalVolumeLitres - stockVolumeLitres;
    if (!solventVolume.isFinite || solventVolume < 0) {
      throw ArgumentError('Calculated solvent volume is outside the supported numeric range.');
    }
    return DilutionResult(
      finalMolarity: finalMolarity,
      volumeDifferenceToFinalMarkLitres: solventVolume,
    );
  }

  static void _requirePositive(double value, String label) {
    if (!value.isFinite || value <= 0) {
      throw ArgumentError('$label must be a finite value greater than zero.');
    }
  }
}

class DilutionResult {
  const DilutionResult({required this.finalMolarity, required this.volumeDifferenceToFinalMarkLitres});

  final double finalMolarity;
  /// Nominal volume difference between the final mark and aliquot.
  /// This is not an exact solvent-addition volume because liquid mixing
  /// volumes are not generally additive.
  final double volumeDifferenceToFinalMarkLitres;
}
