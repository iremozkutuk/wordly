import '../entities/fill_blank_question.dart';

abstract interface class FillBlankRepository {
  Future<List<FillBlankQuestion>> getQuestions({required String level});
}
