import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../words/presentation/providers/word_catalog_providers.dart';
import '../../data/repositories/catalog_word_matching_repository.dart';
import '../../domain/entities/word_match_pair.dart';
import '../../domain/repositories/word_matching_repository.dart';
import '../../domain/usecases/get_word_matching_pairs.dart';

final wordMatchingRepositoryProvider = Provider<WordMatchingRepository>((ref) {
  final words = ref.watch(wordsProvider.future);
  return CatalogWordMatchingRepository(() => words);
});

final getWordMatchingPairsProvider = Provider<GetWordMatchingPairs>(
  (ref) => GetWordMatchingPairs(ref.watch(wordMatchingRepositoryProvider)),
);

final wordMatchingPairsProvider = FutureProvider.autoDispose
    .family<List<WordMatchPair>, String>(
      (ref, level) => ref.watch(getWordMatchingPairsProvider)(level: level),
      retry: (_, _) => null,
    );
