import 'package:chemverse/core/science/rational.dart';
import 'package:chemverse/features/calculators/domain/chemical_formula_parser.dart';
import 'package:chemverse/features/periodic_table/domain/element.dart';

class EquationBalanceException implements Exception {
  const EquationBalanceException(this.message);
  final String message;
  @override
  String toString() => message;
}

class BalancedSpecies {
  const BalancedSpecies({required this.formula, required this.coefficient});
  final String formula;
  final int coefficient;
}

class EquationBalanceResult {
  const EquationBalanceResult({
    required this.originalEquation,
    required this.reactants,
    required this.products,
    required this.elementCounts,
  });

  final String originalEquation;
  final List<BalancedSpecies> reactants;
  final List<BalancedSpecies> products;
  final Map<String, (int, int)> elementCounts;

  String get balancedEquation =>
      '${_join(reactants)} → ${_join(products)}';

  static String _join(List<BalancedSpecies> species) => species
      .map((item) => '${item.coefficient == 1 ? '' : item.coefficient}${item.formula}')
      .join(' + ');
}

/// Integer stoichiometric balancing using exact rational RREF.
/// A limited integer search handles small multi-dimensional null spaces; it
/// fails explicitly rather than guessing when a system is underdetermined.
class ChemicalEquationBalancer {
  ChemicalEquationBalancer(Iterable<ChemicalElement> elements)
      : _parser = ChemicalFormulaParser(elements);

  final ChemicalFormulaParser _parser;

  EquationBalanceResult balance(String equation) {
    final arrow = RegExp(r'<=>|⇌|<->|->|→|=').firstMatch(equation);
    if (arrow == null) {
      throw const EquationBalanceException('Reaction arrow not found. Use →, ->, ⇌, or =.');
    }
    final leftText = equation.substring(0, arrow.start).trim();
    final rightText = equation.substring(arrow.end).trim();
    if (leftText.isEmpty || rightText.isEmpty) {
      throw const EquationBalanceException('Both reactants and products are required.');
    }

    final reactants = _parseSide(leftText);
    final products = _parseSide(rightText);
    final species = [...reactants, ...products];
    if (species.length < 2) {
      throw const EquationBalanceException('At least two chemical species are required.');
    }

    final atomSymbols = <String>{};
    var hasCharge = false;
    for (final item in species) {
      atomSymbols.addAll(item.composition.atoms.keys);
      hasCharge = hasCharge || item.composition.charge != 0;
    }
    final rowLabels = atomSymbols.toList()..sort();
    if (hasCharge) rowLabels.add('charge');
    if (rowLabels.isEmpty) {
      throw const EquationBalanceException('No atoms or charge were found in the equation.');
    }

    final matrix = <List<Rational>>[];
    for (final rowLabel in rowLabels) {
      final row = <Rational>[];
      for (var column = 0; column < species.length; column++) {
        final composition = species[column].composition;
        final value = rowLabel == 'charge'
            ? composition.charge
            : (composition.atoms[rowLabel] ?? 0);
        final signed = column < reactants.length ? value : -value;
        row.add(Rational.fromInt(signed));
      }
      matrix.add(row);
    }

    final coefficients = _positiveNullVector(matrix);
    final leftCoefficients = coefficients.take(reactants.length).toList();
    final rightCoefficients = coefficients.skip(reactants.length).toList();
    final balancedReactants = <BalancedSpecies>[];
    final balancedProducts = <BalancedSpecies>[];
    for (var index = 0; index < reactants.length; index++) {
      balancedReactants.add(BalancedSpecies(
        formula: reactants[index].displayFormula,
        coefficient: leftCoefficients[index],
      ));
    }
    for (var index = 0; index < products.length; index++) {
      balancedProducts.add(BalancedSpecies(
        formula: products[index].displayFormula,
        coefficient: rightCoefficients[index],
      ));
    }

    final counts = <String, (int, int)>{};
    for (final element in atomSymbols) {
      var leftCount = 0;
      var rightCount = 0;
      for (var index = 0; index < reactants.length; index++) {
        leftCount += (reactants[index].composition.atoms[element] ?? 0) * leftCoefficients[index];
      }
      for (var index = 0; index < products.length; index++) {
        rightCount += (products[index].composition.atoms[element] ?? 0) * rightCoefficients[index];
      }
      counts[element] = (leftCount, rightCount);
    }

    // Final conservation check is performed against the original parsed matrix.
    for (var row = 0; row < matrix.length; row++) {
      var sum = Rational.fromInt(0);
      for (var column = 0; column < coefficients.length; column++) {
        sum += matrix[row][column] * Rational.fromInt(coefficients[column]);
      }
      if (!sum.isZero) {
        throw const EquationBalanceException('Internal conservation check failed.');
      }
    }

    return EquationBalanceResult(
      originalEquation: equation,
      reactants: balancedReactants,
      products: balancedProducts,
      elementCounts: Map.unmodifiable(counts),
    );
  }

