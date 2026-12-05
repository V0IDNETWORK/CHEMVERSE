import 'package:chemverse/features/laboratory/presentation/advanced_laboratory_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('2D molecule catalog has valid bond references', () {
    expect(moleculeCatalog, hasLength(6));
    for (final molecule in moleculeCatalog) {
      expect(molecule.atoms, isNotEmpty);
      for (final bond in molecule.bonds) {
        expect(bond.from, inInclusiveRange(0, molecule.atoms.length - 1));
        expect(bond.to, inInclusiveRange(0, molecule.atoms.length - 1));
        expect(bond.from, isNot(bond.to));
        expect(bond.order, inInclusiveRange(1, 3));
      }
    }
  });
}
