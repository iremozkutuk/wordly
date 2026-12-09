import 'auth_fixtures.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:wordly/app/app.dart';
import 'package:wordly/app/router/app_router.dart';
import 'package:wordly/core/providers/current_day_provider.dart';
import 'package:wordly/features/home/presentation/daily_word_provider.dart';
import 'package:wordly/features/learning/domain/learning_repository.dart';
import 'package:wordly/features/learning/presentation/learning_controller.dart';
import 'package:wordly/features/words/presentation/providers/word_catalog_providers.dart';
import 'package:wordly/features/practice/presentation/practice_controller.dart';
import 'package:wordly/features/words/domain/daily_word.dart';
import 'package:wordly/features/words/presentation/words_screen.dart';
import 'widget_test.dart' show FixtureWordRepository, MemoryLearningRepository;

void main() {
  setUpAll(() => initializeDateFormatting('tr'));

  Future<ProviderContainer> mount(
    WidgetTester tester, {
    DateTime Function()? clock,
  }) async {
    final repo = MemoryLearningRepository()..preferences['onboarded'] = 'true';
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          signedInAuth,
          wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
          learningRepositoryProvider.overrideWith((ref) async => repo),
          if (clock != null) clockProvider.overrideWithValue(clock),
        ],
        child: const WordlyApp(),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(WordlyApp)));
  }

  testWidgets('Midnight updates daily word without losing tab search state', (
    tester,
  ) async {
    var now = DateTime(2026, 10, 15, 23, 59, 59);
    final container = await mount(tester, clock: () => now);
    final router = container.read(routerProvider);
    final firstWord = container.read(dailyWordProvider).requireValue;
    final bar = tester.element(find.byType(NavigationBar));
    router.go('/words');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'apple');
    final words = tester.element(find.byType(WordsScreen));

    now = DateTime(2026, 10, 16, 0, 0, 2);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(container.read(currentDayProvider), DateTime(2026, 10, 16));
    final learning = container.read(learningProvider).requireValue;
    final nextWord = container.read(dailyWordProvider).requireValue;
    expect(
      nextWord.id,
      const DailyWord().select(learning.words, learning.level, now).id,
    );
    expect(nextWord.id, isNot(firstWord.id));
    expect(container.read(routerProvider), same(router));
    expect(tester.element(find.byType(NavigationBar)), same(bar));
    expect(tester.element(find.byType(WordsScreen)), same(words));
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'apple',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Resume updates calendar day and preserves practice session', (
    tester,
  ) async {
    var now = DateTime(2026, 10, 15, 10);
    final container = await mount(tester, clock: () => now);
    container.read(routerProvider).go('/practice');
    await tester.pumpAndSettle();
    final controller = container.read(practiceProvider('').notifier);
    await controller.classify(false);
    await tester.pumpAndSettle();
    final session = container.read(practiceProvider('')).session;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    now = DateTime(2026, 10, 17, 10);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(container.read(currentDayProvider), DateTime(2026, 10, 17));
    expect(container.read(practiceProvider('')).session, same(session));
    expect(container.read(practiceProvider('').notifier), same(controller));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Unknown route has a recoverable home action', (tester) async {
    final container = await mount(tester);
    container.read(routerProvider).go('/missing-route');
    await tester.pumpAndSettle();
    expect(find.text('Sayfa bulunamadı.'), findsOneWidget);
    await tester.tap(find.text('Ana sayfaya dön'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('GÜNÜN KELİMESİ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Startup shows loading, error and a working retry', (
    tester,
  ) async {
    final pending = Completer<LearningRepository>();
    var attempts = 0;
    final repo = MemoryLearningRepository()..preferences['onboarded'] = 'true';
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          signedInAuth,
          wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
          learningRepositoryProvider.overrideWith((ref) {
            attempts++;
            return attempts == 1 ? pending.future : Future.value(repo);
          }),
        ],
        child: const WordlyApp(),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.completeError(StateError('Storage unavailable'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Storage unavailable'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Tekrar dene / Retry'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
