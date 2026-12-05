enum ScientificDataStatus {
  measured,
  evaluated,
  recommended,
  calculated,
  predicted,
  estimated,
  unavailable,
  notApplicable,
}

class ScientificValue<T> {
  const ScientificValue({
    required this.value,
    required this.status,
    this.unit,
    this.definition,
    this.sourceName,
    this.sourceUrl,
    this.uncertainty,
    this.retrievedAt,
    this.sourceEditionDate,
    this.conditions = const {},
    this.notes,
  });

  final T? value;
  final ScientificDataStatus status;
  final String? unit;
  final String? definition;
  final String? sourceName;
  final String? sourceUrl;
  final String? uncertainty;
  final String? retrievedAt;
  final String? sourceEditionDate;
  final Map<String, String> conditions;
  final String? notes;

  bool get isAvailable => value != null && status != ScientificDataStatus.unavailable;
}

class ScientificSource {
  const ScientificSource({
    required this.name,
    required this.url,
    this.retrievedAt,
    this.editionDate,
    this.recordIdentifier,
  });

  final String name;
  final String url;
  final String? retrievedAt;
  final String? editionDate;
  final String? recordIdentifier;

  factory ScientificSource.fromJson(Map<String, Object?> json) {
    final name = json['name'];
    final url = json['url'];
    final parsedUrl = url is String ? Uri.tryParse(url) : null;
    if (name is! String || name.trim().isEmpty || url is! String ||
        parsedUrl == null || !parsedUrl.hasScheme ||
        (parsedUrl.scheme != 'https' && parsedUrl.scheme != 'http')) {
      throw const FormatException('Invalid scientific source metadata.');
    }
    return ScientificSource(
      name: name,
      url: url,
      retrievedAt: json['retrievedAt'] as String?,
      editionDate: json['editionDate'] as String?,
      recordIdentifier: json['recordIdentifier'] as String?,
    );
  }
}
