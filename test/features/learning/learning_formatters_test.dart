import 'package:chemverse/features/learning/presentation/learning_formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses Persian digits for Persian content', () {
    expect(learningDigits(12345, isPersian: true), '۱۲۳۴۵');
    expect(learningDigits('Fe-2', isPersian: true), 'Fe-۲');
  });

  test('preserves Latin digits for English content', () {
    expect(learningDigits(12345, isPersian: false), '12345');
    expect(learningDigits('Fe-2', isPersian: false), 'Fe-2');
  });
}
