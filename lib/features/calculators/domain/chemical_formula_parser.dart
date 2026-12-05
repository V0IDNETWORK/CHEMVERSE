import 'package:chemverse/features/periodic_table/domain/element.dart';

class FormulaParseException implements Exception {
  const FormulaParseException(this.message, {this.position});

  final String message;
  final int? position;

  @override
  String toString() => position == null ? message : '$message (index $position)';
}

class ChemicalComposition {
  ChemicalComposition({required Map<String, int> atoms, required this.charge})
      : atoms = Map.unmodifiable(atoms);

  final Map<String, int> atoms;
  final int charge;
}

/// Parses element symbols, nested () and [] groups, and hydrate dot notation.
/// Ionic charge suffixes are accepted as `+`, `-`, `^2+`, `^3-`, or `]4-`.
class ChemicalFormulaParser {
  ChemicalFormulaParser(Iterable<ChemicalElement> elements)
      : _knownSymbols = elements.map((element) => element.symbol).toSet();

  final Set<String> _knownSymbols;

  ChemicalComposition parse(String input) {
    final normalized = _normalizeFormula(input);
    if (normalized.isEmpty) {
      throw const FormulaParseException('Chemical formula cannot be empty.');
    }

    final chargeResult = _extractCharge(normalized);
    final formula = chargeResult.$1;
    final charge = chargeResult.$2;
    final parts = formula.split(RegExp(r'[·.]'));
    if (parts.any((part) => part.isEmpty)) {
      throw const FormulaParseException('Empty hydrate segment.');
    }

    final total = <String, int>{};
    for (final part in parts) {
      var offset = 0;
      while (offset < part.length && _isDigit(part.codeUnitAt(offset))) {
        offset++;
      }
      final multiplier = offset == 0 ? 1 : int.parse(part.substring(0, offset));
      if (multiplier <= 0) {
        throw const FormulaParseException('Hydrate multiplier must be positive.');
      }
      if (offset == part.length) {
        throw const FormulaParseException('A hydrate multiplier must be followed by a formula.');
      }
      final parser = _SegmentParser(part.substring(offset), _knownSymbols);
      final atoms = parser.parse();
      atoms.forEach((symbol, count) {
        total.update(symbol, (existing) => existing + count * multiplier,
            ifAbsent: () => count * multiplier);
      });
    }

    return ChemicalComposition(atoms: total, charge: charge);
  }

  String _normalizeFormula(String input) {
    const digitForms = <String, String>{
      '₀': '0', '₁': '1', '₂': '2', '₃': '3', '₄': '4',
      '₅': '5', '₆': '6', '₇': '7', '₈': '8', '₉': '9',
      '⁰': '0', '¹': '1', '²': '2', '³': '3', '⁴': '4',
      '⁵': '5', '⁶': '6', '⁷': '7', '⁸': '8', '⁹': '9',
      '۰': '0', '۱': '1', '۲': '2', '۳': '3', '۴': '4',
      '۵': '5', '۶': '6', '۷': '7', '۸': '8', '۹': '9',
      '٠': '0', '١': '1', '٢': '2', '٣': '3', '٤': '4',
      '٥': '5', '٦': '6', '٧': '7', '٨': '8', '٩': '9',
      '⁺': '+', '⁻': '-',
    };
    var result = input.replaceAll(RegExp(r'\s+'), '').replaceAll('⋅', '·');
    for (final entry in digitForms.entries) {
      result = result.replaceAll(entry.key, entry.value);
    }
    return result;
  }

