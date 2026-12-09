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
import 'package:wordly/core/providers/current_day_provider.dart';
import 'package:wordly/features/learning/presentation/learning_controller.dart';
import 'package:wordly/features/words/presentation/providers/word_catalog_providers.dart';
import 'package:wordly/features/practice/presentation/practice_controller.dart';
import 'package:wordly/features/progress/presentation/widgets/progress_widgets.dart';
import 'package:wordly/features/words/presentation/words_screen.dart';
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

  for (final config in [(390.0, 1.0, 'tr'), (320.0, 2.0, 'en')]) {
    testWidgets('Progress uses real streak, calendar and levels at $config', (
      tester,
    ) async {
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
          'theme': 'dark',
        })
        ..completed.addAll({'a1-000': '2026-10-15', 'a1-001': '2026-10-16'})
        ..saved.add('a1-000');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            signedInAuth,
            wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
            learningRepositoryProvider.overrideWith((ref) async => repo),
            clockProvider.overrideWithValue(
              () => DateTime(2026, 10, 16, 10, 19),
            ),
          ],
          child: const RepaintBoundary(
            key: ValueKey('progress-preview'),
            child: WordlyApp(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(WordlyApp)),
      );
      final router = container.read(routerProvider);
      router.go('/progress');
      await tester.pumpAndSettle();
      expect(
        container
            .read(learningProvider)
            .requireValue
            .streak(DateTime(2026, 10, 16)),
        2,
      );
      final streak = tester.widget<Semantics>(
        find.byKey(const ValueKey('progress-streak')),
      );
      expect(streak.properties.value, '2');
      for (final day in ['2026-10-15', '2026-10-16']) {
        final marker = tester.widget<Semantics>(
          find.byKey(ValueKey('progress-day-$day')),
        );
        expect(
          marker.properties.value,
          config.$3 == 'tr' ? 'Öğrenildi' : 'Learned',
        );
      }
      expect(tester.takeException(), isNull);
      if (config.$1 == 390) {
        await tester.runAsync(
          () => precacheImage(
            const AssetImage('assets/images/progress_cards.png'),
            tester.element(find.byType(ProgressHeader)),
          ),
        );
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('progress-preview')),
          );
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            'build/progress-design-preview.png',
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

      final a1 = find.byKey(const ValueKey('progress-level-A1'));
      await show(a1);
      final level = tester.widget<ProgressLevelCard>(a1);
      expect(level.level, 'A1');
      expect(level.learned, 2);
      expect(level.total, 6);
      await tester.tap(a1);
      await tester.pumpAndSettle();
      final levelIds = container
          .read(learningProvider)
          .requireValue
          .words
          .where((w) => w.level == 'A1')
          .map((w) => w.id)
          .join(',');
      expect(container.read(practiceProvider(levelIds)).session.deck.length, 6);
      router.pop();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('progress-continue')),
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(
        tester.element(find.byKey(const ValueKey('progress-continue'))),
        alignment: .5,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('progress-continue')));
      await tester.pumpAndSettle();
      final unlearnedIds = container
          .read(learningProvider)
          .requireValue
          .words
          .where((w) => w.level == 'A1' && !repo.completed.containsKey(w.id))
          .map((w) => w.id)
          .join(',');
      expect(
        container.read(practiceProvider(unlearnedIds)).session.deck.length,
        4,
      );
      router.pop();
      await tester.pumpAndSettle();
      await show(find.byType(ProgressLibraryCard));
      await tester.tap(find.byType(ProgressLibraryCard));
      await tester.pumpAndSettle();
      expect(find.byType(WordsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
