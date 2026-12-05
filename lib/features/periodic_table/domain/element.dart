import 'scientific_value.dart';

class ChemicalElement {
  const ChemicalElement({
    required this.atomicNumber,
    required this.symbol,
    required this.name,
    required this.nameFa,
    required this.group,
    required this.period,
    required this.tableRow,
    required this.tableColumn,
    required this.block,
    required this.category,
    required this.standardAtomicWeight,
    required this.standardAtomicWeightUncertainty,
    required this.representativeNuclideMassNumber,
    required this.massSource,
    this.massSourceUrl,
    this.massRetrievedAt,
    required this.nuclideNumberSource,
    this.nuclideNumberSourceUrl,
    this.nuclideNumberEditionDate,
  });

  final int atomicNumber;
  final String symbol;
  final String name;
  final String nameFa;
  final int? group;
  final int period;
  final int tableRow;
  final int tableColumn;
  final String block;
  final String category;
  final String? standardAtomicWeight;
  final String? standardAtomicWeightUncertainty;
  final int? representativeNuclideMassNumber;
  final String? massSource;
  final String? massSourceUrl;
  final String? massRetrievedAt;
  final String? nuclideNumberSource;
  final String? nuclideNumberSourceUrl;
  final String? nuclideNumberEditionDate;

  bool get hasStandardAtomicWeight => standardAtomicWeight != null;

  ScientificValue<String> get standardAtomicWeightData {
    final value = standardAtomicWeight;
    if (value == null) {
      return const ScientificValue<String>(
        value: null,
        status: ScientificDataStatus.unavailable,
        definition: 'Standard atomic weight is not assigned by CIAAW for this element.',
        unit: '1',
        notes: 'A representative nuclide mass number is not a standard atomic weight.',
      );
    }
    return ScientificValue<String>(
      value: value,
      status: ScientificDataStatus.recommended,
      definition: 'CIAAW abridged standard atomic weight; relative atomic mass.',
      unit: '1',
      sourceName: massSource,
      sourceUrl: massSourceUrl,
      uncertainty: standardAtomicWeightUncertainty,
      retrievedAt: massRetrievedAt,
    );
  }

  ScientificValue<int> get representativeNuclideMassNumberData {
    final massNumber = representativeNuclideMassNumber;
    if (massNumber == null) {
      return const ScientificValue<int>(
        value: null,
        status: ScientificDataStatus.unavailable,
        definition: 'No representative nuclide mass number is provided.',
        unit: '1',
      );
    }
    return ScientificValue<int>(
      value: massNumber,
      status: ScientificDataStatus.recommended,
      definition: 'Mass number of the nuclide listed by the IUPAC periodic table for elements without a standard atomic weight.',
      unit: '1',
      sourceName: nuclideNumberSource,
      sourceUrl: nuclideNumberSourceUrl,
      sourceEditionDate: nuclideNumberEditionDate,
      notes: 'This is a nuclide mass number, not a standard atomic weight.',
    );
  }

  String get atomicWeightLabel {
    final weight = standardAtomicWeight;
    if (weight != null) {
      final uncertainty = standardAtomicWeightUncertainty;
      return uncertainty == null ? weight : '$weight ± $uncertainty';
    }
    final massNumber = representativeNuclideMassNumber;
    return massNumber == null ? '—' : '[$massNumber]';
  }

  String displayName({required bool persian}) => persian ? nameFa : name;

  factory ChemicalElement.fromJson(Map<String, Object?> json) {
    return ChemicalElement(
      atomicNumber: json['atomicNumber']! as int,
      symbol: json['symbol']! as String,
      name: json['name']! as String,
      nameFa: json['nameFa']! as String,
      group: json['group'] as int?,
      period: json['period']! as int,
      tableRow: json['tableRow']! as int,
      tableColumn: json['tableColumn']! as int,
      block: json['block']! as String,
      category: json['category']! as String,
      standardAtomicWeight: json['standardAtomicWeight'] as String?,
      standardAtomicWeightUncertainty:
          json['standardAtomicWeightUncertainty'] as String?,
      representativeNuclideMassNumber:
          json['representativeNuclideMassNumber'] as int?,
      massSource: json['massSource'] as String?,
      massSourceUrl: json['massSourceUrl'] as String?,
      massRetrievedAt: json['massRetrievedAt'] as String?,
      nuclideNumberSource: json['nuclideNumberSource'] as String?,
      nuclideNumberSourceUrl: json['nuclideNumberSourceUrl'] as String?,
      nuclideNumberEditionDate: json['nuclideNumberEditionDate'] as String?,
    );
  }
}
