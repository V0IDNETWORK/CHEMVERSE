import 'package:chemverse/features/learning/data/learning_progress_store.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryStorage implements LearningProgressStorage {
  final Map<String, String> values = {};
  bool failWrites = false;

  @override
  Future<String?> readString(String key) async => values[key];

  @override
  Future<void> writeString(String key, String value) async {
    if (failWrites) throw StateError('storage unavailable');
    values[key] = value;
  }
}

void main() {
  test('records completed quizzes and preserves the best percentage', () async {
    final storage = _MemoryStorage();
    final store = LearningProgressStore(storage);

    final first = await store.recordResult(80);
    expect(first.bestPercentage, 80);
    expect(first.completedQuizzes, 1);

    final second = await store.recordResult(65);
    expect(second.bestPercentage, 80);
    expect(second.completedQuizzes, 2);

    final restored = await store.read();
    expect(restored.bestPercentage, 80);
    expect(restored.completedQuizzes, 2);
  });

  test('corrupted local progress falls back to an empty state', () async {
    final storage = _MemoryStorage()..values['chemverse.learning.progress.v1'] = '{bad';
    final result = await LearningProgressStore(storage).read();
    expect(result.bestPercentage, 0);
    expect(result.completedQuizzes, 0);
  });

  test('a storage failure does not prevent completion result from returning', () async {
    final storage = _MemoryStorage()..failWrites = true;
    final result = await LearningProgressStore(storage).recordResult(90);
    expect(result.bestPercentage, 90);
    expect(result.completedQuizzes, 1);
  });

  test('rejects corrupted out-of-range scores instead of normalizing them', () async {
    final storage = _MemoryStorage()..values['chemverse.learning.progress.v1'] =
        '{\"bestPercentage\": 150, \"completedQuizzes\": 4}';
    final result = await LearningProgressStore(storage).read();
    expect(result.bestPercentage, 0);
    expect(result.completedQuizzes, 0);
  });

  test('rejects score percentages outside zero to one hundred', () async {
    final store = LearningProgressStore(_MemoryStorage());
    await expectLater(store.recordResult(-1), throwsRangeError);
    await expectLater(store.recordResult(101), throwsRangeError);
  });
}
