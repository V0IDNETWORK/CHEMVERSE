import 'package:chemverse/features/laboratory/domain/solution_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calculates molarity from amount and solution volume', () {
    expect(SolutionCalculator.molarity(moles: 0.5, volumeLitres: 1), 0.5);
  });

  test('calculates dilution and solvent volume', () {
    final result = SolutionCalculator.dilute(
      stockMolarity: 2,
      stockVolumeLitres: 0.025,
      finalVolumeLitres: 0.25,
    );
    expect(result.finalMolarity, closeTo(0.2, 1e-12));
    expect(result.volumeDifferenceToFinalMarkLitres, closeTo(0.225, 1e-12));
  });

  test('calculates solute mass using target molarity', () {
    expect(
      SolutionCalculator.massForSolution(
        molarity: 1,
        volumeLitres: 0.5,
        molarMassGramsPerMol: 58.44,
      ),
      closeTo(29.22, 1e-12),
    );
  });

  test('rejects stock volume greater than final volume', () {
    expect(
      () => SolutionCalculator.dilute(stockMolarity: 1, stockVolumeLitres: 0.3, finalVolumeLitres: 0.2),
      throwsArgumentError,
    );
  });

  test('rejects results that overflow or underflow the supported numeric range', () {
    expect(
      () => SolutionCalculator.molarity(moles: 1e308, volumeLitres: 1e-308),
      throwsArgumentError,
    );
    expect(
      () => SolutionCalculator.massForSolution(
        molarity: 1e308,
        volumeLitres: 1e308,
        molarMassGramsPerMol: 100,
      ),
      throwsArgumentError,
    );
  });
}
