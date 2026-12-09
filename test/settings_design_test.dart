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
import 'package:wordly/core/errors/app_exception.dart';
import 'package:wordly/core/services/platform_providers.dart';
import 'package:wordly/features/learning/presentation/learning_controller.dart';
import 'package:wordly/features/words/presentation/providers/word_catalog_providers.dart';
import 'package:wordly/features/notifications/data/notification_service.dart';
import 'package:wordly/features/settings/presentation/widgets/settings_widgets.dart';
import 'widget_test.dart' show FixtureWordRepository, MemoryLearningRepository;

class _Notifications extends NotificationService {
  bool deny = false;
  final calls = <Map<String, String>>[];
  @override
  Future<void> configure(
    Map<String, String> settings, {
    bool requestPermission = false,
  }) async {
    if (deny && requestPermission) {
      throw const AppException('Permission denied');
    }
    calls.add(Map.of(settings));
  }
}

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
  for (final config in [(390.0, 1.0, 'tr'), (320.0, 2.0, 'en')]) {
    testWidgets(
      'Settings persist selections, reminder permission and time at $config',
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
          ..preferences.addAll({
            'onboarded': 'true',
            'language': config.$3,
            'notifications': 'true',
          });
        final notifications = _Notifications();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              signedInAuth,
              wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
              learningRepositoryProvider.overrideWith((ref) async => repo),
              notificationServiceProvider.overrideWithValue(notifications),
            ],
            child: const RepaintBoundary(
              key: ValueKey('settings-preview'),
              child: WordlyApp(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final container = ProviderScope.containerOf(
          tester.element(find.byType(WordlyApp)),
        );
        container.read(routerProvider).go('/settings');
        await tester.pumpAndSettle();
        expect(find.byType(SettingsHeader), findsOneWidget);
        expect(tester.takeException(), isNull);
        if (config.$1 == 390) {
          await tester.runAsync(
            () => precacheImage(
              const AssetImage('assets/images/settings_gear.png'),
              tester.element(find.byType(SettingsHeader)),
            ),
          );
          await tester.pumpAndSettle();
          await tester.runAsync(() async {
            final boundary = tester.renderObject<RenderRepaintBoundary>(
              find.byKey(const ValueKey('settings-preview')),
            );
            final image = await boundary.toImage(pixelRatio: 2);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            await File(
              'build/settings-design-preview.png',
            ).writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
        Future<void> show(Finder finder) async {
          await tester.scrollUntilVisible(
            finder,
            150,
            scrollable: find.byType(Scrollable).first,
          );
          await Scrollable.ensureVisible(tester.element(finder), alignment: .5);
          await tester.pumpAndSettle();
        }

        Future<void> select(String field, String label) async {
          final dropdown = find.descendant(
            of: find.byKey(ValueKey(field)),
            matching: find.byType(DropdownButton<String>),
          );
          await show(dropdown);
          await tester.tap(dropdown);
          await tester.pumpAndSettle();
          await tester.tap(find.text(label).last);
          await tester.pumpAndSettle();
        }

        await select('settings-level', 'B2');
        expect(repo.preferences['level'], 'B2');
        await select('settings-theme', config.$3 == 'tr' ? 'Koyu' : 'Dark');
        expect(repo.preferences['theme'], 'dark');
        await select('settings-language', 'English');
        expect(repo.preferences['language'], 'en');
        final toggle = find.byKey(const ValueKey('settings-notifications'));
        await show(toggle);
        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(repo.preferences['notifications'], 'false');
        notifications.deny = true;
        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(repo.preferences['notifications'], 'false');
        expect(find.text('Permission denied'), findsOneWidget);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        notifications.deny = false;
        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(repo.preferences['notifications'], 'true');
        final time = find.byKey(const ValueKey('settings-time'));
        await show(time);
        await tester.tap(time);
        await tester.pumpAndSettle();
        if (find.byIcon(Icons.keyboard_outlined).evaluate().isNotEmpty) {
          await tester.tap(find.byIcon(Icons.keyboard_outlined));
          await tester.pumpAndSettle();
        }
        await tester.enterText(find.byType(TextField).first, '07');
        await tester.enterText(find.byType(TextField).last, '30');
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(repo.preferences['notificationTime'], '07:30');
        expect(notifications.calls.last['notificationTime'], '07:30');
        await show(find.byType(SettingsGuideCard));
        await tester.tap(find.byType(SettingsGuideCard));
        await tester.pumpAndSettle();
        expect(find.text('Wordly at a glance'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
