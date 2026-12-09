import '../entities/word_match_pair.dart';

abstract interface class WordMatchingRepository {
  Future<List<WordMatchPair>> getPairs({required String level});
}
