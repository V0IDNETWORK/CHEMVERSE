import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/element.dart';
import '../domain/element_dataset.dart';
import '../domain/element_dataset_validator.dart';
import '../domain/scientific_value.dart';

class ElementRepository {
  const ElementRepository({AssetBundle? bundle}) : _bundle = bundle;

  final AssetBundle? _bundle;

  Future<ElementDataset> loadDataset() async {
    final jsonText = await (_bundle ?? rootBundle)
        .loadString('assets/data/elements.json');
    final root = jsonDecode(jsonText) as Map<String, Object?>;
    final rawElements = root['elements']! as List<Object?>;
    final elements = rawElements
        .map((entry) => ChemicalElement.fromJson(entry! as Map<String, Object?>))
        .toList(growable: false);

    final rawSources = root['sources'];
    if (rawSources is! List<Object?> || rawSources.isEmpty) {
      throw const FormatException('Element dataset source metadata is missing.');
    }
    final sources = rawSources
        .map((entry) => ScientificSource.fromJson(entry! as Map<String, Object?>))
        .toList(growable: false);
    ElementDatasetValidator.validate(elements, sources: sources);

    final version = root['datasetVersion'];
    final updatedAt = root['updatedAt'];
    final classificationScheme = root['classificationScheme'];
    final classificationNote = root['classificationNote'];
    if (version is! String || version.trim().isEmpty ||
        updatedAt is! String || updatedAt.trim().isEmpty ||
        classificationScheme is! String || classificationScheme.trim().isEmpty ||
        classificationNote is! String || classificationNote.trim().isEmpty) {
      throw const FormatException('Element dataset version metadata is missing.');
    }

    return ElementDataset(
      version: version,
      updatedAt: updatedAt,
      classificationScheme: classificationScheme,
      classificationNote: classificationNote,
      sources: sources,
      elements: elements,
    );
  }

  Future<List<ChemicalElement>> loadElements() async =>
      (await loadDataset()).elements;
}
