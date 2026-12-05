import 'package:chemverse/features/assistant/domain/assistant_models.dart';
import 'package:chemverse/features/assistant/domain/chemistry_assistant_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_elements.dart';

void main() {
  late ChemistryAssistantEngine assistant;

  setUp(() {
    assistant = ChemistryAssistantEngine(testElements);
  });

  test('explains calorimetry before a numerical input is supplied', () {
    final reply = assistant.answer('گرماسنجی چیست؟');
    expect(reply.kind, AssistantReplyKind.explanation);
    expect(reply.titleFa, 'گرماسنجی و ظرفیت گرمایی ویژه');
  });

  test('explains Beer-Lambert law before a numerical input is supplied', () {
    final reply = assistant.answer('What is Beer-Lambert law?');
    expect(reply.kind, AssistantReplyKind.explanation);
    expect(reply.titleEn, 'Beer–Lambert law');
  });
}
