import '../entities/word_match_pair.dart';
import '../repositories/word_matching_repository.dart';

class GetWordMatchingPairs {
  const GetWordMatchingPairs(this.repository);

  final WordMatchingRepository repository;

  Future<List<WordMatchPair>> call({required String level}) =>
      repository.getPairs(level: level);
}