  List<_ParsedSpecies> _parseSide(String side) {
    final terms = _splitSpecies(side);
    if (terms.isEmpty || terms.any((term) => term.trim().isEmpty)) {
      throw const EquationBalanceException('Empty reaction component.');
    }
    final parsed = terms.map(_parseSpecies).toList(growable: false);
    final seen = <String>{};
    for (final species in parsed) {
      final key = species.displayFormula.toLowerCase();
      if (!seen.add(key)) {
        throw EquationBalanceException(
          'Repeated species "${species.displayFormula}" on the same side. Combine its coefficients before balancing.',
        );
      }
    }
    return parsed;
  }

  List<String> _splitSpecies(String side) {
    // Spaced plus is unambiguous for ionic species (e.g. Fe^3+ + e-).
    if (RegExp(r'\s+\+\s+').hasMatch(side)) {
      return side.split(RegExp(r'\s+\+\s+')).map((part) => part.trim()).toList();
    }
    // Compact neutral notation such as H2+O2 is also accepted.
    final result = <String>[];
    var start = 0;
    var depth = 0;
    for (var index = 0; index < side.length; index++) {
      final char = side[index];
      if (char == '(' || char == '[') depth++;
      if (char == ')' || char == ']') depth--;
      if (char != '+' || depth != 0 || index == 0 || index == side.length - 1) continue;
      final previous = side[index - 1];
      final next = side[index + 1];
      final isDelimiter = _isFormulaEnd(previous) &&
          (_isUppercase(next) || next == '[' || next == '(');
      if (isDelimiter) {
        result.add(side.substring(start, index).trim());
        start = index + 1;
      }
    }
    result.add(side.substring(start).trim());
    return result;
  }

  _ParsedSpecies _parseSpecies(String rawTerm) {
    var term = rawTerm.trim();
    if (term.isEmpty) throw const EquationBalanceException('Empty reaction component.');
    final stateMatch = RegExp(r'^(.*?)(\((?:aq|s|l|g)\))$', caseSensitive: false).firstMatch(term);
    final state = stateMatch?.group(2) ?? '';
    if (stateMatch != null) term = stateMatch.group(1)!.trim();

    final coefficientMatch = RegExp(r'^(\d+)\s*(.+)$').firstMatch(term);
    if (coefficientMatch != null) {
      final inputCoefficient = int.tryParse(coefficientMatch.group(1)!);
      if (inputCoefficient == null || inputCoefficient <= 0) {
        throw const EquationBalanceException('Input coefficients must be positive integers.');
      }
      // Supplied coefficients are treated as hints only: the conservation
      // matrix is solved afresh and normalized to a primitive integer vector.
      term = coefficientMatch.group(2)!.trim();
    }

    if (term == 'e-' || term == 'e^-' || term == 'e⁻') {
      return _ParsedSpecies(
        displayFormula: 'e-$state',
        composition: ChemicalComposition(atoms: const {}, charge: -1),
      );
    }
    if (term == 'e+' || term == 'e^+' || term == 'e⁺') {
      return _ParsedSpecies(
        displayFormula: 'e+$state',
        composition: ChemicalComposition(atoms: const {}, charge: 1),
      );
    }

    final composition = _parser.parse(term);
    return _ParsedSpecies(displayFormula: '$term$state', composition: composition);
  }

