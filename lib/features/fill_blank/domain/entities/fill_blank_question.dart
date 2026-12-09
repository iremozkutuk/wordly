class FillBlankQuestion {
  const FillBlankQuestion({
    required this.id,
    required this.sentence,
    required this.answer,
    required this.translation,
  });

  final String id;
  final String sentence;
  final String answer;
  final String translation;

  RegExp get _answerPattern =>
      RegExp(r'\b' + RegExp.escape(answer) + r'\b', caseSensitive: false);

  bool get canBlank =>
      answer.trim().isNotEmpty && sentence.contains(_answerPattern);
  String get prompt => sentence.replaceAll(_answerPattern, '_____');
}
