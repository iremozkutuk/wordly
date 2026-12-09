import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/features/learning/domain/learning_state.dart';
import 'package:wordly/features/words/data/json_word_repository.dart';
import 'package:wordly/features/words/domain/daily_word.dart';
import 'package:wordly/features/words/domain/word.dart';

class BrokenBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => throw const FormatException('bad');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final words =
      (jsonDecode(File('test/fixtures/seed_words.json').readAsStringSync())
              as List)
          .map((e) => Word.fromJson(e as Map<String, dynamic>))
          .toList();
  test(
    'Shared Dart/Swift fixtures cover leap day, DST dates, pre-epoch and levels',
    () {
      final fixtures =
          jsonDecode(
                File('test/fixtures/daily_selection.json').readAsStringSync(),
              )
              as List;
      for (final f in fixtures) {
        final day = DateTime.parse(f['date'] as String);
        final morning = const DailyWord().select(
          words,
          f['level'] as String,
          day,
        );
        final evening = const DailyWord().select(
          words.reversed.toList(),
          f['level'] as String,
          DateTime(day.year, day.month, day.day, 23, 59),
        );
        expect(morning.id, f['id']);
        expect(evening.id, morning.id);
      }
    },
  );
  test('Every level rotates and invalid levels fail explicitly', () {
    for (final level in ['A1', 'A2', 'B1', 'B2', 'C1']) {
      final count = words.where((w) => w.level == level).length;
      final cycle = List.generate(
        count,
        (i) => const DailyWord()
            .select(words, level, DateTime(2026, 10, 15 + i))
            .id,
      );
      expect(cycle.toSet().length, count);
    }
    expect(
      () => const DailyWord().select(words, 'C2', DateTime(2026)),
      throwsStateError,
    );
  });
  test(
    'Asset repository loads full catalog and reports corrupt assets',
    () async {
      final raw =
          jsonDecode(File('assets/data/words.json').readAsStringSync()) as List;
      final loaded = await JsonWordRepository(rootBundle).loadWords();
      expect(loaded.length, raw.length);
      expect(loaded.map((w) => w.id).toSet().length, loaded.length);
      expect(
        loaded.every((w) => w.english.isNotEmpty && w.turkish.isNotEmpty),
        isTrue,
      );
      await expectLater(
        JsonWordRepository(BrokenBundle()).loadWords(),
        throwsA(isA<Exception>()),
      );
    },
  );
  test(
    'Streak counts distinct days, tolerates today pending and resets gaps',
    () {
      LearningState state(Map<String, String> learned) => LearningState(
        words: words,
        settings: {},
        favorites: {},
        learned: learned,
      );
      final now = DateTime(2026, 10, 15);
      expect(state({}).streak(now), 0);
      expect(
        state({
          'a': '2026-10-14',
          'b': '2026-10-13',
          'c': '2026-10-13',
        }).streak(now),
        2,
      );
      expect(state({'a': '2026-10-15', 'b': '2026-10-13'}).streak(now), 1);
      expect(state({'a': '2026-10-12'}).streak(now), 0);
    },
  );
}
