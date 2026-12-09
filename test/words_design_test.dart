import 'auth_fixtures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:wordly/app/app.dart';
import 'package:wordly/app/router/app_router.dart';
import 'package:wordly/features/learning/presentation/learning_controller.dart';
import 'package:wordly/features/words/presentation/providers/word_catalog_providers.dart';
import 'package:wordly/features/words/presentation/widgets/word_library_card.dart';
import 'widget_test.dart' show FixtureWordRepository, MemoryLearningRepository;

void main() {
  setUpAll(() => initializeDateFormatting('tr'));

  testWidgets('Library level, ordering and filter visibility preserve search', (
    tester,
  ) async {
    final repo = MemoryLearningRepository()..preferences['onboarded'] = 'true';
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          signedInAuth,
          wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
          learningRepositoryProvider.overrideWith((ref) async => repo),
        ],
        child: const WordlyApp(),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(WordlyApp)),
    );
    container.read(routerProvider).go('/words');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(DropdownButton<String>).first);
    await tester.tap(find.byType(DropdownButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('B2').last);
    await tester.pumpAndSettle();
    final expected =
        container
            .read(learningProvider)
            .requireValue
            .words
            .where((word) => word.level == 'B2')
            .toList()
          ..sort((a, b) => b.english.compareTo(a.english));
    await tester.tap(find.byTooltip('Sıralama'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Z’den A’ya').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byType(WordLibraryCard).first,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester
          .widget<WordLibraryCard>(find.byType(WordLibraryCard).first)
          .word
          .id,
      expected.first.id,
    );
    await tester.scrollUntilVisible(
      find.byType(TextField),
      -150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextField), 'test query');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Filtreleri göster / gizle'));
    await tester.pumpAndSettle();
    expect(find.byType(DropdownButton<String>), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'test query',
    );
    await tester.tap(find.byTooltip('Filtreleri göster / gizle'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DropdownButton<String>>(
            find.byType(DropdownButton<String>).first,
          )
          .value,
      'B2',
    );
    expect(tester.takeException(), isNull);
  });
}
