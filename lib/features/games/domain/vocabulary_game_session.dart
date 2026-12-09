import 'dart:math';

import 'vocabulary_game.dart';

class VocabularyGameSession {
  VocabularyGameSession(this.round) {
    _prepareQuestion();
  }

  final VocabularyRound round;
  static const unlockPercent = 80;

  int _questionIndex = 0;
  int _correctCount = 0;
  int _secondsRemaining = 0;
  int _elapsedSeconds = 0;
  bool _revealed = false;
  String? _selectedAnswer;
  List<String> _letters = const [];
  final _chosenLetters = <int>[];

  int get questionIndex => _questionIndex;
  int get correctCount => _correctCount;
  int get secondsRemaining => _secondsRemaining;
  int get elapsedSeconds => _elapsedSeconds;
  bool get revealed => _revealed;
  String? get selectedAnswer => _selectedAnswer;
  int get questionCount => round.questions.length;
  int get minimumCorrectToUnlock => (questionCount * unlockPercent + 99) ~/ 100;
  bool get isComplete => questionIndex >= questionCount;
  bool get isLastQuestion => questionIndex + 1 == questionCount;
  VocabularyGame get game => round.game;
  VocabularyQuestion get question => round.questions[questionIndex];

  List<String> get letters => _letters;
  String get chosenWord => _chosenLetters.map((index) => letters[index]).join();
  bool get hasChosenLetters => _chosenLetters.isNotEmpty;
  bool get canCheckWord => _chosenLetters.length == letters.length;

  bool isLetterChosen(int index) => _chosenLetters.contains(index);

  bool matchesAnswer(String? answer) =>
      answer?.toLowerCase() == question.answer.toLowerCase();

  void answer(String? answer) {
    if (isComplete || revealed) return;
    _selectedAnswer = answer;
    _revealed = true;
    if (matchesAnswer(answer)) _correctCount++;
  }

  void tick() {
    if (isComplete || revealed) return;
    switch (game) {
      case VocabularyGame.fillBlank:
        _elapsedSeconds++;
      case VocabularyGame.quickWord:
        _secondsRemaining--;
        if (_secondsRemaining <= 0) answer(null);
      default:
        break;
    }
  }

  void chooseLetter(int index) {
    if (revealed || isLetterChosen(index)) return;
    _chosenLetters.add(index);
  }

  void eraseLetter() {
    if (revealed || !hasChosenLetters) return;
    _chosenLetters.removeLast();
  }

  void nextQuestion() {
    if (!revealed || isComplete) return;
    _questionIndex++;
    _prepareQuestion();
  }

  void _prepareQuestion() {
    _revealed = false;
    _selectedAnswer = null;
    _chosenLetters.clear();
    if (isComplete) return;
    _secondsRemaining = round.secondsPerQuestion;
    if (game == VocabularyGame.wordHunt) {
      final answer = question.answer.toUpperCase();
      final shuffled = answer.split('')..shuffle(Random());
      _letters = List.unmodifiable(
        shuffled.join() == answer
            ? [...shuffled.skip(1), shuffled.first]
            : shuffled,
      );
    }
  }
}
