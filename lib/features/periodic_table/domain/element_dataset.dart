import 'element.dart';
import 'scientific_value.dart';

class ElementDataset {
  const ElementDataset({
    required this.version,
    required this.updatedAt,
    required this.classificationScheme,
    required this.classificationNote,
    required this.sources,
    required this.elements,
  });

  final String version;
  final String updatedAt;
  final String classificationScheme;
  final String classificationNote;
  final List<ScientificSource> sources;
  final List<ChemicalElement> elements;
}
