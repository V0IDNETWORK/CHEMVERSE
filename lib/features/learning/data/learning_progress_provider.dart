import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'learning_progress_store.dart';

final learningProgressStoreProvider = Provider<LearningProgressStore>(
  (ref) => LearningProgressStore(
    SharedPreferencesLearningProgressStorage(),
  ),
);
