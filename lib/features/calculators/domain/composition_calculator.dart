import 'dart:math' as math;

import 'package:chemverse/features/periodic_table/domain/element.dart';

import 'chemical_formula_parser.dart';
import 'molar_mass_calculator.dart';

class EmpiricalFormulaResult {
  const EmpiricalFormulaResult({
    required this.formula,
    required this.massPercentages,
    required this.moleRatios,
    required this.multiplier,
    required this.inputPercentageTotal,
  });

  final String formula;
  final Map<String, double> massPercentages;
  final Map<String, double> moleRatios;
  final int multiplier;
  final double inputPercentageTotal;
}

/// Result of inferring a molecular formula from empirical composition and
/// a supplied molecular molar mass.
class MolecularFormulaResult {
  const MolecularFormulaResult({
    required this.formula,
    required this.empiricalFormula,
    required this.empiricalMolarMass,
    required this.suppliedMolecularMolarMass,
    required this.multiplier,
    required this.massRatio,
  });

  final String formula;
  final String empiricalFormula;
  final double empiricalMolarMass;
  final double suppliedMolecularMolarMass;
  final int multiplier;
  final double massRatio;
}

/// Deterministic mass-composition tools.
///
/// Empirical-formula ratios are approximated using the smallest integer
/// multiplier up to 24 with an absolute ratio error no greater than 0.03.
/// This is an educational inference, not a substitute for uncertainty-aware
/// analysis of experimental elemental-analysis data.
class CompositionCalculator {
  CompositionCalculator({
    required Iterable<ChemicalElement> elements,
    required MolarMassCalculator molarMassCalculator,
  })  : _elements = {for (final element in elements) element.symbol: element},
        _molarMassCalculator = molarMassCalculator;

  final Map<String, ChemicalElement> _elements;
  final MolarMassCalculator _molarMassCalculator;

  Map<String, double> percentageComposition(String formula) {
    final result = _molarMassCalculator.calculate(formula);
    final total = result.molarMass.toDouble();
    if (!total.isFinite || total <= 0) {
      throw ArgumentError('Formula molar mass must be positive and finite.');
    }

    final percentages = <String, double>{};
    for (final contribution in result.contributions) {
      final percentage = contribution.totalMass.toDouble() / total * 100;
      if (!percentage.isFinite || percentage < 0) {
        throw ArgumentError('Element mass percentage is outside the supported range.');
      }
      percentages[contribution.symbol] = percentage;
    }
    return Map.unmodifiable(_hillOrdered(percentages));
  }

  /// Derives a molecular formula from an empirical formula and an
  /// experimentally supplied molar mass. A nearest-integer factor is accepted
  /// only within a documented relative tolerance (0.5%, with a 0.01 floor).
  MolecularFormulaResult molecularFormulaFromEmpirical({
    required String empiricalFormula,
    required double molecularMolarMassGPerMol,
  }) {
    if (!molecularMolarMassGPerMol.isFinite ||
        molecularMolarMassGPerMol <= 0) {
      throw ArgumentError('Molecular molar mass must be positive and finite.');
    }

    final empiricalResult = _molarMassCalculator.calculate(empiricalFormula);
    final empiricalComposition = ChemicalFormulaParser(_elements.values)
        .parse(empiricalFormula);
    if (empiricalComposition.charge != 0 || empiricalComposition.atoms.isEmpty) {
      throw ArgumentError('A neutral empirical formula is required.');
    }

    final empiricalMass = empiricalResult.molarMass.toDouble();
    final ratio = molecularMolarMassGPerMol / empiricalMass;
    if (!ratio.isFinite || ratio < 1) {
      throw ArgumentError('Molecular molar mass cannot be below empirical formula mass.');
    }
    final multiplier = ratio.round();
    if (multiplier < 1 || multiplier > 99) {
      throw ArgumentError('The molecular formula multiplier is outside the supported range.');
    }
    final tolerance = math.max(0.01, multiplier * 0.005).toDouble();
    if ((ratio - multiplier).abs() > tolerance) {
      throw ArgumentError(
        'The supplied molar mass is not sufficiently close to an integer multiple of the empirical formula mass.',
      );
    }

    final atomCounts = <String, int>{
      for (final entry in empiricalComposition.atoms.entries)
        entry.key: entry.value * multiplier,
    };
    final formula = _hillOrdered(atomCounts).entries.map((entry) {
      return entry.value == 1 ? entry.key : '${entry.key}${entry.value}';
    }).join();

    return MolecularFormulaResult(
      formula: formula,
      empiricalFormula: empiricalFormula,
      empiricalMolarMass: empiricalMass,
      suppliedMolecularMolarMass: molecularMolarMassGPerMol,
      multiplier: multiplier,
      massRatio: ratio,
    );
  }

