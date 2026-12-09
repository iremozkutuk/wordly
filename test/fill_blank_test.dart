import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/features/fill_blank/data/repositories/catalog_fill_blank_repository.dart';
import 'package:wordly/features/fill_blank/domain/entities/fill_blank_question.dart';
import 'package:wordly/features/fill_blank/domain/repositories/fill_blank_repository.dart';
import 'package:wordly/features/fill_blank/domain/usecases/get_fill_blank_questions.dart';
import 'package:wordly/features/fill_blank/presentation/pages/fill_blank_page.dart';
import 'package:wordly/features/fill_blank/presentation/providers/fill_blank_providers.dart';
import 'package:wordly/features/fill_blank/presentation/widgets/fill_blank_view.dart';
import 'widget_test.dart' show FixtureWordRepository;

class _RetryRepository implements FillBlankRepository {
  int calls = 0;
  @override
  Future<List<FillBlankQuestion>> getQuestions({required String level}) async {
    calls++;
    if (calls == 1) throw StateError('Unavailable');
    return const [
      FillBlankQuestion(
        id: 'cat',
        sentence: 'I see a cat.',
        answer: 'cat',
        translation: 'Bir kedi görüyorum.',
      ),
      FillBlankQuestion(
        id: 'invalid',
        sentence: 'A cathedral.',
        answer: 'cat',
        translation: '',
      ),
    ];
  }
}

void main() {
  test('Blanking respects complete words and ignores letter case', () {
    const question = FillBlankQuestion(
      id: 'apple',
      sentence: 'Apple, apple and pineapple.',
      answer: 'apple',
      translation: '',
    );
    expect(question.canBlank, isTrue);
    expect(question.prompt, '_____, _____ and pineapple.');
    expect(
      const FillBlankQuestion(
        id: 'invalid',
        sentence: 'A cathedral.',
        answer: 'cat',
        translation: '',
      ).canBlank,
      isFalse,
    );
    expect(
      const FillBlankQuestion(
        id: 'empty',
        sentence: 'An example.',
        answer: '',
        translation: '',
      ).canBlank,
      isFalse,
    );
  });

  test(
    'Use case loads valid questions for the requested catalog level',
    () async {
      final useCase = GetFillBlankQuestions(
        CatalogFillBlankRepository(FixtureWordRepository().loadWords),
      );
      final questions = await useCase(level: 'A1');
      expect(questions, isNotEmpty);
      final apple = questions.firstWhere(
        (question) => question.answer == 'apple',
      );
      expect(apple.prompt, 'I eat an _____ every day.');
      expect(apple.translation, 'Her gün bir elma yerim.');
      expect(questions.every((question) => question.canBlank), isTrue);
      expect(await useCase(level: 'unknown'), isEmpty);
      expect(() => questions.clear(), throwsUnsupportedError);
    },
  );

  testWidgets(
    'Page retries loading and supplies usable questions to the intro view',
    (tester) async {
      final repository = _RetryRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            fillBlankRepositoryProvider.overrideWithValue(repository),
          ],
          child: const MaterialApp(
            home: FillBlankPage(learnerLevel: 'A1', turkish: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(repository.calls, 1);
      expect(find.text('Tekrar dene'), findsOneWidget);
      expect(find.byType(FillBlankView), findsNothing);
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(repository.calls, 2);
      final view = tester.widget<FillBlankView>(find.byType(FillBlankView));
      expect(view.questions.single.prompt, 'I see a _____.');
      expect(view.questions.single.answer, 'cat');
      expect(find.byKey(const ValueKey('fill-blank-content')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
