import '../../../words/domain/word.dart';
import '../../domain/entities/word_match_pair.dart';
import '../../domain/repositories/word_matching_repository.dart';

class CatalogWordMatchingRepository implements WordMatchingRepository {
  const CatalogWordMatchingRepository(this._loadWords);

  final Future<List<Word>> Function() _loadWords;

  @override
  Future<List<WordMatchPair>> getPairs({required String level}) async {
    final words = await _loadWords();
    return List.unmodifiable(
      words
          .where((word) => word.level == level)
          .map(
            (word) => WordMatchPair(
              id: word.id,
              english: word.english,
              turkish: word.turkish,
            ),
          ),
    );
  }
}
