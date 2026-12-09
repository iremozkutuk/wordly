import '../entities/fill_blank_question.dart';
import '../repositories/fill_blank_repository.dart';

class GetFillBlankQuestions {
  const GetFillBlankQuestions(this.repository);
  final FillBlankRepository repository;

  Future<List<FillBlankQuestion>> call({required String level}) async {
    final questions = await repository.getQuestions(level: level);
    return List.unmodifiable(questions.where((question) => question.canBlank));
  }
}
