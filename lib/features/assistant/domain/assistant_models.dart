enum AssistantReplyKind {
  calculation,
  explanation,
  element,
  clarification,
  unsupported,
  error,
}

class AssistantStep {
  const AssistantStep({
    required this.titleEn,
    required this.titleFa,
    required this.bodyEn,
    required this.bodyFa,
    this.formula,
  });

  final String titleEn;
  final String titleFa;
  final String bodyEn;
  final String bodyFa;
  final String? formula;

  String title(bool persian) => persian ? titleFa : titleEn;
  String body(bool persian) => persian ? bodyFa : bodyEn;
}

class AssistantSource {
  const AssistantSource({
    required this.labelEn,
    required this.labelFa,
    required this.url,
  });

  final String labelEn;
  final String labelFa;
  final String url;

  String label(bool persian) => persian ? labelFa : labelEn;
}

class ChemistryAssistantReply {
  const ChemistryAssistantReply({
    required this.kind,
    required this.titleEn,
    required this.titleFa,
    required this.summaryEn,
    required this.summaryFa,
    this.steps = const [],
    this.notesEn = const [],
    this.notesFa = const [],
    this.sources = const [],
  });

  final AssistantReplyKind kind;
  final String titleEn;
  final String titleFa;
  final String summaryEn;
  final String summaryFa;
  final List<AssistantStep> steps;
  final List<String> notesEn;
  final List<String> notesFa;
  final List<AssistantSource> sources;

  String title(bool persian) => persian ? titleFa : titleEn;
  String summary(bool persian) => persian ? summaryFa : summaryEn;
  List<String> notes(bool persian) => persian ? notesFa : notesEn;
}
