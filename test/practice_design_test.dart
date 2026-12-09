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

  testWidgets(
    'Reference practice card speaks, favorites and advances with progress',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      tester.view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      final repo = MemoryLearningRepository()
        ..preferences['onboarded'] = 'true';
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
            key: ValueKey('practice-preview'),
            child: WordlyApp(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(WordlyApp)),
      );
      container.read(routerProvider).go('/practice?ids=a1-000,a1-001');
      await tester.pumpAndSettle();
      expect(find.text('Kelime pratiği'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('elma'), findsNothing);
      await tester.runAsync(
        () => precacheImage(
          const AssetImage('assets/images/words_flashcards.png'),
          tester.element(find.byKey(const ValueKey('practice-card'))),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('practice-preview')),
        );
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          'build/practice-design-preview.png',
        ).writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
      await tester.tap(find.byTooltip('Telaffuzu dinle'));
      await tester.pumpAndSettle();
      expect(speech.words, ['apple']);
      await tester.tap(find.byTooltip('Favori'));
      await tester.pumpAndSettle();
      expect(
        container.read(learningProvider).requireValue.favorites,
        contains('a1-000'),
      );
      await tester.tap(find.byKey(const ValueKey('practice-card')));
      await tester.pumpAndSettle();
      expect(find.text('elma'), findsOneWidget);
      await Scrollable.ensureVisible(
        tester.element(find.byKey(const ValueKey('practice-card'))),
        alignment: .5,
      );
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(const ValueKey('practice-card')),
        const Offset(150, 0),
      );
      await tester.pumpAndSettle();
      expect(repo.completed, contains('a1-000'));
      expect(find.text('friend'), findsOneWidget);
      expect(find.text('arkadaş'), findsNothing);
      expect(find.text('50%'), findsOneWidget);
      await Scrollable.ensureVisible(
        tester.element(find.byKey(const ValueKey('mark-review'))),
        alignment: .5,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mark-review')));
      await tester.pumpAndSettle();
      expect(find.text('Tur tamamlandı!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
