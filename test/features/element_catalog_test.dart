import 'package:chemverse/features/periodic_table/data/element_repository.dart';
import 'package:chemverse/features/periodic_table/domain/element.dart';
import 'package:chemverse/features/periodic_table/domain/element_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<ChemicalElement> elements;

  setUpAll(() async {
    elements = await const ElementRepository().loadElements();
  });

  test('Persian and Arabic digits normalize to Latin digits', () {
    expect(ElementCatalog.normalizeSearch('  عدد ۲۶ '), 'عدد 26');
    expect(ElementCatalog.normalizeSearch('عدد ٢٦'), 'عدد 26');
  });

  test('Arabic yeh and kaf normalize to Persian forms', () {
    expect(ElementCatalog.normalizeSearch('كيما'), 'کیما');
    expect(ElementCatalog.normalizeSearch('علي'), 'علی');
  });

  test('common ion notation resolves to the element token', () {
    expect(ElementCatalog.elementTokenFromIonQuery('fe3+'), 'fe');
    expect(ElementCatalog.elementTokenFromIonQuery('fe^3+'), 'fe');
    expect(ElementCatalog.elementTokenFromIonQuery('cl-'), 'cl');
    expect(ElementCatalog.elementTokenFromIonQuery('sulfate'), 'sulfate');
  });

  test('classification scheme counts nonmetals from the dataset', () {
    expect(elements, hasLength(118));
    expect(ElementCatalog.nonmetalCount(elements), 20);
    expect(
      ElementCatalog.countForFilter(
        elements,
        ElementFilter.metalloids,
      ),
      7,
    );
  });

  test('filters metals, nonmetals, and f-block series without overlap', () {
    final metals = ElementCatalog.filter(
      elements,
      category: ElementFilter.metals,
    );
    final nonmetals = ElementCatalog.filter(
      elements,
      category: ElementFilter.nonmetals,
    );
    final lanthanides = ElementCatalog.filter(
      elements,
      category: ElementFilter.lanthanides,
    );

    expect(metals.length, 91);
    expect(nonmetals.length, 20);
    expect(lanthanides.length, 15);
    expect(
      metals.map((item) => item.atomicNumber).toSet().intersection(
        nonmetals.map((item) => item.atomicNumber).toSet(),
      ),
      isEmpty,
    );
  });
  test('group, period, and block search qualifiers work', () {
    final iron = elements.firstWhere((element) => element.symbol == 'Fe');
    final lanthanide = elements.firstWhere((element) => element.symbol == 'Ce');
    expect(ElementCatalog.matchesQuery(iron, 'group:8'), isTrue);
    expect(ElementCatalog.matchesQuery(iron, 'period:4'), isTrue);
    expect(ElementCatalog.matchesQuery(iron, 'block:d'), isTrue);
    expect(ElementCatalog.matchesQuery(iron, 'Fe²⁺'), isTrue);
    expect(ElementCatalog.matchesQuery(lanthanide, 'block:f'), isTrue);
    expect(ElementCatalog.matchesQuery(iron, 'period:6'), isFalse);
  });

  test('CIAAW weight carries a recommended status and source provenance', () {
    final hydrogen = elements.firstWhere((element) => element.symbol == 'H');
    final data = hydrogen.standardAtomicWeightData;
    expect(data.value, '1.0080');
    expect(data.unit, '1');
    expect(data.status.name, 'recommended');
    expect(data.sourceName, 'CIAAW Standard Atomic Weights 2024');
    expect(data.sourceUrl, 'https://ciaaw.org/abridged-atomic-weights.htm');
    expect(data.uncertainty, '0.0002');
  });

  test('unassigned standard atomic weight is explicitly unavailable', () {
    final technetium = elements.firstWhere((element) => element.symbol == 'Tc');
    final data = technetium.standardAtomicWeightData;
    expect(data.value, isNull);
    expect(data.isAvailable, isFalse);
    expect(data.status.name, 'unavailable');
    expect(technetium.atomicWeightLabel, '[97]');
    expect(technetium.representativeNuclideMassNumberData.sourceName, contains('IUPAC'));
    expect(technetium.standardAtomicWeightData.value, isNull);
  });

}
