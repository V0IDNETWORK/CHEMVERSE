import 'element.dart';
import 'scientific_value.dart';

class ElementDatasetValidator {
  const ElementDatasetValidator._();

  static const _blocks = {'s', 'p', 'd', 'f'};
  static const _categories = {
    'Alkali metal',
    'Alkaline earth metal',
    'Transition metal',
    'Post-transition metal',
    'Metalloid',
    'Nonmetal',
    'Halogen',
    'Noble gas',
    'Lanthanide',
    'Actinide',
  };

  static void validate(
    List<ChemicalElement> elements, {
    List<ScientificSource> sources = const [],
  }) {
    if (elements.length != 118) {
      throw FormatException(
        'Expected 118 element records, received ${elements.length}.',
      );
    }

    final symbols = <String>{};
    final names = <String>{};
    final persianNames = <String>{};
    final positions = <String>{};

    for (var index = 0; index < elements.length; index++) {
      final element = elements[index];
      final number = index + 1;
      if (element.atomicNumber != number) {
        throw FormatException(
          'Atomic numbers must be contiguous and ordered; expected $number, found ${element.atomicNumber}.',
        );
      }
      if (!RegExp(r'^[A-Z][a-z]?$').hasMatch(element.symbol) ||
          !symbols.add(element.symbol)) {
        throw FormatException('Invalid or duplicate symbol: ${element.symbol}.');
      }
      if (element.name.trim().isEmpty || !names.add(element.name)) {
        throw FormatException('Missing or duplicate English name at Z=$number.');
      }
      if (element.nameFa.trim().isEmpty || !persianNames.add(element.nameFa)) {
        throw FormatException('Missing or duplicate Persian name at Z=$number.');
      }
      if (element.period < 1 || element.period > 7) {
        throw FormatException('Invalid period at ${element.symbol}.');
      }
      if (element.tableRow < 1 || element.tableRow > 9 ||
          element.tableColumn < 1 || element.tableColumn > 18) {
        throw FormatException('Invalid table coordinate at ${element.symbol}.');
      }
      if (!positions.add('${element.tableRow}:${element.tableColumn}')) {
        throw FormatException('Duplicate periodic-table cell at ${element.symbol}.');
      }
      if (element.atomicNumber >= 58 && element.atomicNumber <= 71 &&
          (element.tableRow != 8 ||
              element.tableColumn != element.atomicNumber - 54)) {
        throw FormatException('Incorrect lanthanoid-series position at ${element.symbol}.');
      }
      if (element.atomicNumber >= 90 && element.atomicNumber <= 103 &&
          (element.tableRow != 9 ||
              element.tableColumn != element.atomicNumber - 86)) {
        throw FormatException('Incorrect actinoid-series position at ${element.symbol}.');
      }
      if (element.atomicNumber == 57 &&
          (element.tableRow != 6 || element.tableColumn != 3 || element.group != 3)) {
        throw const FormatException('Lanthanum must occupy period 6, group 3.');
      }
      if (element.atomicNumber == 89 &&
          (element.tableRow != 7 || element.tableColumn != 3 || element.group != 3)) {
        throw const FormatException('Actinium must occupy period 7, group 3.');
      }
      if (element.group == null && element.block != 'f') {
        throw FormatException('A missing group is only allowed for f-block series at ${element.symbol}.');
      }
      if (element.group != null &&
          (element.group! < 1 || element.group! > 18)) {
        throw FormatException('Invalid group at ${element.symbol}.');
      }
      if (!_blocks.contains(element.block)) {
        throw FormatException('Invalid block at ${element.symbol}.');
      }
      if (!_categories.contains(element.category)) {
        throw FormatException('Unknown category at ${element.symbol}.');
      }
      if ((element.category == 'Lanthanide' ||
              element.category == 'Actinide') &&
          element.atomicNumber != 57 && element.atomicNumber != 89 &&
          element.block != 'f') {
        throw FormatException('The ${element.category} ${element.symbol} must be in f-block.');
      }

      if ((element.atomicNumber == 57 || element.atomicNumber == 89) &&
          element.block != 'd') {
        throw FormatException('La and Ac must be d-block in the selected group-3 scheme.');
      }

      final weight = element.standardAtomicWeight;
      if (weight == null) {
        final nuclideSourceUrl = Uri.tryParse(element.nuclideNumberSourceUrl ?? '');
        final hasNuclideSource = sources.any((source) =>
            source.name == element.nuclideNumberSource &&
            source.url == element.nuclideNumberSourceUrl &&
            source.editionDate == element.nuclideNumberEditionDate);
        if (element.standardAtomicWeightUncertainty != null ||
            element.massSource != null ||
            element.massSourceUrl != null ||
            element.massRetrievedAt != null ||
            element.representativeNuclideMassNumber == null ||
            element.representativeNuclideMassNumber! <= 0 ||
            element.nuclideNumberSource == null ||
            nuclideSourceUrl == null || nuclideSourceUrl.scheme != 'https' ||
            element.nuclideNumberEditionDate == null ||
            DateTime.tryParse(element.nuclideNumberEditionDate!) == null ||
            !hasNuclideSource) {
          throw FormatException('Inconsistent unavailable-weight metadata at ${element.symbol}.');
        }
      } else {
        final parsedWeight = double.tryParse(weight);
        final uncertainty = element.standardAtomicWeightUncertainty;
        final parsedUncertainty = uncertainty == null
            ? null
            : double.tryParse(uncertainty);
        final sourceUrl = Uri.tryParse(element.massSourceUrl ?? '');
        final retrievedAt = DateTime.tryParse(element.massRetrievedAt ?? '');
        final hasMassSource = sources.any((source) =>
            source.name == element.massSource &&
            source.url == element.massSourceUrl &&
            source.retrievedAt == element.massRetrievedAt);
        if (parsedWeight == null || parsedWeight <= 0 ||
            parsedUncertainty == null || parsedUncertainty < 0 ||
            sourceUrl == null || sourceUrl.scheme != 'https' ||
            retrievedAt == null ||
            element.massSource == null ||
            element.massSourceUrl == null ||
            element.massRetrievedAt == null ||
            !hasMassSource ||
            element.representativeNuclideMassNumber != null) {
          throw FormatException('Invalid atomic-weight value or provenance at ${element.symbol}.');
        }
      }
    }
  }
}
