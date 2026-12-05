import 'package:chemverse/features/calculators/domain/molar_mass_calculator.dart';
import 'package:chemverse/features/equation_balancer/domain/equation_balancer.dart';

/// Mass-based limiting-reactant and theoretical-yield calculations.
/// Masses are user-supplied experimental inputs; outputs are theoretical.
class StoichiometryCalculator {
  StoichiometryCalculator(this._molarMassCalculator);

  final MolarMassCalculator _molarMassCalculator;

  StoichiometryResult calculate({
    required EquationBalanceResult balancedReaction,
    required Map<String, double> reactantMassesGrams,
  }) {
    if (reactantMassesGrams.length != balancedReaction.reactants.length) {
      throw ArgumentError('Enter a mass for every reactant in the balanced equation.');
    }

    final reactantMoles = <String, double>{};
    final reactionExtents = <String, double>{};
    for (final reactant in balancedReaction.reactants) {
      final mass = reactantMassesGrams[reactant.formula];
      if (mass == null || !mass.isFinite || mass <= 0) {
        throw ArgumentError('Mass for ${reactant.formula} must be finite and greater than zero.');
      }
      final molarMass = _molarMassCalculator
          .calculate(_stripState(reactant.formula))
          .molarMass
          .toDouble();
      final moles = mass / molarMass;
      final extent = moles / reactant.coefficient;
      if (!moles.isFinite || moles <= 0 || !extent.isFinite || extent <= 0) {
        throw ArgumentError('The calculated amount for ${reactant.formula} is outside the supported numeric range.');
      }
      reactantMoles[reactant.formula] = moles;
      reactionExtents[reactant.formula] = extent;
    }

    final limitingReactant = reactionExtents.entries.reduce(
      (current, next) => next.value < current.value ? next : current,
    );
    final extent = limitingReactant.value;
    final products = <TheoreticalProductYield>[];
    for (final product in balancedReaction.products) {
      final productMoles = extent * product.coefficient;
      final molarMass = _molarMassCalculator
          .calculate(_stripState(product.formula))
          .molarMass
          .toDouble();
      final massGrams = productMoles * molarMass;
      if (!productMoles.isFinite || productMoles <= 0 ||
          !massGrams.isFinite || massGrams <= 0) {
        throw ArgumentError('The theoretical yield for ${product.formula} is outside the supported numeric range.');
      }
      products.add(TheoreticalProductYield(
        formula: product.formula,
        amountMol: productMoles,
        massGrams: massGrams,
      ));
    }

    return StoichiometryResult(
      limitingReactant: limitingReactant.key,
      reactantMoles: Map.unmodifiable(reactantMoles),
      theoreticalProducts: List.unmodifiable(products),
      reactionExtentMol: extent,
    );
  }
}

class StoichiometryResult {
  const StoichiometryResult({
    required this.limitingReactant,
    required this.reactantMoles,
    required this.theoreticalProducts,
    required this.reactionExtentMol,
  });

  final String limitingReactant;
  final Map<String, double> reactantMoles;
  final List<TheoreticalProductYield> theoreticalProducts;
  final double reactionExtentMol;
}

class TheoreticalProductYield {
  const TheoreticalProductYield({required this.formula, required this.amountMol, required this.massGrams});

  final String formula;
  final double amountMol;
  final double massGrams;
}

String _stripState(String formula) => formula.replaceFirst(RegExp(r'\((?:aq|s|l|g)\)$', caseSensitive: false), '');
