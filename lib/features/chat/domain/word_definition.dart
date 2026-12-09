class WordExample {
  const WordExample(this.english, this.turkish);
  final String english, turkish;
  Map<String, dynamic> toJson() => {'english': english, 'turkish': turkish};
}

class WordDefinition {
  const WordDefinition({
    required this.word,
    required this.pronunciation,
    required this.partOfSpeech,
    required this.meaning,
    required this.examples,
  });
  final String word, pronunciation, partOfSpeech, meaning;
  final List<WordExample> examples;

  factory WordDefinition.fromJson(Map<String, dynamic> json) {
    String field(Map<String, dynamic> map, String key, int limit) {
      final value = map[key];
      if (value is! String || value.trim().isEmpty || value.length > limit) {
        throw const FormatException('Invalid word definition');
      }
      return value.trim();
    }

    final examples = json['examples'];
    if (examples is! List || examples.length != 2) {
      throw const FormatException('Two examples required');
    }
    return WordDefinition(
      word: field(json, 'word', 80),
      pronunciation: field(json, 'pronunciation', 160),
      partOfSpeech: field(json, 'partOfSpeech', 40),
      meaning: field(json, 'meaning', 300),
      examples: examples
          .map((value) {
            if (value is! Map<String, dynamic>) throw const FormatException();
            return WordExample(
              field(value, 'english', 500),
              field(value, 'turkish', 500),
            );
          })
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'word': word,
    'pronunciation': pronunciation,
    'partOfSpeech': partOfSpeech,
    'meaning': meaning,
    'examples': examples.map((e) => e.toJson()).toList(),
  };

  String get plainText =>
      '$word ($partOfSpeech) $pronunciation\n$meaning\n${examples.map((e) => '${e.english}\n${e.turkish}').join('\n')}';
}
