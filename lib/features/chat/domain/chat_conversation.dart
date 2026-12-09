import 'chat_message.dart';

class ChatConversation {
  ChatConversation({
    required this.id,
    required this.updatedAt,
    required List<ChatMessage> messages,
    this.pending = false,
  }) : messages = List.unmodifiable(messages);

  final String id;
  final DateTime updatedAt;
  final List<ChatMessage> messages;
  final bool pending;

  String get title =>
      messages.first.content.replaceAll(RegExp(r'\s+'), ' ').trim();
}
