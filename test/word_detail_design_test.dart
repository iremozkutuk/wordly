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
import 'package:wordly/features/home/data/pronunciation_service.dart';
import 'package:wordly/features/home/presentation/home_screen.dart';
import 'package:wordly/features/learning/presentation/learning_controller.dart';
import 'package:wordly/features/words/presentation/providers/word_catalog_providers.dart';
import 'widget_test.dart' show FixtureWordRepository, MemoryLearningRepository;

class _Speech extends PronunciationService {
  final words = <String>[];
  @override
  Future<void> speak(String word) async => words.add(word);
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
      'Detail shows meaning, speaks, syncs favorites and learns at $config',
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
            'theme': 'dark',
            'language': config.$3,
          });
        final speech = _Speech();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              signedInAuth,
              wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
              learningRepositoryProvider.overrideWith((ref) async => repo),
              pronunciationServiceProvider.overrideWithValue(speech),
            ],
            child: const RepaintBoundary(
              key: ValueKey('detail-preview'),
              child: WordlyApp(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final container = ProviderScope.containerOf(
          tester.element(find.byType(WordlyApp)),
        );
        container.read(routerProvider).go('/word/a1-000');
        await tester.pumpAndSettle();
        expect(find.text('elma'), findsOneWidget);
        expect(tester.takeException(), isNull);
        if (config.$1 == 390) {
          await tester.runAsync(
            () => precacheImage(
              const AssetImage('assets/images/words_flashcards.png'),
              tester.element(find.byKey(const ValueKey('detail-speak'))),
            ),
          );
          await tester.pumpAndSettle();
          await tester.runAsync(() async {
            final boundary = tester.renderObject<RenderRepaintBoundary>(
              find.byKey(const ValueKey('detail-preview')),
            );
            final image = await boundary.toImage(pixelRatio: 2);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            await File(
              'build/word-detail-preview.png',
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

        await show(find.byKey(const ValueKey('detail-speak')));
        await tester.tap(find.byKey(const ValueKey('detail-speak')));
        await tester.pumpAndSettle();
        expect(speech.words, ['apple']);
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('detail-favorite-header')),
          -150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(const ValueKey('detail-favorite-header')));
        await tester.pumpAndSettle();
        expect(
          container.read(learningProvider).requireValue.favorites,
          contains('a1-000'),
        );
        await show(find.byKey(const ValueKey('detail-favorite')));
        await tester.tap(find.byKey(const ValueKey('detail-favorite')));
        await tester.pumpAndSettle();
        expect(
          container.read(learningProvider).requireValue.favorites,
          isNot(contains('a1-000')),
        );
        await show(find.byKey(const ValueKey('detail-learn')));
        await tester.tap(find.byKey(const ValueKey('detail-learn')));
        await tester.pumpAndSettle();
        expect(repo.completed, contains('a1-000'));
        expect(
          find.text(config.$3 == 'tr' ? 'Öğrenildi' : 'Learned'),
          findsOneWidget,
        );
        final word = container
            .read(learningProvider)
            .requireValue
            .words
            .firstWhere((w) => w.id == 'a1-000');
        await show(find.text(word.example));
        expect(find.text(word.translation), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
