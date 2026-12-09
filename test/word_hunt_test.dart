import 'dart:io';
import 'dart:ui' as ui;
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/features/words/domain/word.dart';
import 'package:wordly/features/word_hunt/domain/word_hunt_round.dart';
import 'package:wordly/features/word_hunt/presentation/word_hunt_page.dart';
import 'package:wordly/features/word_hunt/presentation/word_hunt_game.dart';

Word word(String text, {String? meaning}) => Word(
  id: text,
  english: text,
  turkish: meaning ?? text,
  pronunciation: '',
  example: '',
  translation: '',
  level: 'A1',
  category: 'General',
);
final words = [
  'teacher',
  'tea',
  'eat',
  'ear',
  'cat',
  'tree',
].map(word).toList();

Finder availableTile(String letter) => find.byWidgetPredicate((widget) {
  if (widget is! FilledButton || widget.onPressed == null) return false;
  if (widget.child case FittedBox(child: Text(data: final label))) {
    return label == letter;
  }
  return false;
}).first;

Future<void> choose(WidgetTester tester, String text) async {
  for (final letter in text.toUpperCase().split('')) {
    final tile = availableTile(letter);
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pump();
  }
}

Future<void> check(WidgetTester tester) async {
  final next = find.byKey(const ValueKey('next-hunt-level'));
  if (next.evaluate().isNotEmpty) {
    await tester.ensureVisible(next);
    await tester.tap(next);
  } else {
    await tester.pump(const Duration(milliseconds: 750));
  }
  await tester.pumpAndSettle();
}

