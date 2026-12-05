import 'element.dart';

/// Centralized search, classification, and filtering rules for the element
/// catalogue. The current teaching classification is mutually exclusive:
/// halogens and noble gases are counted as nonmetals, while metalloids remain
/// a separate class. Borderline elements follow the bundled category dataset.
enum ElementFilter {
  all,
  metals,
  nonmetals,
  metalloids,
  halogens,
  nobleGases,
  lanthanides,
  actinides,
}

class ElementCatalog {
  const ElementCatalog._();

  static const String classificationScheme = 'CHEMVERSE teaching scheme v1';

  static const Set<String> _nonmetalCategories = {
    'Nonmetal',
    'Halogen',
    'Noble gas',
  };

  static const Set<String> _metalCategories = {
    'Alkali metal',
    'Alkaline earth metal',
    'Transition metal',
    'Post-transition metal',
    'Lanthanide',
    'Actinide',
  };

  static String normalizeSearch(String value) {
    const digits = <String, String>{
      '۰': '0',
      '۱': '1',
      '۲': '2',
      '۳': '3',
      '۴': '4',
      '۵': '5',
      '۶': '6',
      '۷': '7',
      '۸': '8',
      '۹': '9',
      '٠': '0',
      '١': '1',
      '٢': '2',
      '٣': '3',
      '٤': '4',
      '٥': '5',
      '٦': '6',
      '٧': '7',
      '٨': '8',
      '٩': '9',
      '²': '2',
      '³': '3',
      '⁴': '4',
      '⁵': '5',
      '⁶': '6',
      '⁷': '7',
      '⁸': '8',
      '⁹': '9',
      '⁺': '+',
      '⁻': '-',
    };

    var normalized = value
        .trim()
        .toLowerCase()
        .replaceAll('ي', 'ی')
        .replaceAll('ى', 'ی')
        .replaceAll('ك', 'ک')
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');

    for (final entry in digits.entries) {
      normalized = normalized.replaceAll(entry.key, entry.value);
    }
    return normalized.replaceAll(RegExp(r'\s+'), ' ');
  }

  /// A query such as Fe3+, Fe^3+, or Cl- resolves to its element record.
  /// This is lookup convenience only; it does not claim that the ion itself
  /// has a curated CHEMVERSE ion record yet.
  static String elementTokenFromIonQuery(String query) {
    final match = RegExp(r'^([a-z]{1,2})(?:\^?\d*)[+-]$').firstMatch(query);
    return match?.group(1) ?? query;
  }

  static bool matchesQuery(ChemicalElement element, String rawQuery) {
    final query = normalizeSearch(rawQuery);
    if (query.isEmpty) return true;

    final token = elementTokenFromIonQuery(query);
    final groupQuery = RegExp(r'^group\s*:\s*(\d+)$').firstMatch(query);
    if (groupQuery != null) {
      return element.group == int.tryParse(groupQuery.group(1)!);
    }
    final periodQuery = RegExp(r'^period\s*:\s*(\d+)$').firstMatch(query);
    if (periodQuery != null) {
      return element.period == int.tryParse(periodQuery.group(1)!);
    }
    final blockQuery = RegExp(r'^block\s*:\s*([spdf])$').firstMatch(query);
    if (blockQuery != null) {
      return element.block == blockQuery.group(1);
    }
    return element.symbol.toLowerCase().contains(token) ||
        element.name.toLowerCase().contains(query) ||
        normalizeSearch(element.nameFa).contains(query) ||
        element.atomicNumber.toString() == query;
  }

  static bool matchesFilter(ChemicalElement element, ElementFilter filter) {
    switch (filter) {
      case ElementFilter.all:
        return true;
      case ElementFilter.metals:
        return _metalCategories.contains(element.category);
      case ElementFilter.nonmetals:
        return _nonmetalCategories.contains(element.category);
      case ElementFilter.metalloids:
        return element.category == 'Metalloid';
      case ElementFilter.halogens:
        return element.category == 'Halogen';
      case ElementFilter.nobleGases:
        return element.category == 'Noble gas';
      case ElementFilter.lanthanides:
        return element.category == 'Lanthanide';
      case ElementFilter.actinides:
        return element.category == 'Actinide';
    }
  }

  static List<ChemicalElement> filter(
    Iterable<ChemicalElement> elements, {
    String query = '',
    ElementFilter category = ElementFilter.all,
    int? group,
    int? period,
    String? block,
  }) {
    return elements
        .where((element) => matchesQuery(element, query))
        .where((element) => matchesFilter(element, category))
        .where((element) => group == null || element.group == group)
        .where((element) => period == null || element.period == period)
        .where((element) => block == null || element.block == block)
        .toList(growable: false);
  }

  static int nonmetalCount(Iterable<ChemicalElement> elements) =>
      elements.where((element) => _nonmetalCategories.contains(element.category)).length;

  static int countForFilter(
    Iterable<ChemicalElement> elements,
    ElementFilter filter,
  ) => elements.where((element) => matchesFilter(element, filter)).length;
}
