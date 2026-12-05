import 'package:chemverse/core/science/rational.dart';
import 'package:chemverse/features/calculators/domain/chemical_formula_parser.dart';
import 'package:chemverse/features/periodic_table/domain/element.dart';

class ElementMassUnavailableException implements Exception {
  const ElementMassUnavailableException(this.symbol);
  final String symbol;

  @override
  String toString() =>
      'No CIAAW standard atomic weight is available for $symbol. Select a specific isotope to calculate its molar mass.';
}

class ElementMassContribution {
  const ElementMassContribution({
    required this.symbol,
    required this.atomCount,
    required this.atomicWeight,
    required this.totalMass,
  });

  final String symbol;
  final int atomCount;
  final Rational atomicWeight;
  final Rational totalMass;
}

class MolarMassResult {
  const MolarMassResult({required this.formula, required this.molarMass, required this.contributions});

  final String formula;
  final Rational molarMass;
  final List<ElementMassContribution> contributions;
}

class MolarMassCalculator {
  MolarMassCalculator(Iterable<ChemicalElement> elements)
      : _elements = {for (final element in elements) element.symbol: element};

  final Map<String, ChemicalElement> _elements;

  MolarMassResult calculate(String formula) {
    final parser = ChemicalFormulaParser(_elements.values);
    final composition = parser.parse(formula);
    if (composition.charge != 0) {
      throw const FormatException(
        'Charged species need an explicitly defined electron/mass convention. Calculate the neutral formula instead.',
      );
    }

    var total = Rational.fromInt(0);
    final contributions = <ElementMassContribution>[];
    final symbols = composition.atoms.keys.toList()..sort();
    for (final symbol in symbols) {
      final element = _elements[symbol]!;
      final rawMass = element.standardAtomicWeight;
      if (rawMass == null) throw ElementMassUnavailableException(symbol);
      final atomicWeight = Rational.fromDecimal(rawMass);
      final count = composition.atoms[symbol]!;
      final contribution = atomicWeight * Rational.fromInt(count);
      total += contribution;
      contributions.add(ElementMassContribution(
        symbol: symbol,
        atomCount: count,
        atomicWeight: atomicWeight,
        totalMass: contribution,
      ));
    }
    return MolarMassResult(formula: formula, molarMass: total, contributions: contributions);
  }
}
