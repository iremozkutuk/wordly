import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/features/fill_blank/domain/entities/fill_blank_question.dart';
import 'package:wordly/features/fill_blank/presentation/widgets/fill_blank_view.dart';

const question = FillBlankQuestion(
  id: 'cat',
  sentence: 'I see a cat.',
  answer: 'cat',
  translation: 'Bir kedi görüyorum.',
);

void main() {
  for (final config in [
    (390.0, 844.0, 1.0, true),
    (320.0, 700.0, 2.0, false),
  ]) {
    testWidgets('Fill blank intro and Start fit $config', (tester) async {
      tester.view.physicalSize = Size(config.$1, config.$2);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = config.$3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      var starts = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              title: Text(config.$4 ? 'Boşluk Doldurma' : 'Fill in the Blank'),
            ),
            body: FillBlankView(
              questions: const [question],
              turkish: config.$4,
              onStart: () => starts++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('1/10'), findsOneWidget);
      expect(
        find.text(
          config.$4
              ? 'Cümledeki boşluğu\ndoğru kelimeyle tamamla.'
              : 'Complete the sentence\nwith the right word.',
        ),
        findsOneWidget,
      );
      final start = find.byKey(const ValueKey('start-fill-blank'));
      await tester.ensureVisible(start);
      await tester.pumpAndSettle();
      expect(start.hitTestable(), findsOneWidget);
      await tester.tap(start);
      expect(starts, 1);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Empty level explains why Start is unavailable', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FillBlankView(
            questions: const [],
            onStart: () => fail('No questions'),
          ),
        ),
      ),
    );
    expect(find.text('Bu seviyede henüz uygun cümle yok.'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('start-fill-blank')))
          .onPressed,
      isNull,
    );
  });
}
