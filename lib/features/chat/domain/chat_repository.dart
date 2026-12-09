import 'chat_conversation.dart';

abstract interface class ChatRepository {
  Future<List<ChatConversation>> load(String account);
  Future<void> save(String account, ChatConversation conversation);
  Future<void> delete(String account, String id);
}
