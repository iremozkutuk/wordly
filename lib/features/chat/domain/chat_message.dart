import 'word_definition.dart';
export 'word_definition.dart';

class ChatMessage {
  const ChatMessage(
    this.role,
    this.content, {
    this.wordQuery,
    this.definition,
    this.feedback,
    this.bookmarked = false,
  });
  final String role, content;
  final String? wordQuery, feedback;
  final WordDefinition? definition;
  final bool bookmarked;

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    json['role'] as String,
    json['content'] as String,
    wordQuery: json['wordQuery'] as String?,
    definition: json['definition'] == null
        ? null
        : WordDefinition.fromJson(json['definition'] as Map<String, dynamic>),
    feedback: json['feedback'] as String?,
    bookmarked: json['bookmarked'] == true,
  );
  Map<String, dynamic> toJson() => {
    'role': role,
    'content': content,
    if (wordQuery != null) 'wordQuery': wordQuery,
    if (definition != null) 'definition': definition!.toJson(),
    if (feedback != null) 'feedback': feedback,
    if (bookmarked) 'bookmarked': true,
  };
}
