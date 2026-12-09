import 'auth_fixtures.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:wordly/app/app.dart';
import 'package:wordly/app/router/app_router.dart';
import 'package:wordly/features/learning/presentation/learning_controller.dart';
import 'package:wordly/features/words/presentation/providers/word_catalog_providers.dart';
import 'package:wordly/features/practice/domain/practice_session.dart';
import 'package:wordly/features/practice/presentation/practice_controller.dart';
import 'package:wordly/features/practice/presentation/practice_screen.dart';
import 'package:wordly/features/words/domain/word.dart';
import 'widget_test.dart' show FixtureWordRepository, MemoryLearningRepository;

Word word(String id, String meaning) => Word(
  id: id,
  english: id,
  turkish: meaning,
  pronunciation: '/$id/',
  example: 'An example.',
  translation: 'Bir örnek.',
  level: 'A1',
  category: 'Food',
);

class FailingLearningRepository extends MemoryLearningRepository {
  @override
  Future<void> markLearned(String id, String date) async =>
      throw StateError('Disk write failed');
}

Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    180,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('tr'));
  final catalog = [
    word('one', 'bir'),
    word('two', 'iki'),
    word('three', 'üç'),
    word('four', 'dört'),
    word('five', 'beş'),
  ];
  test('Cards classify each word once and finish with separate lists', () {
    var s = PracticeSession(deck: catalog.take(2).toList());
    s = s.classify(true).classify(false);
    expect(s.stage, PracticeStage.summary);
    expect(s.learned.single.id, 'one');
    expect(s.review.single.id, 'two');
    expect(s.classify(true), same(s));
  });
  test('Quiz uses only review words, unique meanings and stable choices', () {
    var s = PracticeSession(
      deck: catalog.take(3).toList(),
    ).classify(true).classify(false).classify(false);
    s = s.startQuiz([...catalog, word('six', 'iki')], Random(3));
    expect(s.questions.map((q) => q.word.id), ['two', 'three']);
    for (final q in s.questions) {
      expect(q.options.length, 4);
      expect(q.options.toSet().length, 4);
      expect(q.options.where((v) => v == q.word.turkish).length, 1);
    }
    expect(s.nextQuestion(), same(s));
    expect(s.answer('invalid'), same(s));
    s = s.answer(s.question!.word.turkish);
    expect(s.answer(s.question!.options.first), same(s));
    expect(s.correct.single.id, 'two');
    s = s.nextQuestion();
    s = s
        .answer(
          s.question!.options.firstWhere((v) => v != s.question!.word.turkish),
        )
        .nextQuestion();
    expect(s.stage, PracticeStage.quizSummary);
    expect(s.incorrect.single.id, 'three');
    s = s.startQuiz(catalog, Random(4));
    expect(s.questions.single.word.id, 'three');
    s = s.answer('üç').nextQuestion();
    expect(s.pending, isEmpty);
    expect(s.startQuiz(catalog, Random()), same(s));
  });
  test('No fabricated choices when fewer distinct meanings exist', () {
    final s = PracticeSession(deck: [catalog.first]).classify(false);
    expect(
      s.startQuiz(catalog.take(2).toList(), Random()).question!.options.length,
      2,
    );
    expect(() => s.startQuiz([catalog.first], Random()), throwsStateError);
    expect(PracticeSession(deck: []).currentWord, isNull);
  });
  test(
    'Save failure keeps card available without recording an outcome',
    () async {
      final container = ProviderContainer(
        overrides: [
          signedInAuth,
          wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
          learningRepositoryProvider.overrideWith(
            (ref) async => FailingLearningRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(learningProvider.future);
      final subscription = container.listen(
        practiceProvider('a1-000'),
        (_, _) {},
      );
      addTearDown(subscription.close);
      await container.read(practiceProvider('a1-000').notifier).classify(true);
      final result = container.read(practiceProvider('a1-000'));
      expect(result.session.index, 0);
      expect(result.session.learned, isEmpty);
      expect(result.saving, isFalse);
      expect(result.error, 'save');
    },
  );
  testWidgets(
    'Filtered practice, swipe directions, quiz feedback, retry and saved progress',
    (tester) async {
      final repo = MemoryLearningRepository()
        ..preferences['onboarded'] = 'true';
      final container = ProviderContainer(
        overrides: [
          signedInAuth,
          wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
          learningRepositoryProvider.overrideWith((ref) async => repo),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const WordlyApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kelimeler'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'apple');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ListTile>(find.byKey(const ValueKey('start-practice')))
            .onTap,
        isNotNull,
      );
      await scrollTo(tester, find.byKey(const ValueKey('start-practice')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('start-practice')));
      await tester.pumpAndSettle();
      expect(find.byType(PracticeScreen), findsOneWidget);
      expect(container.read(practiceProvider('a1-000')).session.deck.length, 1);
      container.read(routerProvider).go('/practice?ids=a1-000,a1-001');
      await tester.pumpAndSettle();
      expect(find.text('elma'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('practice-card')));
      await tester.pumpAndSettle();
      expect(find.text('elma'), findsOneWidget);
      await tester.drag(
        find.byKey(const ValueKey('practice-card')),
        const Offset(200, 0),
      );
      await tester.pumpAndSettle();
      expect(repo.completed.containsKey('a1-000'), isTrue);
      expect(find.text('friend'), findsOneWidget);
      expect(find.text('arkadaş'), findsNothing);
      await tester.drag(
        find.byKey(const ValueKey('practice-card')),
        const Offset(-200, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tur tamamlandı!'), findsOneWidget);
      expect(find.text('Öğrendiklerin (1)'), findsOneWidget);
      expect(find.text('Tekrar etmen gerekenler (1)'), findsOneWidget);
      final repeat = find.byKey(const ValueKey('repeat-words'));
      await scrollTo(tester, repeat);
      await tester.pumpAndSettle();
      await tester.tap(repeat);
      await tester.pumpAndSettle();
      final provider = practiceProvider('a1-000,a1-001');
      final q = container.read(provider).session.question!;
      expect(q.word.english, 'friend');
      final wrong = q.options.firstWhere((v) => v != q.word.turkish);
      await scrollTo(tester, find.text(wrong));
      await tester.pumpAndSettle();
      await tester.tap(find.text(wrong));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Doğru cevap: arkadaş'));
      expect(find.text('Doğru cevap: arkadaş'), findsOneWidget);
      expect(repo.completed.containsKey('a1-001'), isFalse);
      final next = find.byKey(const ValueKey('next-question'));
      await scrollTo(tester, next);
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();
      await scrollTo(tester, repeat);
      await tester.pumpAndSettle();
      await tester.tap(repeat);
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('arkadaş'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('arkadaş'));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Doğru cevap!'));
      expect(find.text('Doğru cevap!'), findsOneWidget);
      expect(repo.completed.containsKey('a1-001'), isTrue);
      await scrollTo(tester, next);
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Tekrar etmen gerekenler (0)'));
      expect(find.text('Tekrar etmen gerekenler (0)'), findsOneWidget);
      expect(repeat, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  for (final scale in [1.0, 2.0]) {
    testWidgets('Practice fits narrow phone at text scale $scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = MemoryLearningRepository()
        ..preferences['onboarded'] = 'true';
      final container = ProviderContainer(
        overrides: [
          signedInAuth,
          wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
          learningRepositoryProvider.overrideWith((ref) async => repo),
        ],
      );
      addTearDown(container.dispose);
      await container.read(learningProvider.future);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(
                size: const Size(320, 844),
                textScaler: TextScaler.linear(scale),
              ),
              child: const PracticeScreen(ids: 'a1-000'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byKey(const ValueKey('mark-review')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mark-review')));
      await tester.pumpAndSettle();
      final repeat = find.byKey(const ValueKey('repeat-words'));
      await scrollTo(tester, repeat);
      await tester.pumpAndSettle();
      await tester.tap(repeat);
      await tester.pumpAndSettle();
      final correct = find.text('elma');
      await scrollTo(tester, correct);
      await tester.pumpAndSettle();
      await tester.tap(correct);
      await tester.pumpAndSettle();
      final next = find.byKey(const ValueKey('next-question'));
      await scrollTo(tester, next);
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Tekrar etmen gerekenler (0)'));
      expect(find.text('Tekrar etmen gerekenler (0)'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
