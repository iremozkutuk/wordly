import 'auth_fixtures.dart';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:wordly/app/app.dart';
import 'package:wordly/features/home/data/pronunciation_service.dart';
import 'package:wordly/features/learning/presentation/learning_controller.dart';
import 'package:wordly/features/words/presentation/providers/word_catalog_providers.dart';
import 'widget_test.dart' show FixtureWordRepository, MemoryLearningRepository;

void main() {
  setUpAll(() => initializeDateFormatting('tr'));
  for (final config in [
    (390.0, 1.0, 'light'),
    (320.0, 1.0, 'dark'),
    (390.0, 2.0, 'dark'),
    (430.0, 1.0, 'light'),
  ]) {
    testWidgets(
      'Reference home fits ${config.$1} at ${config.$2}x in ${config.$3}',
      (tester) async {
        tester.view.physicalSize = Size(config.$1, 844);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
        tester.view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
        tester.platformDispatcher.textScaleFactorTestValue = config.$2;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);
        addTearDown(tester.view.resetViewPadding);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final repo = MemoryLearningRepository()
          ..preferences.addAll({'onboarded': 'true', 'theme': config.$3});
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              signedInAuth,
              wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
              learningRepositoryProvider.overrideWith((ref) async => repo),
            ],
            child: const RepaintBoundary(
              key: ValueKey('home-preview'),
              child: WordlyApp(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Wordly'), findsOneWidget);
        if (find.byKey(const ValueKey('home-speak')).evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('home-speak')),
            150,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
        }
        expect(find.byKey(const ValueKey('home-speak')), findsOneWidget);
        expect(tester.takeException(), isNull);
        if (config.$1 == 390 && config.$2 == 1) {
          final context = tester.element(
            find.byKey(const ValueKey('home-learn')),
          );
          await tester.runAsync(() async {
            await Future.wait([
              precacheImage(
                const AssetImage('assets/images/home_globe.png'),
                context,
              ),
              precacheImage(
                const AssetImage('assets/images/home_books.png'),
                context,
              ),
            ]);
          });
          await tester.pumpAndSettle();
          await tester.runAsync(() async {
            final boundary = tester.renderObject<RenderRepaintBoundary>(
              find.byKey(const ValueKey('home-preview')),
            );
            final image = await boundary.toImage(pixelRatio: 2);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            await File(
              '/tmp/wordly-home-preview.png',
            ).writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('home-learn')),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('home-learn')));
        await tester.pumpAndSettle();
        expect(repo.completed.length, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
  test('Pronunciation sends English word to native speech channel', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    const channel = MethodChannel('wordly/speech');
    final calls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await const PronunciationService().speak('school');
    expect(calls.single.method, 'speak');
    expect(calls.single.arguments, {'text': 'school'});
  });
}
