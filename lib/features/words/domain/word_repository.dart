import 'word.dart';

abstract interface class WordRepository {
  Future<List<Word>> loadWords();
}