  EmpiricalFormulaResult empiricalFormulaFromMassPercentages(
    Map<String, double> massPercentages,
  ) {
    if (massPercentages.length < 2) {
      throw ArgumentError('At least two elements are required for an empirical formula.');
    }

    final normalized = <String, double>{};
    var total = 0.0;
    for (final entry in massPercentages.entries) {
      final symbol = entry.key;
      final percentage = entry.value;
      if (!_elements.containsKey(symbol)) {
        throw ArgumentError.value(symbol, 'symbol', 'Unknown element symbol.');
      }
      if (!percentage.isFinite || percentage <= 0) {
        throw ArgumentError.value(percentage, 'mass percentage', 'Must be positive and finite.');
      }
      // This also enforces the app's policy: do not substitute representative
      // mass numbers when no CIAAW standard atomic weight exists.
      final molarMass = _molarMassCalculator.calculate(symbol).molarMass.toDouble();
      if (!molarMass.isFinite || molarMass <= 0) {
        throw ArgumentError('Element molar mass is unavailable or invalid.');
      }
      normalized[symbol] = percentage;
      total += percentage;
    }

    if (!total.isFinite || total < 98.5 || total > 101.5) {
      throw ArgumentError('Entered mass percentages must sum to approximately 100%.');
    }

    final moleAmounts = <String, double>{
      for (final entry in normalized.entries)
        entry.key: entry.value /
            _molarMassCalculator.calculate(entry.key).molarMass.toDouble(),
    };
    final minimum = moleAmounts.values.reduce((a, b) => math.min(a, b).toDouble());
    if (!minimum.isFinite || minimum <= 0) {
      throw ArgumentError('Mole ratios could not be calculated.');
    }

    final ratios = <String, double>{
      for (final entry in moleAmounts.entries) entry.key: entry.value / minimum,
    };
    var chosenMultiplier = 0;
    Map<String, int>? chosenCounts;
    for (var multiplier = 1; multiplier <= 24; multiplier++) {
      final counts = <String, int>{};
      var maximumError = 0.0;
      var valid = true;
      for (final entry in ratios.entries) {
        final scaled = entry.value * multiplier;
        final rounded = scaled.round();
        if (!scaled.isFinite || rounded < 1 || rounded > 99) {
          valid = false;
          break;
        }
        final error = (scaled - rounded).abs();
        if (error > maximumError) maximumError = error;
        counts[entry.key] = rounded;
      }
      if (valid && maximumError <= 0.03) {
        chosenMultiplier = multiplier;
        chosenCounts = counts;
        break;
      }
    }

    if (chosenCounts == null) {
      throw ArgumentError(
        'The measured ratios do not fit a small-integer empirical formula within the supported tolerance.',
      );
    }

    final divisor = chosenCounts.values.reduce(_gcd);
    final reduced = <String, int>{
      for (final entry in chosenCounts.entries) entry.key: entry.value ~/ divisor,
    };
    final formula = _hillOrdered(reduced).entries.map((entry) {
      return entry.value == 1 ? entry.key : '${entry.key}${entry.value}';
    }).join();

    return EmpiricalFormulaResult(
      formula: formula,
      massPercentages: Map.unmodifiable(_hillOrdered(normalized)),
      moleRatios: Map.unmodifiable(_hillOrdered(ratios)),
      multiplier: chosenMultiplier,
      inputPercentageTotal: total,
    );
  }

  Map<String, T> _hillOrdered<T>(Map<String, T> values) {
    final symbols = values.keys.toList();
    symbols.sort((a, b) {
      if (values.containsKey('C')) {
        if (a == 'C' && b != 'C') return -1;
        if (b == 'C' && a != 'C') return 1;
        if (a == 'H' && b != 'H') return -1;
        if (b == 'H' && a != 'H') return 1;
      }
      return a.compareTo(b);
    });
    return {for (final symbol in symbols) symbol: values[symbol]!};
  }

  int _gcd(int a, int b) {
    var left = a.abs();
    var right = b.abs();
    while (right != 0) {
      final remainder = left % right;
      left = right;
      right = remainder;
    }
    return left == 0 ? 1 : left;
  }
}
