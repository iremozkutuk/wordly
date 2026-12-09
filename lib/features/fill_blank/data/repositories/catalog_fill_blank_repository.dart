import '../../../words/domain/word.dart';
import '../../domain/entities/fill_blank_question.dart';
import '../../domain/repositories/fill_blank_repository.dart';

class CatalogFillBlankRepository implements FillBlankRepository {
  const CatalogFillBlankRepository(this._loadWords);
  final Future<List<Word>> Function() _loadWords;

  @override
  Future<List<FillBlankQuestion>> getQuestions({required String level}) async {
    final words = await _loadWords();
    return List.unmodifiable(
      words
          .where((word) => word.level == level)
          .map(
            (word) => FillBlankQuestion(
              id: word.id,
              sentence: word.example,
              answer: word.english,
              translation: word.translation,
            ),
          ),
    );
  }
}
