import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

abstract interface class LearningProgressStorage {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
}

class SharedPreferencesLearningProgressStorage
    implements LearningProgressStorage {
  SharedPreferencesLearningProgressStorage({SharedPreferencesAsync? preferences})
      : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> readString(String key) => _preferences.getString(key);

  @override
  Future<void> writeString(String key, String value) =>
      _preferences.setString(key, value);
}

class LearningProgress {
  const LearningProgress({
    required this.bestPercentage,
    required this.completedQuizzes,
  });

  const LearningProgress.empty()
      : bestPercentage = 0,
        completedQuizzes = 0;

  final int bestPercentage;
  final int completedQuizzes;
}

/// Stores aggregate learning progress locally; no account or network required.
/// Both counters are persisted in one JSON value to avoid partial two-key writes.
class LearningProgressStore {
  LearningProgressStore(this._storage);

  static const String _progressKey = 'chemverse.learning.progress.v1';

  final LearningProgressStorage _storage;

  Future<LearningProgress> read() async {
    try {
      final encoded = await _storage.readString(_progressKey);
      if (encoded == null || encoded.isEmpty) {
        return const LearningProgress.empty();
      }
      final Object? decoded = jsonDecode(encoded);
      if (decoded is! Map<String, Object?>) {
        return const LearningProgress.empty();
      }
      final best = decoded['bestPercentage'];
      final completed = decoded['completedQuizzes'];
      if (best is! int ||
          best < 0 ||
          best > 100 ||
          completed is! int ||
          completed < 0) {
        return const LearningProgress.empty();
      }
      return LearningProgress(
        bestPercentage: best,
        completedQuizzes: completed,
      );
    } catch (_) {
      // Learning remains usable when a platform preference backend is absent.
      return const LearningProgress.empty();
    }
  }

  Future<LearningProgress> recordResult(int percentage) async {
    if (percentage < 0 || percentage > 100) {
      throw RangeError.range(percentage, 0, 100, 'percentage');
    }

    final current = await read();
    final updated = LearningProgress(
      bestPercentage: percentage > current.bestPercentage
          ? percentage
          : current.bestPercentage,
      completedQuizzes: current.completedQuizzes + 1,
    );
    try {
      await _storage.writeString(
        _progressKey,
        jsonEncode({
          'bestPercentage': updated.bestPercentage,
          'completedQuizzes': updated.completedQuizzes,
        }),
      );
      return updated;
    } catch (_) {
      // Keep the current-session result visible even when persistence fails.
      // It will not survive an app restart until storage becomes available.
      return updated;
    }
  }
}
