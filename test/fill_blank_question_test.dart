import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/features/fill_blank/presentation/widgets/fill_blank_question_view.dart';
import 'package:wordly/features/games/domain/vocabulary_game.dart';
import 'package:wordly/features/games/presentation/vocabulary_game_screen.dart';
import 'package:wordly/features/words/domain/word.dart';

const sampleWord = Word(
  id: 'opportunity',
  english: 'opportunity',
  turkish: 'fırsat',
  pronunciation: '',
  example: 'She got a great opportunity at a new job.',
  translation: 'Yeni bir işte harika bir fırsat elde etti.',
  level: 'B1',
  category: 'General',
);
const sample = VocabularyQuestion(
  word: sampleWord,
  prompt: 'She got a great _____ at a new job.',
  answer: 'opportunity',
  options: ['problem', 'danger', 'opportunity', 'idea'],
);

void main() {
  testWidgets(
    'Fill blank plays ten questions, freezes answered choices and speaks the masked sentence',
    (tester) async {
      final words =
          (jsonDecode(File('assets/data/words.json').readAsStringSync())
                  as List)
              .map((e) => Word.fromJson(e as Map<String, dynamic>))
              .where((w) => w.level == 'A1')
              .toList();
      final spoken = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: VocabularyGameScreen(
            game: VocabularyGame.fillBlank,
            level: 1,
            words: words,
            learnerLevel: 'A1',
            turkish: true,
            onSpeak: (text) async => spoken.add(text),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('1/10'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('00:03'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('speak-fill-blank')));
      await tester.pump();
      expect(spoken.single, contains('blank'));
      final next = find.byKey(const ValueKey('next-game-question'));
      expect(tester.widget<FilledButton>(next).onPressed, isNull);
      for (var i = 0; i < 10; i++) {
        final view = tester.widget<FillBlankQuestionView>(
          find.byType(FillBlankQuestionView),
        );
        final answer = i == 0
            ? view.question.options.firstWhere((a) => a != view.question.answer)
            : view.question.answer;
        final button = find.widgetWithText(OutlinedButton, answer);
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
        for (var j = 0; j < view.question.options.length; j++) {
          expect(
            tester
                .widget<OutlinedButton>(find.byKey(ValueKey('game-answer-$j')))
                .onPressed,
            isNull,
          );
        }
        await tester.pump(const Duration(seconds: 2));
        expect(find.text('00:03'), findsOneWidget);
        await tester.ensureVisible(next);
        await tester.tap(next);
        await tester.pumpAndSettle();
      }
      expect(find.text('9 / 10 doğru'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final config in [
    (390.0, 844.0, 1.0, true),
    (320.0, 700.0, 2.0, false),
  ]) {
    testWidgets('Reference question feedback fits $config', (tester) async {
      tester.view.physicalSize = Size(config.$1, config.$2);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = config.$3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      if (const bool.fromEnvironment('EXPORT_FILL_QUESTION_PREVIEW')) {
        await tester.runAsync(() async {
          final font = ByteData.sublistView(
            await File('/System/Library/Fonts/SFNS.ttf').readAsBytes(),
          );
          for (final family in ['Roboto', 'Ahem']) {
            await (FontLoader(family)..addFont(Future.value(font))).load();
          }
          await (FontLoader('MaterialIcons')
                ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
              .load();
        });
      }
      var nexts = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'Roboto'),
          builder: (_, child) => RepaintBoundary(
            key: const ValueKey('fill-question-preview'),
            child: child!,
          ),
          home: Scaffold(
            backgroundColor: const Color(0xFFF8F6FF),
            appBar: AppBar(
              backgroundColor: const Color(0xFFF8F6FF),
              foregroundColor: const Color(0xFF21194D),
              centerTitle: true,
              leading: const Icon(Icons.chevron_left_rounded),
              title: Text(
                config.$4 ? 'Boşluk Doldurma' : 'Fill in the Blank',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            body: FillBlankQuestionView(
              question: sample,
              index: 3,
              total: 10,
              elapsed: 45,
              selected: 'opportunity',
              revealed: true,
              turkish: config.$4,
              onAnswer: (_) => fail('Already answered'),
              onNext: () => nexts++,
              onSpeak: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('4/10'), findsOneWidget);
      expect(find.text('00:45'), findsOneWidget);
      final correct = tester.widget<OutlinedButton>(
        find.byKey(const ValueKey('game-answer-2')),
      );
      expect(
        correct.style!.backgroundColor!.resolve({WidgetState.disabled}),
        const Color(0xFFF0FBF5),
      );
      if (const bool.fromEnvironment('EXPORT_FILL_QUESTION_PREVIEW') &&
          config.$4) {
        await tester.runAsync(() async {
          final image = await tester
              .renderObject<RenderRepaintBoundary>(
                find.byKey(const ValueKey('fill-question-preview')),
              )
              .toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '.local-assistant/fill-blank-question-preview.png',
          ).writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }
      final next = find.byKey(const ValueKey('next-game-question'));
      await tester.ensureVisible(next);
      await tester.pumpAndSettle();
      await tester.tap(next);
      expect(nexts, 1);
      expect(tester.takeException(), isNull);
    });
  }
}
