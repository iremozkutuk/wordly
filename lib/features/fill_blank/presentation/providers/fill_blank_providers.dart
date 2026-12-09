import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../words/presentation/providers/word_catalog_providers.dart';
import '../../data/repositories/catalog_fill_blank_repository.dart';
import '../../domain/entities/fill_blank_question.dart';
import '../../domain/repositories/fill_blank_repository.dart';
import '../../domain/usecases/get_fill_blank_questions.dart';

final fillBlankRepositoryProvider = Provider<FillBlankRepository>((ref) {
  final words = ref.watch(wordsProvider.future);
  return CatalogFillBlankRepository(() => words);
});

final getFillBlankQuestionsProvider = Provider<GetFillBlankQuestions>(
  (ref) => GetFillBlankQuestions(ref.watch(fillBlankRepositoryProvider)),
);

final fillBlankQuestionsProvider = FutureProvider.autoDispose
    .family<List<FillBlankQuestion>, String>(
      (ref, level) => ref.watch(getFillBlankQuestionsProvider)(level: level),
      retry: (_, _) => null,
    );
