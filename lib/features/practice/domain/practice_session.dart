import 'dart:math';
import '../../words/domain/word.dart';

enum PracticeStage { cards, summary, quiz, quizSummary }

class QuizQuestion {
  QuizQuestion({required this.word, required List<String> options})
    : options = List.unmodifiable(options);
  final Word word;
  final List<String> options;
}

class PracticeSession {
  PracticeSession({
    required List<Word> deck,
    this.stage = PracticeStage.cards,
    this.index = 0,
    List<Word> learned = const [],
    List<Word> review = const [],
    List<QuizQuestion> questions = const [],
    List<Word> correct = const [],
    List<Word> incorrect = const [],
    this.selectedAnswer,
  }) : deck = List.unmodifiable(deck),
       learned = List.unmodifiable(learned),
       review = List.unmodifiable(review),
       questions = List.unmodifiable(questions),
       correct = List.unmodifiable(correct),
       incorrect = List.unmodifiable(incorrect);

  final List<Word> deck, learned, review, correct, incorrect;
  final List<QuizQuestion> questions;
  final PracticeStage stage;
  final int index;
  final String? selectedAnswer;
  Word? get currentWord =>
      stage == PracticeStage.cards && index < deck.length ? deck[index] : null;
  QuizQuestion? get question =>
      stage == PracticeStage.quiz && index < questions.length
      ? questions[index]
      : null;
  List<Word> get pending =>
      stage == PracticeStage.quizSummary ? incorrect : review;

  PracticeSession classify(bool knowsWord) {
    final word = currentWord;
    if (word == null) {
      return this;
    }
    return PracticeSession(
      deck: deck,
      stage: index + 1 == deck.length
          ? PracticeStage.summary
          : PracticeStage.cards,
      index: index + 1,
      learned: [...learned, if (knowsWord) word],
      review: [...review, if (!knowsWord) word],
    );
  }

  PracticeSession startQuiz(List<Word> catalog, Random random) {
    if ((stage != PracticeStage.summary &&
            stage != PracticeStage.quizSummary) ||
        pending.isEmpty) {
      return this;
    }
    final quiz = pending.map((word) {
      final alternatives = catalog.where((w) => w.level == word.level).toList()
        ..shuffle(random);
      final remaining = catalog.where((w) => w.level != word.level).toList()
        ..shuffle(random);
      final options = <String>[word.turkish];
      final meanings = <String>{word.turkish.trim().toLowerCase()};
      for (final other in [...alternatives, ...remaining]) {
        if (other.id != word.id &&
            meanings.add(other.turkish.trim().toLowerCase())) {
          options.add(other.turkish);
        }
        if (options.length == 4) {
          break;
        }
      }
      if (options.length < 2) {
        throw StateError('Not enough distinct meanings');
      }
      options.shuffle(random);
      return QuizQuestion(word: word, options: options);
    }).toList();
    return PracticeSession(
      deck: deck,
      learned: learned,
      review: review,
      stage: PracticeStage.quiz,
      questions: quiz,
    );
  }

  PracticeSession answer(String answer) {
    final q = question;
    if (q == null || selectedAnswer != null || !q.options.contains(answer)) {
      return this;
    }
    final isCorrect = answer == q.word.turkish;
    return PracticeSession(
      deck: deck,
      learned: learned,
      review: review,
      stage: stage,
      index: index,
      questions: questions,
      selectedAnswer: answer,
      correct: [...correct, if (isCorrect) q.word],
      incorrect: [...incorrect, if (!isCorrect) q.word],
    );
  }

  PracticeSession nextQuestion() {
    if (question == null || selectedAnswer == null) {
      return this;
    }
    return PracticeSession(
      deck: deck,
      learned: learned,
      review: review,
      stage: index + 1 == questions.length
          ? PracticeStage.quizSummary
          : PracticeStage.quiz,
      index: index + 1,
      questions: questions,
      correct: correct,
      incorrect: incorrect,
    );
  }
}
