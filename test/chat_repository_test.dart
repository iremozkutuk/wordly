import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wordly/features/chat/data/sqlite_chat_repository.dart';
import 'package:wordly/features/chat/domain/chat_message.dart';
import 'package:wordly/features/chat/domain/chat_conversation.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test(
    'SQLite preserves Unicode, interrupted turns and account isolation across reopening',
    () async {
      final directory = await Directory.systemTemp.createTemp('wordly-chat-');
      final path = '${directory.path}/chat.db';
      var repository = await SqliteChatRepository.open(
        factory: databaseFactoryFfi,
        path: path,
      );
      try {
        final old = ChatConversation(
          id: 'old',
          updatedAt: DateTime(2026, 10, 21, 10),
          messages: [
            const ChatMessage('user', 'Çay içelim ☕'),
            ChatMessage(
              'assistant',
              'What kind of tea?',
              definition: WordDefinition(
                word: 'tea',
                pronunciation: '/tiː/',
                partOfSpeech: 'Noun',
                meaning: 'çay',
                examples: const [
                  WordExample('I drink tea.', 'Çay içerim.'),
                  WordExample('Tea is hot.', 'Çay sıcak.'),
                ],
              ),
              feedback: 'like',
              bookmarked: true,
            ),
          ],
        );
        final pending = ChatConversation(
          id: 'pending',
          updatedAt: DateTime(2026, 10, 21, 11),
          messages: [const ChatMessage('user', 'Hello')],
          pending: true,
        );
        await repository.save('a@test', old);
        await repository.save('a@test', pending);
        await repository.save(
          'b@test',
          ChatConversation(
            id: 'old',
            updatedAt: DateTime.now(),
            messages: [const ChatMessage('user', 'Private to B')],
          ),
        );
        await repository.db.close();
        repository = await SqliteChatRepository.open(
          factory: databaseFactoryFfi,
          path: path,
        );
        final history = await repository.load('a@test');
        expect(history.map((c) => c.id), ['pending', 'old']);
        expect(history.first.pending, isTrue);
        expect(history.last.messages.first.content, 'Çay içelim ☕');
        final answer = history.last.messages.last;
        expect(answer.definition!.meaning, 'çay');
        expect(answer.definition!.examples, hasLength(2));
        expect(answer.feedback, 'like');
        expect(answer.bookmarked, isTrue);
        await repository.delete('a@test', 'old');
        expect((await repository.load('a@test')).map((c) => c.id), ['pending']);
        expect(
          (await repository.load('b@test')).single.messages.first.content,
          'Private to B',
        );
        await repository.save(
          'a@test',
          ChatConversation(
            id: 'pending',
            updatedAt: DateTime.now(),
            messages: [
              const ChatMessage('user', 'Hello'),
              const ChatMessage('assistant', 'Hi!'),
            ],
          ),
        );
        await repository.db.close();
        repository = await SqliteChatRepository.open(
          factory: databaseFactoryFfi,
          path: path,
        );
        expect((await repository.load('a@test')).single.pending, isFalse);
        expect((await repository.load('a@test')).single.messages, hasLength(2));
      } finally {
        await repository.db.close();
        await directory.delete(recursive: true);
      }
    },
  );
}
