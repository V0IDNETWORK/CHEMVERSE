import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/element.dart';
import '../domain/element_dataset.dart';
import 'element_repository.dart';

final elementRepositoryProvider = Provider<ElementRepository>(
  (ref) => const ElementRepository(),
);

final elementDatasetProvider = FutureProvider<ElementDataset>((ref) {
  return ref.watch(elementRepositoryProvider).loadDataset();
});

final elementsProvider = FutureProvider<List<ChemicalElement>>((ref) async {
  return (await ref.watch(elementDatasetProvider.future)).elements;
});
