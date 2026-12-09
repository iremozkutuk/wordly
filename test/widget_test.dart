import 'auth_fixtures.dart';
import 'package:wordly/features/words/presentation/words_screen.dart';
import 'package:wordly/features/progress/presentation/progress_screen.dart';
import 'package:wordly/app/theme/app_theme.dart';
import 'dart:convert';
import 'dart:io';
import 'package:wordly/features/words/domain/word.dart';
import 'package:wordly/features/words/domain/word_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:wordly/app/app.dart';
import 'package:wordly/app/router/app_router.dart';
import 'package:wordly/features/learning/domain/learning_repository.dart';
import 'package:wordly/features/learning/presentation/learning_controller.dart';
import 'package:wordly/features/words/presentation/providers/word_catalog_providers.dart';

class FixtureWordRepository implements WordRepository {
  @override
  Future<List<Word>> loadWords() async =>
      (jsonDecode(File('test/fixtures/seed_words.json').readAsStringSync())
              as List)
          .map((e) => Word.fromJson(e as Map<String, dynamic>))
          .toList();
}

class MemoryLearningRepository implements LearningRepository {
  final preferences = <String, String>{};
  final saved = <String>{};
  final completed = <String, String>{};
  @override
  Future<Map<String, String>> settings() async => Map.of(preferences);
  @override
  Future<void> setSetting(String key, String value) async {
    preferences[key] = value;
  }

  @override
  Future<Set<String>> favorites() async => Set.of(saved);
  @override
  Future<Map<String, String>> learned() async => Map.of(completed);
  @override
  Future<void> setFavorite(String id, bool value) async {
    value ? saved.add(id) : saved.remove(id);
  }

  @override
  Future<void> markLearned(String id, String date) async {
    completed.putIfAbsent(id, () => date);
  }
}

