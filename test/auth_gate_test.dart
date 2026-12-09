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
import 'package:wordly/app/splash/arrival_stage.dart';
import 'package:wordly/features/auth/data/local_auth_repository.dart';
import 'package:wordly/features/auth/presentation/auth_controller.dart';
import 'package:wordly/features/learning/presentation/learning_controller.dart';
import 'package:wordly/features/words/presentation/providers/word_catalog_providers.dart';
import 'local_auth_test.dart' show MemoryAuthStore;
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

  Future<ProviderContainer> mount(
    WidgetTester tester,
    LocalAuthRepository auth, {
    bool intro = false,
    MemoryLearningRepository? learning,
  }) async {
    if (!intro) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }
    final repo =
        learning ??
        (MemoryLearningRepository()..preferences['onboarded'] = 'true');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
          learningRepositoryProvider.overrideWith((ref) async => repo),
        ],
        child: const RepaintBoundary(
          key: ValueKey('arrival-preview'),
          child: WordlyApp(),
        ),
      ),
    );
    await tester.runAsync(() async {
      for (final asset in ArrivalStage.assets) {
        await precacheImage(asset, tester.element(find.byType(WordlyApp)));
      }
      await precacheImage(
        const AssetImage('assets/images/splash_logo.png'),
        tester.element(find.byType(WordlyApp)),
      );
    });
    await tester.pump();
    if (!intro) await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(WordlyApp)));
  }

  Future<void> finishAction(WidgetTester tester) async {
    for (var i = 0; i < 30; i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
      if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
    }
    await tester.pumpAndSettle();
  }

  Future<void> submit(
    WidgetTester tester,
    String email,
    String password,
  ) async {
    await tester.enterText(find.byKey(const ValueKey('login-email')), email);
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      password,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await finishAction(tester);
  }

  testWidgets(
    'Guest skips onboarding and opens home without creating an account',
    (tester) async {
      final store = MemoryAuthStore();
      final auth = LocalAuthRepository(store, iterations: 1000);
      final learning = MemoryLearningRepository();
      final container = await mount(tester, auth, learning: learning);
      final router = container.read(routerProvider);
      router.go('/word/a1-000');
      await tester.pumpAndSettle();
      final button = find.byKey(const ValueKey('login-guest'));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('login-screen')), findsNothing);
      expect(router.routeInformationProvider.value.uri.path, '/');
      final session = container.read(authControllerProvider).asData!.value;
      expect(session.isGuest, isTrue);
      expect(session.authenticated, isFalse);
      expect(await auth.accountEmail(), isNull);
      expect(await auth.hasActiveSession(), isFalse);
      expect(learning.preferences['onboarded'], isNot('true'));

      await container.read(authControllerProvider.notifier).signOut();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'Deep links stay protected; a verified password unlocks their original target',
    (tester) async {
      final auth = LocalAuthRepository(MemoryAuthStore(), iterations: 1000);
      await tester.runAsync(
        () => auth.createAccount('learner@wordly.test', 'Moonlight42!'),
      );
      final container = await mount(tester, auth);
      final router = container.read(routerProvider);
      router.go('/word/a1-000');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
      expect(find.text('elma'), findsNothing);
      await submit(tester, 'learner@wordly.test', 'incorrect');
      expect(
        container.read(authControllerProvider).asData!.value.authenticated,
        isFalse,
      );
      expect(
        find.text('Bilgilerin eşleşmedi. Tekrar kontrol et.'),
        findsOneWidget,
      );
      await submit(tester, 'learner@wordly.test', 'Moonlight42!');
      expect(find.byKey(const ValueKey('login-screen')), findsNothing);
      expect(find.text('elma'), findsOneWidget);
      expect(container.read(routerProvider), same(router));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'Registration requires saving recovery code; logout protects all routes and retains progress',
    (tester) async {
      final learning = MemoryLearningRepository()
        ..preferences['onboarded'] = 'true';
      learning.completed['a1-000'] = '2026-10-16';
      final auth = LocalAuthRepository(MemoryAuthStore(), iterations: 1000);
      final container = await mount(tester, auth, learning: learning);
      await tester.ensureVisible(find.text('Yeni misin? Hesap oluştur'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yeni misin? Hesap oluştur'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('login-email')),
        'learner@wordly.test',
      );
      await tester.enterText(
        find.byKey(const ValueKey('login-password')),
        'Moonlight42!',
      );
      await tester.enterText(
        find.byKey(const ValueKey('login-confirmation')),
        'Moonlight42!',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('login-submit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('login-submit')));
      await finishAction(tester);
      expect(find.byKey(const ValueKey('recovery-code')), findsOneWidget);
      expect(
        container.read(authControllerProvider).asData!.value.authenticated,
        isFalse,
      );
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('recovery-continue')),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('recovery-continue')));
      await tester.pumpAndSettle();
      expect(
        container.read(authControllerProvider).asData!.value.authenticated,
        isTrue,
      );
      expect(learning.completed, contains('a1-000'));
      container.read(routerProvider).go('/settings');
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settings-sign-out')),
        300,
      );
      await tester.tap(find.byKey(const ValueKey('settings-sign-out')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
      for (final route in ['/practice', '/settings', '/words']) {
        container.read(routerProvider).go(route);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
      }
      expect(learning.completed, contains('a1-000'));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('Restart restores login on home until an explicit sign-out', (
    tester,
  ) async {
    final store = MemoryAuthStore();
    final auth = LocalAuthRepository(store, iterations: 1000);
    await tester.runAsync(
      () => auth.createAccount('learner@wordly.test', 'Moonlight42!'),
    );
    await mount(tester, auth);
    await submit(tester, 'learner@wordly.test', 'Moonlight42!');
    expect(find.byKey(const ValueKey('login-screen')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    final container = await mount(
      tester,
      LocalAuthRepository(store, iterations: 1000),
    );
    expect(find.byKey(const ValueKey('login-screen')), findsNothing);
    expect(find.text('GÜNÜN KELİMESİ'), findsOneWidget);
    await container.read(authControllerProvider.notifier).signOut();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await mount(tester, LocalAuthRepository(store, iterations: 1000));
    expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'Login and recovery forms fit small screens, large text, and keyboard insets',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await mount(
        tester,
        LocalAuthRepository(MemoryAuthStore(), iterations: 1000),
      );
      await tester.ensureVisible(find.text('Şifremi unuttum'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Şifremi unuttum'));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await tester.ensureVisible(find.byKey(const ValueKey('login-recovery')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('login-recovery')),
        'CODE',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('login-submit')));
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('login-submit')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('Export running, capture, lift, and login arrival', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    await mount(
      tester,
      LocalAuthRepository(MemoryAuthStore(), iterations: 1000),
      intro: true,
    );
    await tester.runAsync(
      () async => Directory('build/arrival-frames').create(recursive: true),
    );
    for (var i = 0; i < 92; i++) {
      await tester.pump(const Duration(milliseconds: 70));
      await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('arrival-preview')),
        );
        final image = await boundary.toImage(pixelRatio: 1.5);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          'build/arrival-frames/frame-${i.toString().padLeft(3, '0')}.png',
        ).writeAsBytes(bytes!.buffer.asUint8List());
        if (i == 90) {
          await File(
            'build/wordly-login-preview.png',
          ).writeAsBytes(bytes.buffer.asUint8List());
        }
        image.dispose();
      });
    }
    expect(find.byKey(const ValueKey('wordly-splash')), findsNothing);
    expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
    expect(find.text('GÜNÜN KELİMESİ'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
