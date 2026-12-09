import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/features/home/presentation/widgets/home_word_chase.dart';

void main() {
  setUpAll(() async {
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

  Future<void> mount(
    WidgetTester tester, {
    bool reduced = false,
    bool enabled = true,
    bool scroll = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: TickerMode(
            enabled: enabled,
            child: RepaintBoundary(
              key: const ValueKey('home-chase-preview'),
              child: Scaffold(
                backgroundColor: const Color(0xFF0B0927),
                body: scroll
                    ? ListView(
                        children: const [
                          HomeWordChase(language: 'tr'),
                          SizedBox(height: 1500),
                        ],
                      )
                    : const Center(
                        child: SizedBox(
                          width: 390,
                          child: HomeWordChase(language: 'tr'),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => precacheImage(
        HomeWordChase.runner,
        tester.element(find.byType(HomeWordChase)),
      ),
    );
    await tester.pump();
  }

  AnimationController controller(WidgetTester tester) =>
      tester
              .widget<AnimatedBuilder>(
                find
                    .descendant(
                      of: find.byType(HomeWordChase),
                      matching: find.byType(AnimatedBuilder),
                    )
                    .first,
              )
              .animation
          as AnimationController;

  testWidgets('Chase pauses, resumes and rests between finite sequences', (
    tester,
  ) async {
    await mount(tester);
    await tester.pump(const Duration(seconds: 1));
    final animation = controller(tester);
    expect(animation.value, greaterThan(0));
    await tester.tap(find.byKey(const ValueKey('home-chase-toggle')));
    await tester.pump();
    final frozen = animation.value;
    await tester.pump(const Duration(seconds: 2));
    expect(animation.value, frozen);
    expect(animation.isAnimating, isFalse);
    expect(find.byTooltip('Animasyonu oynat'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('home-chase-toggle')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(animation.value, greaterThan(frozen));
    await tester.pumpAndSettle();
    expect(animation.isCompleted, isTrue);
    await tester.pump(const Duration(seconds: 5));
    expect(animation.isAnimating, isFalse);
    await tester.pump(const Duration(seconds: 5));
    expect(animation.isAnimating, isTrue);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('Hidden tabs and background apps stop the chase', (tester) async {
    await mount(tester);
    await tester.pump(const Duration(seconds: 1));
    final animation = controller(tester);
    await mount(tester, enabled: false);
    final frozen = animation.value;
    await tester.pump(const Duration(seconds: 3));
    expect(animation.value, frozen);
    expect(animation.isAnimating, isFalse);
    await mount(tester);
    expect(animation.isAnimating, isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(animation.isAnimating, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(animation.isAnimating, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Reduced motion is static and scrolling away stops the ticker', (
    tester,
  ) async {
    await mount(tester, reduced: true);
    expect(controller(tester).isAnimating, isFalse);
    expect(find.byKey(const ValueKey('home-chase-toggle')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await mount(tester, scroll: true);
    final animation = controller(tester);
    expect(animation.isAnimating, isTrue);
    await tester.drag(find.byType(ListView), const Offset(0, -650));
    await tester.pumpAndSettle();
    expect(animation.isAnimating, isFalse);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Export the real chase sequence', (tester) async {
    tester.view.physicalSize = const Size(390, 190);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mount(tester);
    await tester.runAsync(
      () async => Directory('build/home-chase-frames').create(recursive: true),
    );
    for (var i = 0; i < 95; i++) {
      await tester.pump(const Duration(milliseconds: 80));
      await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('home-chase-preview')),
        );
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          'build/home-chase-frames/frame-${i.toString().padLeft(3, '0')}.png',
        ).writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }
    expect(controller(tester).isCompleted, isTrue);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
