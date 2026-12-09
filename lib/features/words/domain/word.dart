class Word {
  const Word({
    required this.id,
    required this.english,
    required this.turkish,
    required this.pronunciation,
    required this.example,
    required this.translation,
    required this.level,
    required this.category,
  });
  final String id,
      english,
      turkish,
      pronunciation,
      example,
      translation,
      level,
      category;
  factory Word.fromJson(Map<String, dynamic> json) {
    String field(
      String key, {
      String? alias,
      bool required = false,
      String fallback = '',
    }) {
      final value = json[key] ?? (alias == null ? null : json[alias]);
      if (value == null && !required) {
        return fallback;
      }
      if (value is! String || (required && value.trim().isEmpty)) {
        throw FormatException('"$key" alanı boş veya geçersiz.');
      }
      return value.trim();
    }

    final rawId = json['id'];
    if ((rawId is! String && rawId is! int) ||
        rawId.toString().trim().isEmpty) {
      throw const FormatException('"id" metin veya tam sayı olmalı.');
    }
    return Word(
      id: rawId.toString().trim(),
      english: field('english', alias: 'word', required: true),
      turkish: field('turkish', alias: 'meaning', required: true),
      pronunciation: field('pronunciation'),
      example: field('example'),
      translation: field('translation', alias: 'exampleTranslation'),
      level: field('level', required: true).toUpperCase(),
      category: field('category', fallback: 'General').isEmpty
          ? 'General'
          : field('category', fallback: 'General'),
    );
  }
  Map<String, String> toJson() => {
    'id': id,
    'english': english,
    'turkish': turkish,
    'pronunciation': pronunciation,
    'example': example,
    'translation': translation,
    'level': level,
    'category': category,
  };
}
