import 'auth_fixtures.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:wordly/app/app.dart';
import 'package:wordly/core/errors/app_exception.dart';
import 'package:wordly/features/learning/presentation/learning_controller.dart';
import 'package:wordly/features/words/presentation/providers/word_catalog_providers.dart';
import 'package:wordly/features/words/data/json_word_repository.dart';
import 'package:wordly/features/words/domain/word.dart';
import 'package:wordly/features/words/domain/word_repository.dart';
import 'widget_test.dart' show MemoryLearningRepository, FixtureWordRepository;

class JsonBundle extends CachingAssetBundle {
  JsonBundle(this.content);
  final String content;
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList(utf8.encode(content)));
}

class RecoveringWordRepository implements WordRepository {
  int attempts = 0;
  @override
  Future<List<Word>> loadWords() async {
    attempts++;
    if (attempts == 1) {
      throw const AppException('Invalid vocabulary file');
    }
    return FixtureWordRepository().loadWords();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('tr'));
  final imported = <String, dynamic>{
    'id': 1,
    'word': 'morning',
    'meaning': 'sabah',
    'pronunciation': '/mˈɔɹnɪŋ/',
    'example': 'I walk in the morning.',
    'exampleTranslation': 'Sabah yürürüm.',
    'level': 'A1',
  };
  test('Import schema maps aliases, numeric IDs and missing categories', () {
    final word = Word.fromJson(imported);
    expect(word.id, '1');
    expect(word.english, 'morning');
    expect(word.turkish, 'sabah');
    expect(word.translation, 'Sabah yürürüm.');
    expect(word.category, 'General');
    expect(Word.fromJson(word.toJson()).toJson(), word.toJson());
    final empty = Word.fromJson({
      ...imported,
      'example': '',
      'exampleTranslation': '',
      'pronunciation': null,
    });
    expect(empty.example, isEmpty);
    expect(empty.translation, isEmpty);
    expect(empty.pronunciation, isEmpty);
  });
  test('Production import loads every entry across all five levels', () async {
    final data = File('assets/data/words.json').readAsStringSync();
    final raw = jsonDecode(data) as List;
    final words = await JsonWordRepository(JsonBundle(data)).loadWords();
    expect(words.length, raw.length);
    expect(words.map((w) => w.id).toSet().length, raw.length);
    expect(words.map((w) => w.level).toSet(), {'A1', 'A2', 'B1', 'B2', 'C1'});
    expect(words.first.id, raw.first['id'].toString());
    expect(words.first.english, raw.first['english'] ?? raw.first['word']);
  });
  test('Invalid and duplicate entries report the row and field', () async {
    await expectLater(
      JsonWordRepository(
        JsonBundle(
          jsonEncode([
            {...imported, 'word': null},
          ]),
        ),
      ).loadWords(),
      throwsA(
        isA<AppException>().having(
          (e) => e.message,
          'error',
          contains('1. kelime'),
        ),
      ),
    );
    await expectLater(
      JsonWordRepository(
        JsonBundle(
          jsonEncode([
            imported,
            {...imported, 'id': '1'},
          ]),
        ),
      ).loadWords(),
      throwsA(
        isA<AppException>().having(
          (e) => e.message,
          'duplicate error',
          contains('Tekrarlanan id: 1'),
        ),
      ),
    );
    await expectLater(
      JsonWordRepository(JsonBundle('{}')).loadWords(),
      throwsA(isA<AppException>()),
    );
    await expectLater(
      JsonWordRepository(
        JsonBundle(
          jsonEncode([
            {...imported, 'level': 'C2'},
          ]),
        ),
      ).loadWords(),
      throwsA(isA<AppException>()),
    );
  });
  testWidgets(
    'Failed startup displays error once and explicit retry recovers',
    (tester) async {
      final repo = RecoveringWordRepository();
      final local = MemoryLearningRepository()
        ..preferences['onboarded'] = 'true';
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            signedInAuth,
            wordRepositoryProvider.overrideWithValue(repo),
            learningRepositoryProvider.overrideWith((ref) async => local),
          ],
          child: const WordlyApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Invalid vocabulary file'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.pump(const Duration(seconds: 12));
      expect(repo.attempts, 1);
      await tester.tap(find.text('Tekrar dene / Retry'));
      await tester.pumpAndSettle();
      expect(repo.attempts, 2);
      expect(find.text('GÜNÜN KELİMESİ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