void main() {
  setUpAll(() => initializeDateFormatting('tr'));
  testWidgets('Onboarding persists level and opens home', (tester) async {
    final repo = MemoryLearningRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          signedInAuth,
          wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
          learningRepositoryProvider.overrideWith((ref) async => repo),
        ],
        child: const WordlyApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Her gün bir kelime.'), findsOneWidget);
    await tester.tap(find.text('Devam et'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Devam et'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('B1'));
    await tester.tap(find.text('B1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Başlayalım'));
    await tester.pumpAndSettle();
    expect(repo.preferences['level'], 'B1');
    expect(repo.preferences['onboarded'], 'true');
    expect(find.text('GÜNÜN KELİMESİ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Home learning, favorites, search, detail and deep links', (
    tester,
  ) async {
    final repo = MemoryLearningRepository()..preferences['onboarded'] = 'true';
    final container = ProviderContainer(
      overrides: [
        signedInAuth,
        wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
        learningRepositoryProvider.overrideWith((ref) async => repo),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const WordlyApp()),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('home-learn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('home-learn')));
    await tester.pumpAndSettle();
    expect(repo.completed.length, 1);
    await tester.tap(find.byTooltip('Favori'));
    await tester.pumpAndSettle();
    expect(repo.saved.length, 1);
    await tester.tap(find.text('Kelimeler'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'apple');
    await tester.pumpAndSettle();
    final appleRow = find.descendant(
      of: find.byType(ListTile),
      matching: find.text('apple'),
    );
    await tester.scrollUntilVisible(
      appleRow,
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(appleRow, findsOneWidget);
    await tester.ensureVisible(appleRow);
    await tester.pumpAndSettle();
    await tester.tap(appleRow);
    await tester.pumpAndSettle();
    expect(find.text('Kelime detayı'), findsOneWidget);
    container.read(routerProvider).go('wordly:///word/c1-024');
    await tester.pumpAndSettle();
    expect(find.text('serendipity'), findsOneWidget);
    container.read(routerProvider).go('/word/unknown');
    await tester.pumpAndSettle();
    expect(find.text('Kelime bulunamadı.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Dark theme, English and empty search render', (tester) async {
    final repo = MemoryLearningRepository()
      ..preferences.addAll({
        'onboarded': 'true',
        'theme': 'dark',
        'language': 'en',
      });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          signedInAuth,
          wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
          learningRepositoryProvider.overrideWith((ref) async => repo),
        ],
        child: const WordlyApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('WORD OF THE DAY'))).brightness,
      Brightness.dark,
    );
    await tester.tap(find.text('Words'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'no-such-word');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('No words here yet. Try changing your filters.'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.text('No words here yet. Try changing your filters.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('Phone layout, persisted theme, widget guide and progress', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = MemoryLearningRepository()..preferences['onboarded'] = 'true';
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          signedInAuth,
          wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
          learningRepositoryProvider.overrideWith((ref) async => repo),
        ],
        child: const WordlyApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sistem'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Koyu').last);
    await tester.pumpAndSettle();
    expect(repo.preferences['theme'], 'dark');
    final guide = find.text('Kilit ekranı widget’ı');
    await tester.ensureVisible(guide);
    await tester.pumpAndSettle();
    await tester.tap(guide);
    await tester.pumpAndSettle();
    expect(find.text('Bir bakışta Wordly'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('İlerleme'));
    await tester.pumpAndSettle();
    expect(find.text('0 kelime öğrendin'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  for (final width in [320.0, 390.0]) {
    for (final scale in [1.0, 2.0]) {
      for (final language in ['tr', 'en']) {
        testWidgets(
          'Words fits width $width, text scale $scale, locale $language',
          (tester) async {
            tester.view.physicalSize = Size(width, 844);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            final repo = MemoryLearningRepository()
              ..preferences['language'] = language;
            final container = ProviderContainer(
              overrides: [
                signedInAuth,
                wordRepositoryProvider.overrideWithValue(
                  FixtureWordRepository(),
                ),
                learningRepositoryProvider.overrideWith((ref) async => repo),
              ],
            );
            addTearDown(container.dispose);
            await container.read(learningProvider.future);
            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: container,
                child: MaterialApp(
                  theme: AppTheme.make(Brightness.light),
                  home: Scaffold(
                    body: MediaQuery(
                      data: MediaQueryData(
                        size: Size(width, 844),
                        textScaler: TextScaler.linear(scale),
                      ),
                      child: const WordsScreen(),
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
  testWidgets(
    'Tabs switch immediately with one fixed bar and preserve search',
    (tester) async {
      final repo = MemoryLearningRepository()
        ..preferences['onboarded'] = 'true';
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            signedInAuth,
            wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
            learningRepositoryProvider.overrideWith((ref) async => repo),
          ],
          child: const WordlyApp(),
        ),
      );
      await tester.pumpAndSettle();
      final bar = find.byType(NavigationBar);
      final originalBar = tester.element(bar);
      final position = tester.getTopLeft(bar);
      Future<void> selectTab(String label) async {
        await tester.tap(find.descendant(of: bar, matching: find.text(label)));
        await tester.pump();
        expect(bar, findsOneWidget);
        expect(tester.element(bar), same(originalBar));
        expect(tester.getTopLeft(bar), position);
      }

      await selectTab('Kelimeler');
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('GÜNÜN KELİMESİ'), findsNothing);
      await tester.enterText(find.byType(TextField), 'apple');
      await tester.pump();
      await selectTab('İlerleme');
      expect(find.byType(ProgressScreen), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      await selectTab('Ayarlar');
      expect(find.text('Öğrenme ritmini kendin belirle.'), findsOneWidget);
      expect(find.byType(ProgressScreen), findsNothing);
      await selectTab('Kelimeler');
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text ??
            tester
                .widget<EditableText>(find.byType(EditableText))
                .controller
                .text,
        'apple',
      );
      await selectTab('Bugün');
      expect(find.text('GÜNÜN KELİMESİ'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
  test('Controller serializes favorites and learning is idempotent', () async {
    final repo = MemoryLearningRepository();
    final container = ProviderContainer(
      overrides: [
        signedInAuth,
        wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
        learningRepositoryProvider.overrideWith((ref) async => repo),
      ],
    );
    addTearDown(container.dispose);
    await container.read(learningProvider.future);
    final c = container.read(learningProvider.notifier);
    await Future.wait([c.favorite('a1-000'), c.favorite('a1-000')]);
    expect(container.read(learningProvider).requireValue.favorites, isEmpty);
    await Future.wait([c.learn('a1-000'), c.learn('a1-000')]);
    expect(container.read(learningProvider).requireValue.learned.length, 1);
  });
}
