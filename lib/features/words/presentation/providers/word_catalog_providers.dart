import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/json_word_repository.dart';
import '../../domain/word.dart';
import '../../domain/word_repository.dart';

final wordRepositoryProvider = Provider<WordRepository>(
  (ref) => JsonWordRepository(rootBundle),
);

final wordsProvider = FutureProvider<List<Word>>(
  (ref) => ref.watch(wordRepositoryProvider).loadWords(),
  retry: (_, _) => null,
);
