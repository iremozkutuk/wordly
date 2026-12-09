import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/features/chat/presentation/widgets/word_query_dialog.dart';

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
  }

  Future<void> mount(
    WidgetTester tester, {
    bool turkish = true,
    bool dark = false,
    ValueChanged<String?>? onResult,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          brightness: dark ? Brightness.dark : Brightness.light,
          useMaterial3: true,
        ),
        home: RepaintBoundary(
          key: const ValueKey('query-preview'),
          child: Scaffold(
            backgroundColor: const Color(0xFFEDE7FA),
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () async {
                    final result = await showDialog<String>(
                      context: context,
                      barrierColor: const Color(0xA610132E),
                      builder: (_) => WordQueryDialog(turkish: turkish),
                    );
                    onResult?.call(result);
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
        builder: (context, child) => RepaintBoundary(
          key: const ValueKey('query-full-preview'),
          child: child!,
        ),
      ),
    );
    await tap(tester, find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Examples, random word, clear and validation return the selected word',
    (tester) async {
      String? result;
      await mount(tester, onResult: (value) => result = value);
      await tap(tester, find.text('Anlamını sor'));
      await tester.pumpAndSettle();
      expect(
        find.text('Bir İngilizce kelime veya kısa ifade yaz.'),
        findsOneWidget,
      );
      await tap(
        tester,
        find.byKey(const ValueKey('query-example-opportunity')),
      );
      await tester.pumpAndSettle();
      final input = find.byKey(const ValueKey('word-query-input'));
      expect(
        tester.widget<TextFormField>(input).controller!.text,
        'opportunity',
      );
      expect(
        find.text('Bir İngilizce kelime veya kısa ifade yaz.'),
        findsNothing,
      );
      await tap(tester, find.byKey(const ValueKey('random-query-word')));
      await tester.pumpAndSettle();
      final random = tester.widget<TextFormField>(input).controller!.text;
      expect(random, isNot('opportunity'));
      expect([
        'explore',
        'adventure',
        'confident',
        'success',
      ], contains(random));
      await tap(tester, find.byKey(const ValueKey('clear-query-word')));
      await tester.pumpAndSettle();
      expect(tester.widget<TextFormField>(input).controller!.text, isEmpty);
      await tester.enterText(input, '123');
      await tap(tester, find.text('Anlamını sor'));
      await tester.pumpAndSettle();
      expect(result, isNull);
      expect(find.byType(WordQueryDialog), findsOneWidget);
      await tester.enterText(input, '  opportunity  ');
      await tap(tester, find.text('Anlamını sor'));
      await tester.pumpAndSettle();
      expect(result, 'opportunity');
      expect(find.byType(WordQueryDialog), findsNothing);
    },
  );

  testWidgets('Close and cancel dismiss without submitting a word', (
    tester,
  ) async {
    final results = <String?>[];
    await mount(tester, onResult: results.add);
    await tap(tester, find.byKey(const ValueKey('close-word-query')));
    await tester.pumpAndSettle();
    expect(results, [null]);
    await tap(tester, find.text('Open'));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(results, [null, null]);
  });

  for (final config in [
    (390.0, 844.0, 1.0, true, false),
    (320.0, 700.0, 2.0, true, true),
    (900.0, 1000.0, 1.0, false, false),
  ]) {
    testWidgets('Word query fits keyboard and large text at $config', (
      tester,
    ) async {
      tester.view.physicalSize = Size(config.$1, config.$2);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = config.$3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      if (const bool.fromEnvironment('EXPORT_WORD_QUERY_PREVIEW')) {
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
      await mount(tester, turkish: config.$4, dark: config.$5);
      if (const bool.fromEnvironment('EXPORT_WORD_QUERY_PREVIEW')) {
        await tester.runAsync(
          () => precacheImage(
            const AssetImage('assets/images/word_query_robot.png'),
            tester.element(find.byType(WordQueryDialog)),
          ),
        );
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('query-full-preview')),
          );
          final image = await boundary.toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '.local-assistant/word-query-${config.$1.toInt()}-preview.png',
          ).writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      final input = find.byKey(const ValueKey('word-query-input'));
      await tester.ensureVisible(input);
      await tester.enterText(input, 'explore');
      await tester.pumpAndSettle();
      final submit = find.text(config.$4 ? 'Anlamını sor' : 'Ask meaning');
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      expect(submit.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tap(tester, submit);
      await tester.pumpAndSettle();
      expect(find.byType(WordQueryDialog), findsNothing);
    });
  }
}