  (String, int) _extractCharge(String formula) {
    final caret = RegExp(r'\^(\d*)([+-])$').firstMatch(formula);
    if (caret != null) {
      final magnitude = caret.group(1)!.isEmpty ? 1 : int.parse(caret.group(1)!);
      if (magnitude == 0) throw const FormulaParseException('Charge cannot be zero.');
      final sign = caret.group(2) == '+' ? 1 : -1;
      return (formula.substring(0, caret.start), sign * magnitude);
    }

    // Conventional monatomic ion notation: Fe3+, Ca2+, Al3+, O2-.
    // Multi-atom ions should use an explicit caret when the charge magnitude
    // is greater than one (for example SO4^2-), avoiding ambiguity with counts.
    final monatomicCharge = RegExp(r'^([A-Z][a-z]?)(\d+)([+-])$').firstMatch(formula);
    if (monatomicCharge != null && _knownSymbols.contains(monatomicCharge.group(1))) {
      final magnitude = int.parse(monatomicCharge.group(2)!);
      if (magnitude == 0) throw const FormulaParseException('Charge cannot be zero.');
      final sign = monatomicCharge.group(3) == '+' ? 1 : -1;
      return (monatomicCharge.group(1)!, sign * magnitude);
    }

    // Bracketed complex ions commonly write their charge after the closing bracket.
    final bracketCharge = RegExp(r'(\])(\d+)([+-])$').firstMatch(formula);
    if (bracketCharge != null) {
      final magnitude = int.parse(bracketCharge.group(2)!);
      final sign = bracketCharge.group(3) == '+' ? 1 : -1;
      return (formula.substring(0, bracketCharge.start + 1), sign * magnitude);
    }

    if (formula.endsWith('+')) return (formula.substring(0, formula.length - 1), 1);
    if (formula.endsWith('-')) return (formula.substring(0, formula.length - 1), -1);
    return (formula, 0);
  }

  static bool _isDigit(int codeUnit) => codeUnit >= 48 && codeUnit <= 57;
}

class _SegmentParser {
  _SegmentParser(this.source, this.knownSymbols);

  final String source;
  final Set<String> knownSymbols;
  int index = 0;

  Map<String, int> parse() {
    final result = _parseGroup();
    if (index != source.length) {
      throw FormulaParseException('Unexpected character "${source[index]}".', position: index);
    }
    if (result.isEmpty) throw const FormulaParseException('Formula has no atoms.');
    return result;
  }

  Map<String, int> _parseGroup([String? expectedClosing]) {
    final result = <String, int>{};
    while (index < source.length) {
      final char = source[index];
      if (char == ')' || char == ']') {
        if (expectedClosing == null || char != expectedClosing) {
          throw FormulaParseException('Unexpected closing bracket "$char".', position: index);
        }
        index++;
        return result;
      }

      if (char == '(' || char == '[') {
        final closing = char == '(' ? ')' : ']';
        index++;
        final nested = _parseGroup(closing);
        if (nested.isEmpty) {
          throw FormulaParseException('Empty group is not valid.', position: index);
        }
        final multiplier = _readCount();
        nested.forEach((symbol, count) {
          result.update(symbol, (existing) => existing + count * multiplier,
              ifAbsent: () => count * multiplier);
        });
        continue;
      }

      if (!_isUppercase(char)) {
        throw FormulaParseException('Expected an element symbol or group at "$char".', position: index);
      }
      final start = index++;
      while (index < source.length && _isLowercase(source[index])) {
        index++;
      }
      final symbol = source.substring(start, index);
      if (!knownSymbols.contains(symbol)) {
        throw FormulaParseException('Unknown element symbol "$symbol".', position: start);
      }
      final count = _readCount();
      result.update(symbol, (existing) => existing + count, ifAbsent: () => count);
    }

    if (expectedClosing != null) {
      throw FormulaParseException('Missing closing bracket "$expectedClosing".', position: index);
    }
    return result;
  }

  int _readCount() {
    final start = index;
    while (index < source.length && _isDigit(source[index])) {
      index++;
    }
    if (start == index) return 1;
    final value = int.parse(source.substring(start, index));
    if (value <= 0) {
      throw FormulaParseException('Atom/group count must be positive.', position: start);
    }
    return value;
  }

  bool _isUppercase(String value) => value.codeUnitAt(0) >= 65 && value.codeUnitAt(0) <= 90;
  bool _isLowercase(String value) => value.codeUnitAt(0) >= 97 && value.codeUnitAt(0) <= 122;
  bool _isDigit(String value) => value.codeUnitAt(0) >= 48 && value.codeUnitAt(0) <= 57;
}
