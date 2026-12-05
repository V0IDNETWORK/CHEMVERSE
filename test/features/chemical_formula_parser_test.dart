import 'package:chemverse/features/calculators/domain/chemical_formula_parser.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_elements.dart';

void main() {
  late ChemicalFormulaParser parser;
  setUp(() => parser = ChemicalFormulaParser(testElements));

  test('parses a simple molecular formula', () {
    expect(parser.parse('H2O').atoms, {'H': 2, 'O': 1});
  });

  test('parses nested round and square groups', () {
    expect(parser.parse('K4[Fe(CN)6]').atoms, {'K': 4, 'Fe': 1, 'C': 6, 'N': 6});
    expect(parser.parse('Ca(OH)2').atoms, {'Ca': 1, 'O': 2, 'H': 2});
  });

  test('parses hydrate dot notation with segment multipliers', () {
    expect(parser.parse('CuSO4·5H2O').atoms, {'Cu': 1, 'S': 1, 'O': 9, 'H': 10});
  });

  test('extracts explicit ionic charge', () {
    expect(parser.parse('Fe^3+').charge, 3);
    expect(parser.parse('SO4^2-').charge, -2);
  });

  test('parses conventional monatomic charge notation without changing atom counts', () {
    expect(parser.parse('Fe3+').atoms, {'Fe': 1});
    expect(parser.parse('Fe3+').charge, 3);
    expect(parser.parse('Ca2+').charge, 2);
    expect(parser.parse('O2-').atoms, {'O': 1});
    expect(parser.parse('O2-').charge, -2);
    expect(parser.parse('NH4+').atoms, {'N': 1, 'H': 4});
    expect(parser.parse('NH4+').charge, 1);
  });

  test('preserves closing-parenthesis group multipliers before a unit charge', () {
    final aluminate = parser.parse('Al(OH)4-');
    expect(aluminate.atoms, {'Al': 1, 'O': 4, 'H': 4});
    expect(aluminate.charge, -1);
  });

  test('accepts Unicode chemical subscripts', () {
    expect(parser.parse('H₂O').atoms, {'H': 2, 'O': 1});
  });

  test('accepts Persian and Arabic-Indic formula numerals', () {
    expect(parser.parse('H۲O').atoms, {'H': 2, 'O': 1});
    expect(parser.parse('H٢O').atoms, {'H': 2, 'O': 1});
  });

  test('rejects unknown symbols, zero counts, and unmatched groups', () {
    expect(() => parser.parse('Xx2'), throwsA(isA<FormulaParseException>()));
    expect(() => parser.parse('H0'), throwsA(isA<FormulaParseException>()));
    expect(() => parser.parse('Ca(OH2'), throwsA(isA<FormulaParseException>()));
  });
}
