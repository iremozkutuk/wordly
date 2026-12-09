import 'auth_fixtures.dart';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:wordly/app/app.dart';
import 'package:wordly/app/router/app_router.dart';
import 'package:wordly/app/splash/cinematic_scene.dart';
import 'package:wordly/features/learning/presentation/learning_controller.dart';
import 'package:wordly/features/words/presentation/providers/word_catalog_providers.dart';
import 'widget_test.dart' show FixtureWordRepository, MemoryLearningRepository;

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr');
    if (Platform.isMacOS) {
      await (FontLoader('Roboto')..addFont(
            File(
              '/System/Library/Fonts/SFNS.ttf',
            ).readAsBytes().then(ByteData.sublistView),
          ))
          .load();
    }
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  Future<ProviderContainer> mount(WidgetTester tester) async {
    final repo = MemoryLearningRepository()..preferences['onboarded'] = 'true';
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          signedInAuth,
          wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
          learningRepositoryProvider.overrideWith((ref) async => repo),
        ],
        child: const RepaintBoundary(
          key: ValueKey('splash-preview'),
          child: WordlyApp(),
        ),
      ),
    );
    await tester.runAsync(() async {
      for (final asset in CinematicScene.assets) {
        await precacheImage(asset, tester.element(find.byType(WordlyApp)));
      }
    });
    await tester.pump();
    return ProviderScope.containerOf(tester.element(find.byType(WordlyApp)));
  }

  testWidgets(
    'Intro unfolds once, preserves incoming routes and does not replay on resume',
    (tester) async {
      final container = await mount(tester);
      final intro = find.byKey(const ValueKey('wordly-splash'));
      expect(intro, findsOneWidget);
      final router = container.read(routerProvider);
      router.go('/word/a1-000');
      await tester.pump(const Duration(milliseconds: 1000));
      final opening = tester
          .widget<CinematicScene>(find.byType(CinematicScene))
          .progress;
      expect(opening, greaterThan(0));
      expect(opening, lessThan(1));
      await tester.pumpAndSettle();
      expect(intro, findsNothing);
      expect(find.text('elma'), findsOneWidget);
      expect(container.read(routerProvider), same(router));
      router.go('/settings');
      await tester.pumpAndSettle();
      expect(intro, findsNothing);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(intro, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Reduce Motion skips the decorative animation', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await mount(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('wordly-splash')), findsNothing);
    expect(find.text('GÜNÜN KELİMESİ'), findsOneWidget);
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Intro fits narrow phones with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await mount(tester);
    await tester.pump(const Duration(milliseconds: 2100));
    expect(find.byKey(const ValueKey('wordly-splash')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('wordly-splash')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Export the opening sequence and reveal the home screen', (
    tester,
  ) async {
    final originalShadows = debugDisableShadows;
    debugDisableShadows = false;
    try {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      tester.view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      await mount(tester);
      await tester.runAsync(
        () async =>
            Directory('build/splash-cinematic-frames').create(recursive: true),
      );
      for (var i = 0; i < 84; i++) {
        await tester.pump(const Duration(milliseconds: 70));
        await tester.runAsync(() async {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('splash-preview')),
          );
          final image = await boundary.toImage(pixelRatio: 1.5);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            'build/splash-cinematic-frames/frame-${i.toString().padLeft(3, '0')}.png',
          ).writeAsBytes(bytes!.buffer.asUint8List());
          if (i == 45) {
            await File(
              'build/wordly-splash-preview.png',
            ).writeAsBytes(bytes.buffer.asUint8List());
          }
          image.dispose();
        });
      }
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('wordly-splash')), findsNothing);
      expect(find.text('GÜNÜN KELİMESİ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      debugDisableShadows = originalShadows;
    }
  });
}
