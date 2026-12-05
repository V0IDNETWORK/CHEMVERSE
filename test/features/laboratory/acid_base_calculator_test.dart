import 'package:chemverse/features/laboratory/domain/acid_base_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calculates pH for a strong monoprotic acid', () {
    expect(AcidBaseCalculator.strongSolutionPh(concentrationMolPerLitre: 0.01, isAcid: true), closeTo(2, 1e-12));
  });

  test('calculates pH for a strong base', () {
    expect(AcidBaseCalculator.strongSolutionPh(concentrationMolPerLitre: 0.001, isAcid: false), closeTo(11, 1e-12));
  });

  test('solves a monoprotic weak acid equilibrium', () {
    final pH = AcidBaseCalculator.weakSolutionPh(
      concentrationMolPerLitre: 0.1,
      equilibriumConstant: 1.8e-5,
      isAcid: true,
    );
    expect(pH, closeTo(2.87, 0.02));
  });

  test('solves a monoprotic weak base equilibrium', () {
    final pH = AcidBaseCalculator.weakSolutionPh(
      concentrationMolPerLitre: 0.1,
      equilibriumConstant: 1.8e-5,
      isAcid: false,
    );
    expect(pH, closeTo(11.13, 0.02));
  });

  test('weak acid and base solutions approach neutral water when ultra-dilute', () {
    expect(
      AcidBaseCalculator.weakSolutionPh(
        concentrationMolPerLitre: 1e-12,
        equilibriumConstant: 1e-5,
        isAcid: true,
      ),
      closeTo(7, 1e-5),
    );
  });

  test('uses Henderson-Hasselbalch for an equal buffer pair', () {
    expect(AcidBaseCalculator.bufferPh(pKa: 4.76, conjugateBaseConcentration: 0.1, acidConcentration: 0.1), closeTo(4.76, 1e-12));
  });

  test('accounts for water autoionization in very dilute strong solutions', () {
    final diluteAcid = AcidBaseCalculator.strongSolutionPh(
      concentrationMolPerLitre: 1e-12,
      isAcid: true,
    );
    final diluteBase = AcidBaseCalculator.strongSolutionPh(
      concentrationMolPerLitre: 1e-12,
      isAcid: false,
    );
    expect(diluteAcid, closeTo(7, 3e-5));
    expect(diluteBase, closeTo(7, 3e-5));
    expect(diluteAcid, lessThan(7));
    expect(diluteBase, greaterThan(7));
  });

  test('rejects zero buffer components', () {
    expect(() => AcidBaseCalculator.bufferPh(pKa: 4.7, conjugateBaseConcentration: 0, acidConcentration: 0.1), throwsArgumentError);
  });

  test('calculates buffer pH without forming an overflowing concentration ratio', () {
    expect(
      AcidBaseCalculator.bufferPh(
        pKa: 7,
        conjugateBaseConcentration: 1e300,
        acidConcentration: 1e-300,
      ),
      closeTo(607, 1e-10),
    );
  });
}
