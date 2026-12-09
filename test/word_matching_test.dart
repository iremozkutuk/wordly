import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/features/fill_blank/presentation/providers/fill_blank_providers.dart';
import 'package:wordly/features/word_matching/data/repositories/catalog_word_matching_repository.dart';
import 'package:wordly/features/word_matching/domain/entities/word_match_pair.dart';
import 'package:wordly/features/word_matching/domain/repositories/word_matching_repository.dart';
import 'package:wordly/features/word_matching/domain/usecases/get_word_matching_pairs.dart';
import 'package:wordly/features/word_matching/presentation/pages/word_matching_page.dart';
import 'package:wordly/features/word_matching/presentation/providers/word_matching_providers.dart';
import 'package:wordly/features/word_matching/presentation/widgets/word_matching_view.dart';
import 'package:wordly/features/words/domain/word.dart';
import 'package:wordly/features/words/presentation/providers/word_catalog_providers.dart';
import 'widget_test.dart' show FixtureWordRepository;

class _CountingWordRepository extends FixtureWordRepository {
  _CountingWordRepository({this.failFirstLoad = false});

  final bool failFirstLoad;
  int calls = 0;

  @override
  Future<List<Word>> loadWords() async {
    calls++;
    if (failFirstLoad && calls == 1) throw StateError('Unavailable');
    return super.loadWords();
  }
}

class _RetryRepository implements WordMatchingRepository {
  int calls = 0;
  @override
  Future<List<WordMatchPair>> getPairs({required String level}) async {
    calls++;
    if (calls == 1) throw StateError('Unavailable');
    return const [
      WordMatchPair(id: 'apple', english: 'apple', turkish: 'elma'),
    ];
  }
}

void main() {
  test('Both games share a single catalog load across levels', () async {
    final repository = _CountingWordRepository();
    final container = ProviderContainer.test(
      overrides: [wordRepositoryProvider.overrideWithValue(repository)],
    );

    final catalog = container.read(wordsProvider.future);
    final pairs = container.read(wordMatchingPairsProvider('A1').future);
    final questions = container.read(fillBlankQuestionsProvider('A1').future);
    expect(await catalog, isNotEmpty);
    expect(await pairs, isNotEmpty);
    expect(await questions, isNotEmpty);
    expect(
      await container.read(wordMatchingPairsProvider('A2').future),
      isNotEmpty,
    );
    expect(repository.calls, 1);
  });

  testWidgets('Page retries a failed shared catalog load', (tester) async {
    final repository = _CountingWordRepository(failFirstLoad: true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [wordRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(
          home: WordMatchingPage(learnerLevel: 'A1', turkish: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.calls, 1);
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(repository.calls, 2);
    expect(find.byType(WordMatchingView), findsOneWidget);
  });

  test(
    'Use case supplies catalog pairs only for the requested learner level',
    () async {
      final catalog = FixtureWordRepository();
      final useCase = GetWordMatchingPairs(
        CatalogWordMatchingRepository(catalog.loadWords),
      );
      final words = await catalog.loadWords();
      final a1 = await useCase(level: 'A1');
      expect(
        a1.map((pair) => pair.id),
        words.where((word) => word.level == 'A1').map((word) => word.id),
      );
      expect(a1.first.english, 'apple');
      expect(a1.first.turkish, 'elma');
      expect(await useCase(level: 'unknown'), isEmpty);
      expect(() => a1.clear(), throwsUnsupportedError);
    },
  );

  testWidgets(
    'Page retries failed loading and passes domain pairs to the design view',
    (tester) async {
      final repository = _RetryRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            wordMatchingRepositoryProvider.overrideWithValue(repository),
          ],
          child: const MaterialApp(
            home: WordMatchingPage(learnerLevel: 'A1', turkish: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(repository.calls, 1);
      expect(find.text('Tekrar dene'), findsOneWidget);
      expect(find.byType(WordMatchingView), findsNothing);
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(repository.calls, 2);
      final view = tester.widget<WordMatchingView>(
        find.byType(WordMatchingView),
      );
      expect(view.pairs.single.english, 'apple');
      expect(tester.takeException(), isNull);
    },
  );
}