void main() {
  test('Round validates dictionary words and repeated letter counts', () {
    final round = WordHuntRound.create(
      words: words,
      learnerLevel: 'A1',
      random: Random(4),
    )!;
    expect(round.seed, 'teacher');
    expect(round.goal, 4);
    expect(round.accepts(' TREE '), isTrue);
    expect(round.accepts('rat'), isFalse);
    expect(WordHuntRound.canBuild('tree', 'teacher'), isTrue);
    expect(WordHuntRound.canBuild('teee', 'teacher'), isFalse);
    expect(WordHuntRound.canBuild('at', 'teacher'), isFalse);
    expect(WordHuntRound.create(words: [], learnerLevel: 'A1'), isNull);
  });

  testWidgets(
    'Intro starts hunt; score, duplicate, shuffle, pause and next level work',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: WordHuntPage(words: words, learnerLevel: 'A1', turkish: true),
        ),
      );
      final start = find.byKey(const ValueKey('start-word-hunt'));
      await tester.ensureVisible(start);
      await tester.tap(start);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('word-hunt-game')), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('00:02'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 10));
      expect(find.text('00:02'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await choose(tester, 'tea');
      await check(tester);
      expect(find.byKey(const ValueKey('hunt-found-tea')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('hunt-score'))).data,
        '10',
      );
      await choose(tester, 'tea');
      await check(tester);
      expect(find.text('Bu kelimeyi zaten buldun.'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('hunt-score'))).data,
        '10',
      );
      await choose(tester, 'rat');
      await check(tester);
      expect(
        find.text('Bu kelime listede yok. Başka bir kelime dene.'),
        findsOneWidget,
      );
      await choose(tester, 'cat');
      await tester.ensureVisible(
        find.byKey(const ValueKey('shuffle-hunt-letters')),
      );
      await tester.tap(find.byKey(const ValueKey('shuffle-hunt-letters')));
      await tester.pump();
      expect(find.byKey(const ValueKey('hunt-candidate')), findsNothing);
      for (final text in ['cat', 'eat', 'tree']) {
        await choose(tester, text);
        await check(tester);
      }
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('hunt-score'))).data,
        '40',
      );
      expect(find.text('Sonraki Seviye'), findsOneWidget);
      final stopped = tester
          .widget<Text>(find.byKey(const ValueKey('hunt-timer')))
          .data;
      await tester.pump(const Duration(seconds: 3));
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('hunt-timer'))).data,
        stopped,
      );
      await check(tester);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('hunt-timer'))).data,
        anyOf('00:00', '00:01'),
      );
      expect(find.byKey(const ValueKey('hunt-found-tea')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'A held tap and a pause on an unfinished word do not lose the selection',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: WordHuntGame(words: words, learnerLevel: 'A1', turkish: true),
        ),
      );
      await tester.pumpAndSettle();
      await choose(tester, 'teac');
      await tester.pump(const Duration(milliseconds: 750));
      expect(find.text('TEAC'), findsOneWidget);
      await choose(tester, 'he');
      final gesture = await tester.startGesture(
        tester.getCenter(availableTile('R')),
      );
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byKey(const ValueKey('hunt-found-teacher')), findsNothing);
      await gesture.up();
      await check(tester);
      expect(find.byKey(const ValueKey('hunt-found-teacher')), findsOneWidget);
      expect(find.byKey(const ValueKey('hunt-candidate')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'Dragging checks on release and never accepts a prefix mid-gesture',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: WordHuntGame(words: words, learnerLevel: 'A1', turkish: true),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kelimeyi Kontrol Et'), findsNothing);
      final used = <int>{};
      final centers = <Offset>[];
      for (final letter in 'TEACHER'.split('')) {
        final index = List.generate(7, (i) => i).firstWhere(
          (i) =>
              !used.contains(i) &&
              tester
                      .widget<Text>(
                        find.descendant(
                          of: find.byKey(ValueKey('hunt-letter-$i')),
                          matching: find.byType(Text),
                        ),
                      )
                      .data ==
                  letter,
        );
        used.add(index);
        centers.add(
          tester.getCenter(find.byKey(ValueKey('hunt-letter-$index'))),
        );
      }
      final gesture = await tester.startGesture(centers.first);
      await gesture.moveBy(const Offset(20, 0));
      await tester.pump();
      for (var i = 1; i < centers.length; i++) {
        await gesture.moveTo(centers[i]);
        await tester.pump();
        if (i == 2) {
          await tester.pump(const Duration(seconds: 1));
          expect(find.byKey(const ValueKey('hunt-found-tea')), findsNothing);
          expect(
            tester.widget<Text>(find.byKey(const ValueKey('hunt-score'))).data,
            '0',
          );
        }
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('hunt-found-teacher')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('hunt-score'))).data,
        '10',
      );
      expect(find.byKey(const ValueKey('hunt-candidate')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'Help reveals a meaning before the word and only suggests unfound words',
    (tester) async {
      final spoken = <String>[];
      const speech = MethodChannel('wordly/speech');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(speech, (
        call,
      ) async {
        spoken.add((call.arguments as Map)['text'] as String);
        return null;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          speech,
          null,
        ),
      );
      final catalog = words
          .map((w) => word(w.english, meaning: 'meaning-${w.english}'))
          .toList();
      await tester.pumpWidget(
        MaterialApp(
          home: WordHuntGame(words: catalog, learnerLevel: 'A1', turkish: true),
        ),
      );
      await tester.pumpAndSettle();
      final help = find.byKey(const ValueKey('hunt-help'));
      Future<void> tapHelp() async {
        await tester.ensureVisible(help);
        await tester.tap(help);
        await tester.pumpAndSettle();
      }

      await tapHelp();
      final meaning = tester
          .widget<Text>(find.byKey(const ValueKey('hunt-help-meaning')))
          .data!;
      expect(meaning, startsWith('meaning-'));
      expect(find.byKey(const ValueKey('hunt-help-word')), findsNothing);
      await tapHelp();
      final first = tester
          .widget<Text>(find.byKey(const ValueKey('hunt-help-word')))
          .data!;
      expect(meaning, 'meaning-$first');
      final listen = find.byKey(const ValueKey('speak-hunt-help'));
      await tester.ensureVisible(listen);
      await tester.tap(listen);
      await tester.pumpAndSettle();
      expect(spoken, [first]);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('hunt-score'))).data,
        '0',
      );
      expect(find.byKey(ValueKey('hunt-found-$first')), findsNothing);
      await tapHelp();
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('hunt-help-meaning')))
            .data,
        isNot(meaning),
      );
      expect(find.byKey(const ValueKey('hunt-help-word')), findsNothing);
      await tapHelp();
      final second = tester
          .widget<Text>(find.byKey(const ValueKey('hunt-help-word')))
          .data!;
      await choose(tester, second);
      await check(tester);
      expect(find.byKey(const ValueKey('hunt-help-word')), findsNothing);
      expect(find.byKey(const ValueKey('hunt-help-meaning')), findsNothing);
      await tapHelp();
      await tapHelp();
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('hunt-help-word'))).data,
        isNot(second),
      );
      for (final other
          in words.map((w) => w.english).where((w) => w != second).take(3)) {
        await choose(tester, other);
        await check(tester);
      }
      expect(help, findsNothing);
      await check(tester);
      expect(help, findsOneWidget);
      expect(find.byKey(const ValueKey('hunt-help-word')), findsNothing);
      expect(find.byKey(const ValueKey('hunt-help-meaning')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  for (final size in [(390.0, 844.0, 1.0, true), (320.0, 700.0, 2.0, false)]) {
    testWidgets('Hunt intro and circular board fit $size', (tester) async {
      tester.view.physicalSize = Size(size.$1, size.$2);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = size.$3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      if (const bool.fromEnvironment('EXPORT_HUNT_PREVIEW')) {
        await tester.runAsync(() async {
          final font = ByteData.sublistView(
            await File('/System/Library/Fonts/SFNS.ttf').readAsBytes(),
          );
          for (final name in ['Roboto', 'Ahem']) {
            await (FontLoader(name)..addFont(Future.value(font))).load();
          }
          await (FontLoader('MaterialIcons')
                ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
              .load();
        });
      }
      Future<void> preview(String name) async {
        if (!const bool.fromEnvironment('EXPORT_HUNT_PREVIEW') || !size.$4) {
          return;
        }
        await tester.runAsync(() async {
          final image = await tester
              .renderObject<RenderRepaintBoundary>(
                find.byKey(const ValueKey('hunt-preview')),
              )
              .toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '.local-assistant/word-hunt-$name-preview.png',
          ).writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'Roboto'),
          builder: (_, child) => RepaintBoundary(
            key: const ValueKey('hunt-preview'),
            child: child!,
          ),
          home: WordHuntPage(
            words: words,
            learnerLevel: 'A1',
            turkish: size.$4,
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (const bool.fromEnvironment('EXPORT_HUNT_PREVIEW')) {
        await tester.runAsync(
          () => precacheImage(
            const AssetImage('assets/images/word_hunt_robot.png'),
            tester.element(find.byType(WordHuntPage)),
          ),
        );
        await tester.pumpAndSettle();
      }
      await preview('intro');
      final start = find.byKey(const ValueKey('start-word-hunt'));
      await tester.ensureVisible(start);
      await tester.tap(start);
      await tester.pumpAndSettle();
      await choose(tester, 'tea');
      await check(tester);
      await preview('game');
      final help = find.byKey(const ValueKey('hunt-help'));
      await tester.ensureVisible(help);
      await tester.tap(help);
      await tester.pumpAndSettle();
      await tester.ensureVisible(help);
      await tester.tap(help);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('hunt-help-word')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
