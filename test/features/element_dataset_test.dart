import 'package:chemverse/features/periodic_table/data/element_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads and validates all 118 source-attributed element records', () async {
    final dataset = await const ElementRepository().loadDataset();

    expect(dataset.elements, hasLength(118));
    expect(dataset.version, '1.2.0');
    expect(dataset.classificationScheme, contains('compact'));
    expect(dataset.classificationNote, contains('group 3'));
    expect(dataset.sources, hasLength(greaterThanOrEqualTo(2)));

    final hydrogen = dataset.elements[0];
    expect(hydrogen.standardAtomicWeightData.value, '1.0080');
    expect(
      hydrogen.standardAtomicWeightData.sourceUrl,
      'https://ciaaw.org/abridged-atomic-weights.htm',
    );
    expect(hydrogen.standardAtomicWeightData.retrievedAt, '2026-12-05');

    final technetium = dataset.elements[42];
    expect(technetium.standardAtomicWeightData.value, isNull);
    expect(
      technetium.representativeNuclideMassNumberData.value,
      97,
    );
    expect(
      technetium.representativeNuclideMassNumberData.sourceEditionDate,
      '2022-05-04',
    );
  });

  test('lanthanoid and actinoid rows align under groups 4 through 17', () async {
    final elements = (await const ElementRepository().loadDataset()).elements;
    final bySymbol = {for (final element in elements) element.symbol: element};

    expect((bySymbol['La']!.tableRow, bySymbol['La']!.tableColumn), (6, 3));
    expect(bySymbol['La']!.block, 'd');
    expect((bySymbol['Ac']!.tableRow, bySymbol['Ac']!.tableColumn), (7, 3));
    expect(bySymbol['Ac']!.block, 'd');
    expect((bySymbol['Ce']!.tableRow, bySymbol['Ce']!.tableColumn), (8, 4));
    expect((bySymbol['Lu']!.tableRow, bySymbol['Lu']!.tableColumn), (8, 17));
    expect((bySymbol['Th']!.tableRow, bySymbol['Th']!.tableColumn), (9, 4));
    expect((bySymbol['Lr']!.tableRow, bySymbol['Lr']!.tableColumn), (9, 17));
  });
}
