import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/app/app.dart';
import 'package:wordly/app/router/app_router.dart';
import 'package:wordly/features/chat/presentation/chat_controller.dart';
import 'package:wordly/features/games/domain/vocabulary_game.dart';
import 'package:wordly/features/word_matching/presentation/widgets/word_matching_view.dart';
import 'package:wordly/features/fill_blank/presentation/widgets/fill_blank_view.dart';
import 'package:wordly/features/games/presentation/vocabulary_game_screen.dart';
import 'package:wordly/features/games/presentation/vocabulary_games_screen.dart';
import 'package:wordly/features/learning/presentation/learning_controller.dart';
import 'package:wordly/features/words/presentation/providers/word_catalog_providers.dart';
import 'package:wordly/features/words/domain/word.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'auth_fixtures.dart';
import 'chat_test.dart' show MemoryChatRepository;
import 'widget_test.dart' show FixtureWordRepository, MemoryLearningRepository;

void main() {
  final words =
      (jsonDecode(File('assets/data/words.json').readAsStringSync()) as List)
          .map((e) => Word.fromJson(e as Map<String, dynamic>))
          .toList();
  setUpAll(() => initializeDateFormatting('tr'));

  for (final game in VocabularyGame.values) {
    test(
      '${game.name} generates playable, unambiguous questions at all ten levels',
      () {
        for (var level = 1; level <= 10; level++) {
          final round = VocabularyRound.create(
            game: game,
            level: level,
            words: words,
            learnerLevel: 'A1',
            random: Random(42),
          );
          expect(
            round.questions.length,
            inInclusiveRange(
              1,
              game == VocabularyGame.fillBlank ? 10 : 3 + level,
            ),
          );
          for (final question in round.questions) {
            expect(question.options.toSet().length, question.options.length);
            expect(
              question.options.where((option) => option == question.answer),
              hasLength(1),
            );
            if (game == VocabularyGame.fillBlank) {
              expect(question.prompt, contains('_____'));
              expect(
                question.prompt.toLowerCase(),
                isNot(
                  contains(
                    RegExp(
                      r'\b' +
                          RegExp.escape(question.answer.toLowerCase()) +
                          r'\b',
                    ),
                  ),
                ),
              );
            }
            if (game == VocabularyGame.pictureWord) {
              expect(
                VocabularyRound.pictures.values,
                contains(question.prompt),
              );
            }
            if (game == VocabularyGame.wordHunt) {
              expect(question.answer, matches(RegExp(r'^[a-zA-Z]{2,12}$')));
            }
          }
        }
      },
    );
  }

  test('Empty and duplicate catalogs do not invent distractors', () {
    for (final game in VocabularyGame.values) {
      expect(
        VocabularyRound.create(
          game: game,
          level: 1,
          words: [],
          learnerLevel: 'A1',
        ).questions,
        isEmpty,
      );
      final duplicate = [words.first, words.first];
      final round = VocabularyRound.create(
        game: game,
        level: 1,
        words: duplicate,
        learnerLevel: 'A1',
      );
      if (game != VocabularyGame.wordHunt) expect(round.questions, isEmpty);
    }
    expect(
      () => VocabularyRound.create(
        game: VocabularyGame.matching,
        level: 0,
        words: words,
        learnerLevel: 'A1',
      ),
      throwsRangeError,
    );
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Games entry shows the five cards and each selection opens a local game',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      tester.view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      if (const bool.fromEnvironment('EXPORT_GAMES_PREVIEW')) {
        await tester.runAsync(() async {
          final font = File('/System/Library/Fonts/SFNS.ttf');
          if (font.existsSync()) {
            await (FontLoader('Roboto')..addFont(
                  Future.value(ByteData.sublistView(await font.readAsBytes())),
                ))
                .load();
          }
          await (FontLoader('MaterialIcons')
                ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
              .load();
        });
      }
      final repo = MemoryLearningRepository()
        ..preferences['onboarded'] = 'true';
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            signedInAuth,
            wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
            learningRepositoryProvider.overrideWith((ref) async => repo),
            chatConnectionProvider.overrideWith((ref) async => false),
            chatRepositoryProvider.overrideWith(
              (ref) async => MemoryChatRepository(),
            ),
          ],
          child: const RepaintBoundary(
            key: ValueKey('games-preview'),
            child: WordlyApp(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(WordlyApp)),
      );
      container.read(routerProvider).go('/chat');
      await tester.pumpAndSettle();
      await tap(tester, find.text('Kelimelerle ilgili oyunlar'));
      expect(find.text('Kelime Oyunları'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(container.read(chatProvider).messages, isEmpty);
      expect(find.text('10 seviye'), findsWidgets);
      if (const bool.fromEnvironment('EXPORT_GAMES_PREVIEW')) {
        await tester.runAsync(() async {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('games-preview')),
          );
          final image = await boundary.toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '.local-assistant/vocabulary-games-preview.png',
          ).writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }
      for (final game in VocabularyGame.values) {
        final card = find.byKey(ValueKey('vocabulary-game-${game.name}'));
        await tester.scrollUntilVisible(
          card,
          160,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(game.titleTr), findsOneWidget);
        expect(
          find.descendant(of: card, matching: find.text('10 seviye')),
          findsOneWidget,
        );
        await tap(tester, card);
        if (game == VocabularyGame.wordHunt) {
          expect(find.byKey(const ValueKey('word-hunt-page')), findsOneWidget);
          expect(find.text('Bir seviye seç'), findsNothing);
          await tap(tester, find.byKey(const ValueKey('start-word-hunt')));
          expect(find.byKey(const ValueKey('word-hunt-game')), findsOneWidget);
          await tap(tester, find.byKey(const ValueKey('close-word-hunt')));
          expect(find.byKey(const ValueKey('word-hunt-page')), findsOneWidget);
          await tap(tester, find.byKey(const ValueKey('close-word-hunt')));
          expect(
            find.byKey(const ValueKey('vocabulary-games-screen')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
          continue;
        }
        if (game == VocabularyGame.matching ||
            game == VocabularyGame.fillBlank) {
          final feature = game == VocabularyGame.matching
              ? 'word-matching'
              : 'fill-blank';
          expect(find.byKey(ValueKey('$feature-page')), findsOneWidget);
          expect(
            find.byType(
              game == VocabularyGame.matching
                  ? WordMatchingView
                  : FillBlankView,
            ),
            findsOneWidget,
          );
          expect(find.text('Bir seviye seç'), findsNothing);
          expect(
            find.byKey(const ValueKey('vocabulary-game-session')),
            findsNothing,
          );
          if (game == VocabularyGame.fillBlank) {
            await tap(tester, find.byKey(const ValueKey('start-fill-blank')));
            expect(
              find.byKey(const ValueKey('vocabulary-game-session')),
              findsOneWidget,
            );
            expect(find.byKey(const ValueKey('game-question')), findsOneWidget);
            await tap(
              tester,
              find.byKey(const ValueKey('close-vocabulary-game')),
            );
            expect(find.byType(FillBlankView), findsOneWidget);
          }
          await tap(tester, find.byKey(ValueKey('close-$feature')));
          expect(
            find.byKey(const ValueKey('vocabulary-games-screen')),
            findsOneWidget,
          );
          continue;
        }
        expect(find.text('Bir seviye seç'), findsOneWidget);
        expect(find.byKey(const ValueKey('game-level-10')), findsOneWidget);
        if (game == VocabularyGame.quickWord) {
          expect(
            tester
                .widget<OutlinedButton>(
                  find.byKey(const ValueKey('game-level-2')),
                )
                .onPressed,
            isNull,
          );
        }
        await tap(tester, find.byKey(const ValueKey('game-level-1')));
        expect(
          find.byKey(const ValueKey('vocabulary-game-session')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('game-question')), findsOneWidget);
        if (game != VocabularyGame.wordHunt) {
          await tap(tester, find.byKey(const ValueKey('game-answer-0')));
          expect(find.byKey(const ValueKey('game-feedback')), findsOneWidget);
        }
        await tap(tester, find.byKey(const ValueKey('close-vocabulary-game')));
        expect(
          find.byKey(const ValueKey('vocabulary-games-screen')),
          findsOneWidget,
        );
        if (game == VocabularyGame.quickWord) {
          expect(repo.preferences['quickWordUnlockedLevel'], isNull);
          final quickWordCard = find.byKey(
            const ValueKey('vocabulary-game-quickWord'),
          );
          await tap(tester, quickWordCard);
          await tap(tester, find.byKey(const ValueKey('game-level-1')));
          final catalog = container.read(learningProvider).requireValue.words;
          Future<void> finishQuickRound(
            int questionCount,
            int correctCount,
          ) async {
            for (var index = 0; index < questionCount; index++) {
              final prompt = tester
                  .widget<Text>(find.byKey(const ValueKey('game-question')))
                  .data!;
              final answer = catalog
                  .firstWhere((w) => w.english == prompt)
                  .turkish;
              final choice = index < correctCount
                  ? find.widgetWithText(OutlinedButton, answer)
                  : find.byWidgetPredicate((widget) {
                      return widget is OutlinedButton &&
                          widget.key is ValueKey<String> &&
                          (widget.key! as ValueKey<String>).value.startsWith(
                            'game-answer-',
                          ) &&
                          (widget.child as Text).data != answer;
                    }).first;
              await tap(tester, choice);
              await tap(
                tester,
                find.byKey(const ValueKey('next-game-question')),
              );
            }
          }

          await finishQuickRound(4, 3);
          expect(find.textContaining('en az 4 doğru cevap'), findsOneWidget);
          expect(repo.preferences['quickWordUnlockedLevel'], isNull);
          await tap(tester, find.text('Tekrar oyna'));
          await finishQuickRound(4, 4);
          expect(find.text('Seviye 2 açıldı!'), findsOneWidget);
          expect(repo.preferences['quickWordUnlockedLevel'], '2');
          await tap(tester, find.text('Tekrar oyna'));
          await finishQuickRound(4, 4);
          expect(find.text('Seviye 2 açıldı!'), findsNothing);
          expect(repo.preferences['quickWordUnlockedLevel'], '2');
          await tap(
            tester,
            find.byKey(const ValueKey('close-vocabulary-game')),
          );
          await tap(tester, quickWordCard);
          expect(
            tester
                .widget<OutlinedButton>(
                  find.byKey(const ValueKey('game-level-3')),
                )
                .onPressed,
            isNull,
          );
          await tap(tester, find.byKey(const ValueKey('game-level-2')));
          expect(find.text('Seviye 2'), findsOneWidget);
          await finishQuickRound(5, 3);
          expect(find.text('3 / 5 doğru'), findsOneWidget);
          expect(repo.preferences['quickWordUnlockedLevel'], '2');
          await tap(tester, find.text('Tekrar oyna'));
          await finishQuickRound(5, 4);
          expect(find.text('4 / 5 doğru'), findsOneWidget);
          expect(find.text('Seviye 3 açıldı!'), findsOneWidget);
          expect(repo.preferences['quickWordUnlockedLevel'], '3');
          await tap(
            tester,
            find.byKey(const ValueKey('close-vocabulary-game')),
          );
        }
      }
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(0);
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const ValueKey('close-vocabulary-games')));
      expect(find.text('Kelimelerle ilgili oyunlar'), findsOneWidget);
      expect(container.read(chatProvider).messages, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Game cards and level selection fit a narrow screen with large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final repo = MemoryLearningRepository()
        ..preferences['onboarded'] = 'true';
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            signedInAuth,
            wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
            learningRepositoryProvider.overrideWith((ref) async => repo),
          ],
          child: MaterialApp(
            theme: ThemeData.dark(),
            home: const VocabularyGamesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final game in VocabularyGame.values) {
        final card = find.byKey(ValueKey('vocabulary-game-${game.name}'));
        await tester.scrollUntilVisible(
          card,
          160,
          scrollable: find.byType(Scrollable).first,
        );
        await tap(tester, card);
        if (game == VocabularyGame.wordHunt) {
          expect(find.byKey(const ValueKey('word-hunt-page')), findsOneWidget);
          expect(find.text('Bir seviye seç'), findsNothing);
          await tap(tester, find.byKey(const ValueKey('start-word-hunt')));
          expect(find.byKey(const ValueKey('word-hunt-game')), findsOneWidget);
          await tap(tester, find.byKey(const ValueKey('close-word-hunt')));
          expect(find.byKey(const ValueKey('word-hunt-page')), findsOneWidget);
          await tap(tester, find.byKey(const ValueKey('close-word-hunt')));
          expect(
            find.byKey(const ValueKey('vocabulary-games-screen')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
          continue;
        }
        if (game == VocabularyGame.matching ||
            game == VocabularyGame.fillBlank) {
          final feature = game == VocabularyGame.matching
              ? 'word-matching'
              : 'fill-blank';
          expect(
            find.byType(
              game == VocabularyGame.matching
                  ? WordMatchingView
                  : FillBlankView,
            ),
            findsOneWidget,
          );
          if (game == VocabularyGame.fillBlank) {
            await tap(tester, find.byKey(const ValueKey('start-fill-blank')));
            expect(
              find.byKey(const ValueKey('vocabulary-game-session')),
              findsOneWidget,
            );
            expect(find.byKey(const ValueKey('game-question')), findsOneWidget);
            await tap(
              tester,
              find.byKey(const ValueKey('close-vocabulary-game')),
            );
            expect(find.byType(FillBlankView), findsOneWidget);
          }
          await tap(tester, find.byKey(ValueKey('close-$feature')));
          expect(tester.takeException(), isNull);
          continue;
        }
        final level = game == VocabularyGame.quickWord ? 1 : 10;
        await tap(tester, find.byKey(ValueKey('game-level-$level')));
        expect(find.byKey(const ValueKey('game-question')), findsOneWidget);
        await tap(tester, find.byKey(const ValueKey('close-vocabulary-game')));
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'Correct matching answers produce a score and replay resets the round',
    (tester) async {
      final deck = words.take(5).toList();
      await tester.pumpWidget(
        MaterialApp(
          home: VocabularyGameScreen(
            game: VocabularyGame.matching,
            level: 1,
            words: deck,
            learnerLevel: 'A1',
            turkish: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (var i = 0; i < 4; i++) {
        final prompt = tester
            .widget<Text>(find.byKey(const ValueKey('game-question')))
            .data!;
        final answer = deck.firstWhere((w) => w.english == prompt).turkish;
        await tap(tester, find.widgetWithText(OutlinedButton, answer));
        expect(find.text('Doğru cevap!'), findsOneWidget);
        await tap(tester, find.byKey(const ValueKey('next-game-question')));
      }
      expect(find.text('4 / 4 doğru'), findsOneWidget);
      final appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
      final resultTop = tester.getTopLeft(find.text('Seviye 1')).dy;
      expect(resultTop - appBarBottom, closeTo(8, 0.1));
      await tap(tester, find.text('Tekrar oyna'));
      expect(find.text('1/4'), findsOneWidget);
      expect(find.byKey(const ValueKey('game-score')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Quick game pauses in background and reveals the answer on timeout',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: VocabularyGameScreen(
            game: VocabularyGame.quickWord,
            level: 1,
            words: words.take(5).toList(),
            learnerLevel: 'A1',
            turkish: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 30));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('21 saniye'), findsOneWidget);
      expect(find.text('Oyun duraklatıldı'), findsOneWidget);
      await tap(tester, find.text('Devam et'));
      await tester.pump(const Duration(seconds: 22));
      expect(find.textContaining('Süre doldu!'), findsOneWidget);
      expect(
        tester
            .widget<OutlinedButton>(find.byKey(const ValueKey('game-answer-0')))
            .onPressed,
        isNull,
      );
      await tap(tester, find.byKey(const ValueKey('next-game-question')));
      expect(find.text('21 saniye'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 30));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Word hunt uses individual letter tiles, supports erase and checks the word',
    (tester) async {
      final book = words.firstWhere((word) => word.english == 'book');
      await tester.pumpWidget(
        MaterialApp(
          home: VocabularyGameScreen(
            game: VocabularyGame.wordHunt,
            level: 1,
            words: [book],
            learnerLevel: 'A1',
            turkish: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final used = <int>{};
      for (final letter in 'BOOK'.split('')) {
        final index = List.generate(4, (i) => i).firstWhere(
          (i) =>
              !used.contains(i) &&
              tester
                      .widget<Text>(
                        find.descendant(
                          of: find.byKey(ValueKey('game-letter-$i')),
                          matching: find.byType(Text),
                        ),
                      )
                      .data ==
                  letter,
        );
        used.add(index);
        await tap(tester, find.byKey(ValueKey('game-letter-$index')));
        expect(
          tester
              .widget<OutlinedButton>(
                find.byKey(ValueKey('game-letter-$index')),
              )
              .onPressed,
          isNull,
        );
      }
      await tap(tester, find.text('Son harfi sil'));
      final last = used.last;
      expect(
        tester
            .widget<OutlinedButton>(find.byKey(ValueKey('game-letter-$last')))
            .onPressed,
        isNotNull,
      );
      await tap(tester, find.byKey(ValueKey('game-letter-$last')));
      await tap(tester, find.text('Kontrol et'));
      expect(find.text('Doğru cevap!'), findsOneWidget);
      await tap(tester, find.byKey(const ValueKey('next-game-question')));
      expect(find.text('1 / 1 doğru'), findsOneWidget);
    },
  );
}