  List<int> _positiveNullVector(List<List<Rational>> source) {
    final matrix = source.map((row) => [...row]).toList();
    final rowCount = matrix.length;
    final columnCount = matrix.first.length;
    var pivotRow = 0;
    final pivotColumns = <int>[];

    for (var column = 0; column < columnCount && pivotRow < rowCount; column++) {
      var selected = pivotRow;
      while (selected < rowCount && matrix[selected][column].isZero) {
        selected++;
      }
      if (selected == rowCount) continue;
      final temporary = matrix[pivotRow];
      matrix[pivotRow] = matrix[selected];
      matrix[selected] = temporary;

      final pivot = matrix[pivotRow][column];
      for (var c = column; c < columnCount; c++) {
        matrix[pivotRow][c] = matrix[pivotRow][c] / pivot;
      }
      for (var r = 0; r < rowCount; r++) {
        if (r == pivotRow || matrix[r][column].isZero) continue;
        final factor = matrix[r][column];
        for (var c = column; c < columnCount; c++) {
          matrix[r][c] = matrix[r][c] - factor * matrix[pivotRow][c];
        }
      }
      pivotColumns.add(column);
      pivotRow++;
    }

    final freeColumns = <int>[
      for (var column = 0; column < columnCount; column++)
        if (!pivotColumns.contains(column)) column,
    ];
    if (freeColumns.isEmpty) {
      throw const EquationBalanceException('No non-zero stoichiometric solution exists.');
    }
    if (freeColumns.length > 3) {
      throw const EquationBalanceException(
        'This equation has several independent solutions. Simplify the reaction or balance the independent reactions separately.',
      );
    }

    List<int>? best;
    BigInt? bestSum;
    final assignments = <int>[];
    void search(int depth) {
      if (depth < freeColumns.length) {
        for (var value = -6; value <= 6; value++) {
          if (value == 0) continue;
          assignments.add(value);
          search(depth + 1);
          assignments.removeLast();
        }
        return;
      }

      final solution = List<Rational>.filled(columnCount, Rational.fromInt(0));
      for (var index = 0; index < freeColumns.length; index++) {
        solution[freeColumns[index]] = Rational.fromInt(assignments[index]);
      }
      for (var row = pivotColumns.length - 1; row >= 0; row--) {
        final pivotColumn = pivotColumns[row];
        var value = Rational.fromInt(0);
        for (var column = pivotColumn + 1; column < columnCount; column++) {
          value += matrix[row][column] * solution[column];
        }
        solution[pivotColumn] = -value;
      }
      if (solution.any((value) => value.isZero)) return;
      final allPositive = solution.every((value) => value.isPositive);
      final allNegative = solution.every((value) => value.isNegative);
      if (!allPositive && !allNegative) return;
      final positive = allNegative ? solution.map((value) => -value).toList() : solution;
      var commonDenominator = BigInt.one;
      for (final value in positive) {
        commonDenominator = _lcm(commonDenominator, value.denominator);
      }
      final integers = positive
          .map((value) => value.numerator * (commonDenominator ~/ value.denominator))
          .toList();
      var divisor = BigInt.zero;
      for (final value in integers) {
        divisor = _gcd(divisor, value);
      }
      const maxSafeInteger = 9007199254740991;
      final maximum = BigInt.from(maxSafeInteger);
      if (integers.any((value) => (value ~/ divisor).abs() > maximum)) {
        return;
      }
      final normalized = integers
          .map((value) => (value ~/ divisor).toInt())
          .toList(growable: false);
      final sum = normalized.fold<BigInt>(
        BigInt.zero,
        (total, value) => total + BigInt.from(value),
      );
      if (bestSum == null || sum < bestSum!) {
        best = normalized;
        bestSum = sum;
      }
    }

    search(0);
    final solution = best;
    if (solution == null) {
      throw const EquationBalanceException(
        'Could not find a strictly positive integer balance. Check formulas, charges, and reaction products.',
      );
    }
    return solution;
  }

  static BigInt _gcd(BigInt a, BigInt b) {
    var x = a.abs();
    var y = b.abs();
    while (y != BigInt.zero) {
      final remainder = x % y;
      x = y;
      y = remainder;
    }
    return x == BigInt.zero ? BigInt.one : x;
  }

  static BigInt _lcm(BigInt a, BigInt b) => (a ~/ _gcd(a, b)) * b;
  static bool _isUppercase(String value) => value.codeUnitAt(0) >= 65 && value.codeUnitAt(0) <= 90;
  static bool _isFormulaEnd(String value) =>
      (value.codeUnitAt(0) >= 48 && value.codeUnitAt(0) <= 57) ||
      value == ')' || value == ']' ||
      (value.codeUnitAt(0) >= 65 && value.codeUnitAt(0) <= 90) ||
      (value.codeUnitAt(0) >= 97 && value.codeUnitAt(0) <= 122);
}

class _ParsedSpecies {
  const _ParsedSpecies({required this.displayFormula, required this.composition});
  final String displayFormula;
  final ChemicalComposition composition;
}

