import 'dart:math';
import '../../words/domain/word.dart';

/// A round accepts catalog words that can be built from the available tiles.
class WordHuntRound {
  WordHuntRound._(this.seed, this.answers, this.goal);
  final String seed;
  final Set<String> answers;
  final int goal;

  static WordHuntRound? create({
    required List<Word> words,
    required String learnerLevel,
    int level = 1,
    Set<String> excludedSeeds = const {},
    Random? random,
  }) {
    final rng = random ?? Random();
    final bank = words
        .map((w) => w.english.trim().toLowerCase())
        .where((word) => RegExp(r'^[a-z]{3,7}$').hasMatch(word))
        .toSet();
    if (bank.isEmpty) return null;
    var seeds = bank
        .where((w) => w.length >= 5 && !excludedSeeds.contains(w))
        .toList();
    if (seeds.isEmpty) {
      seeds = bank.where((w) => !excludedSeeds.contains(w)).toList();
    }
    if (seeds.isEmpty) seeds = bank.toList();
    seeds.shuffle(rng);
    final preferred = words
        .where((w) => w.level == learnerLevel)
        .map((w) => w.english.toLowerCase())
        .toSet();
    WordHuntRound? best;
    for (final seed in seeds) {
      final answers = bank.where((word) => canBuild(word, seed)).toSet();
      final round = WordHuntRound._(
        seed,
        Set.unmodifiable(answers),
        min(4 + (level - 1) ~/ 4, answers.length),
      );
      if (answers.length >= 4 && preferred.contains(seed)) return round;
      if (best == null ||
          (best.answers.length < 4 && answers.length > best.answers.length)) {
        best = round;
      }
    }
    return best;
  }

  static bool canBuild(String word, String letters) {
    final remaining = <String, int>{};
    for (final letter in letters.toLowerCase().split('')) {
      remaining[letter] = (remaining[letter] ?? 0) + 1;
    }
    for (final letter in word.toLowerCase().split('')) {
      if ((remaining[letter] ?? 0) == 0) return false;
      remaining[letter] = remaining[letter]! - 1;
    }
    return word.length >= 3;
  }

  bool accepts(String word) => answers.contains(word.trim().toLowerCase());
}
