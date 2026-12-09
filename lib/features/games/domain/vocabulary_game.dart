import 'dart:math';
import '../../words/domain/word.dart';

enum VocabularyGame {
  matching(
    'Kelime Eşleştirme',
    'Word Matching',
    'Kelimeyi anlamıyla eşleştir',
    'Match each word with its meaning',
  ),
  fillBlank(
    'Boşluk Doldurma',
    'Fill in the Blank',
    'Cümledeki boşluğu doğru kelimeyle tamamla',
    'Complete the sentence with the right word',
  ),
  wordHunt(
    'Kelime Avı',
    'Word Hunt',
    'Harflerden kelime bul',
    'Find the word from its letters',
  ),
  quickWord(
    'Hızlı Kelime',
    'Quick Word',
    'Süre dolmadan doğru kelimeyi seç',
    'Choose the right word before time runs out',
  ),
  pictureWord(
    'Resimli Kelimeler',
    'Picture Words',
    'Görsele bak ve doğru kelimeyi seç',
    'Look at the picture and choose the right word',
  );

  const VocabularyGame(
    this.titleTr,
    this.titleEn,
    this.subtitleTr,
    this.subtitleEn,
  );
  final String titleTr, titleEn, subtitleTr, subtitleEn;
  String title(bool turkish) => turkish ? titleTr : titleEn;
  String subtitle(bool turkish) => turkish ? subtitleTr : subtitleEn;
}

class VocabularyQuestion {
  const VocabularyQuestion({
    required this.word,
    required this.prompt,
    required this.answer,
    required this.options,
  });
  final Word word;
  final String prompt, answer;
  final List<String> options;
}

/// Every round comes from the local catalog; each level increases the round size.
class VocabularyRound {
  VocabularyRound({
    required this.game,
    required this.level,
    required this.questions,
  });
  final VocabularyGame game;
  final int level;
  final List<VocabularyQuestion> questions;
  int get secondsPerQuestion => max(6, 22 - level);

  static const pictures = {
    'apple': '🍎',
    'banana': '🍌',
    'orange': '🍊',
    'bread': '🍞',
    'coffee': '☕',
    'water': '💧',
    'fish': '🐟',
    'cat': '🐱',
    'dog': '🐶',
    'bird': '🐦',
    'house': '🏠',
    'car': '🚗',
    'train': '🚆',
    'book': '📖',
    'chair': '🪑',
    'sun': '☀️',
    'tree': '🌳',
    'flower': '🌸',
    'bicycle': '🚲',
    'shirt': '👕',
    'phone': '📱',
    'computer': '💻',
  };

  static VocabularyRound create({
    required VocabularyGame game,
    required int level,
    required List<Word> words,
    required String learnerLevel,
    Random? random,
  }) {
    if (level < 1 || level > 10) throw RangeError.range(level, 1, 10);
    final rng = random ?? Random();
    // Duplicate spellings and meanings must never produce ambiguous choices.
    final meanings = <String>{};
    final spellings = <String>{};
    final unique = words.where((word) {
      if (word.english.trim().isEmpty ||
          word.turkish.trim().isEmpty ||
          spellings.contains(word.english.toLowerCase()) ||
          meanings.contains(word.turkish)) {
        return false;
      }
      spellings.add(word.english.toLowerCase());
      meanings.add(word.turkish);
      return true;
    }).toList();
    bool eligible(Word word) => switch (game) {
      VocabularyGame.fillBlank => word.example.contains(
        RegExp(
          r'\b' + RegExp.escape(word.english) + r'\b',
          caseSensitive: false,
        ),
      ),
      VocabularyGame.wordHunt => RegExp(
        r'^[a-zA-Z]{2,12}$',
      ).hasMatch(word.english),
      VocabularyGame.pictureWord => pictures.containsKey(
        word.english.toLowerCase(),
      ),
      _ => true,
    };
    final allEligible = unique.where(eligible).toList();
    final preferred = allEligible
        .where((w) => w.level == learnerLevel)
        .toList();
    final pool = (preferred.length >= 4 ? preferred : allEligible)
      ..shuffle(rng);
    final count = min(
      game == VocabularyGame.fillBlank ? 10 : 3 + level,
      pool.length,
    );
    final questions = <VocabularyQuestion>[];
    // Choice games need at least one distinct distractor.
    if (game != VocabularyGame.wordHunt && unique.length < 2) {
      return VocabularyRound(game: game, level: level, questions: const []);
    }
    for (final word in pool.take(count)) {
      final englishAnswer =
          game == VocabularyGame.fillBlank ||
          game == VocabularyGame.pictureWord ||
          game == VocabularyGame.wordHunt;
      final answer = englishAnswer ? word.english : word.turkish;
      final distractors =
          unique
              .where((w) => w.id != word.id)
              .map((w) => englishAnswer ? w.english : w.turkish)
              .where((v) => v != answer)
              .toSet()
              .toList()
            ..shuffle(rng);
      final options = [answer, ...distractors.take(3)]..shuffle(rng);
      final prompt = switch (game) {
        VocabularyGame.fillBlank => word.example.replaceAll(
          RegExp(
            r'\b' + RegExp.escape(word.english) + r'\b',
            caseSensitive: false,
          ),
          '_____',
        ),
        VocabularyGame.wordHunt => word.turkish,
        VocabularyGame.pictureWord => pictures[word.english.toLowerCase()]!,
        _ => word.english,
      };
      questions.add(
        VocabularyQuestion(
          word: word,
          prompt: prompt,
          answer: answer,
          options: options,
        ),
      );
    }
    return VocabularyRound(game: game, level: level, questions: questions);
  }
}
