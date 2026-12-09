import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/features/word_matching/domain/entities/word_match_pair.dart';
import 'package:wordly/features/word_matching/presentation/pages/word_matching_game.dart';
import 'package:wordly/features/word_matching/presentation/widgets/word_matching_view.dart';
import 'package:wordly/features/word_matching/presentation/widgets/word_matching_success.dart';

const pairs = [
  WordMatchPair(id: 'adventure', english: 'adventure', turkish: 'macera'),
  WordMatchPair(
    id: 'confident',
    english: 'confident',
    turkish: 'kendinden emin',
  ),
  WordMatchPair(id: 'opportunity', english: 'opportunity', turkish: 'fırsat'),
  WordMatchPair(id: 'danger', english: 'danger', turkish: 'tehlike'),
  WordMatchPair(id: 'explore', english: 'explore', turkish: 'keşfetmek'),
  WordMatchPair(id: 'success', english: 'success', turkish: 'başarı'),
];
Finder card(String side, String id) => find.byKey(ValueKey('match-$side-$id'));

Future<void> connect(WidgetTester tester, String left, String right) async {
  await tester.ensureVisible(card('left', left));
  await tester.tap(card('left', left));
  await tester.pump();
  await tester.ensureVisible(card('right', right));
  await tester.tap(card('right', right));
  await tester.pump();
}

Future<void> loadPreviewFonts(WidgetTester tester) async {
  await tester.runAsync(() async {
    await (FontLoader('Roboto')..addFont(
          Future.value(
            ByteData.sublistView(
              await File('/System/Library/Fonts/SFNS.ttf').readAsBytes(),
            ),
          ),
        ))
        .load();
    await (FontLoader('Ahem')..addFont(
          Future.value(
            ByteData.sublistView(
              await File('/System/Library/Fonts/SFNS.ttf').readAsBytes(),
            ),
          ),
        ))
        .load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
}

void main() {
  testWidgets(
    'Start opens the playable board; checking supports corrections and a new round',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: WordMatchingView(pairs: pairs)),
        ),
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('start-word-matching')),
      );
      await tester.tap(find.byKey(const ValueKey('start-word-matching')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('word-matching-game')), findsOneWidget);
      final check = find.byKey(const ValueKey('check-word-matches'));
      expect(tester.widget<FilledButton>(check).onPressed, isNull);
      await connect(tester, 'adventure', 'danger');
      await connect(tester, 'danger', 'adventure');
      for (final id in ['confident', 'opportunity', 'explore', 'success']) {
        await connect(tester, id, id);
      }
      await tester.ensureVisible(check);
      await tester.tap(check);
      await tester.pump();
      expect(
        find.text('Kırmızı bağlantıları düzeltip tekrar kontrol et.'),
        findsOneWidget,
      );
      await connect(tester, 'adventure', 'adventure');
      expect(find.text('5/6'), findsOneWidget);
      await connect(tester, 'danger', 'danger');
      await tester.ensureVisible(check);
      await tester.tap(check);
      await tester.pump();
      expect(
        find.byKey(const ValueKey('word-matching-success')),
        findsOneWidget,
      );
      expect(find.text('Harika! 🎉'), findsOneWidget);
      expect(find.text('6/6'), findsOneWidget);
      expect(check, findsNothing);
      final stopped = tester
          .widget<Text>(find.byKey(const ValueKey('matching-timer')))
          .data;
      await tester.pump(const Duration(seconds: 3));
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('matching-timer'))).data,
        stopped,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('next-matching-level')),
      );
      await tester.tap(find.byKey(const ValueKey('next-matching-level')));
      await tester.pump();
      expect(find.text('0/6'), findsOneWidget);
      expect(tester.widget<FilledButton>(check).onPressed, isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('Dragging connects endpoints and the timer advances', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: WordMatchingGame(pairs: pairs, turkish: true)),
    );
    final start = tester.getCenter(card('left', 'adventure'));
    final end = tester.getCenter(card('right', 'adventure'));
    final gesture = await tester.startGesture(start);
    // Begin horizontally so a long diagonal is not interpreted as scrolling.
    await gesture.moveBy(const Offset(30, 0));
    await gesture.moveTo(end);
    await gesture.up();
    await tester.pump();
    expect(find.text('1/6'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('00:02'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'Reference layout fits a phone and large text remains scrollable',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      if (const bool.fromEnvironment('EXPORT_MATCHING_PREVIEW')) {
        await loadPreviewFonts(tester);
      }
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'Roboto'),
          builder: (_, child) => RepaintBoundary(
            key: const ValueKey('matching-preview'),
            child: child!,
          ),
          home: const WordMatchingGame(pairs: pairs, turkish: true),
        ),
      );
      await tester.pumpAndSettle();
      for (final id in ['adventure', 'confident', 'opportunity']) {
        await connect(tester, id, id);
      }
      expect(find.text('3/6'), findsOneWidget);
      expect(tester.takeException(), isNull);
      if (const bool.fromEnvironment('EXPORT_MATCHING_PREVIEW')) {
        await tester.runAsync(() async {
          final image = await tester
              .renderObject<RenderRepaintBoundary>(
                find.byKey(const ValueKey('matching-preview')),
              )
              .toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '.local-assistant/word-matching-game-preview.png',
          ).writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }
      tester.view.physicalSize = const Size(320, 700);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('check-word-matches')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kontrol Et').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Success summary shows round results and fits large text in both languages',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      var advanced = 0;
      Future<void> mount(bool turkish) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(fontFamily: 'Roboto'),
            builder: (_, child) => RepaintBoundary(
              key: const ValueKey('success-preview'),
              child: child!,
            ),
            home: Scaffold(
              backgroundColor: const Color(0xFFF8F7FF),
              appBar: AppBar(
                title: Text(turkish ? 'Kelime Eşleştirme' : 'Word Matching'),
                centerTitle: true,
                backgroundColor: const Color(0xFFF8F7FF),
              ),
              body: WordMatchingSuccess(
                turkish: turkish,
                time: '01:12',
                correct: 6,
                total: 6,
                onNext: () => advanced++,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      if (const bool.fromEnvironment('EXPORT_MATCHING_PREVIEW')) {
        await loadPreviewFonts(tester);
      }
      await mount(true);
      expect(find.text('01:12'), findsOneWidget);
      expect(find.text('6/6'), findsOneWidget);
      expect(find.text('Harika! 🎉'), findsOneWidget);
      if (const bool.fromEnvironment('EXPORT_MATCHING_PREVIEW')) {
        await tester.runAsync(
          () => precacheImage(
            const AssetImage('assets/images/word_matching_success.png'),
            tester.element(find.byType(WordMatchingSuccess)),
          ),
        );
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final image = await tester
              .renderObject<RenderRepaintBoundary>(
                find.byKey(const ValueKey('success-preview')),
              )
              .toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '.local-assistant/word-matching-success-preview.png',
          ).writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }
      tester.view.physicalSize = const Size(320, 700);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await mount(false);
      final next = find.byKey(const ValueKey('next-matching-level'));
      await tester.ensureVisible(next);
      await tester.pumpAndSettle();
      await tester.tap(next);
      expect(advanced, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
