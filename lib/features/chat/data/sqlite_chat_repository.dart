import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../domain/chat_conversation.dart';
import '../domain/chat_repository.dart';
import 'chat_service.dart';

class SqliteChatRepository implements ChatRepository {
  SqliteChatRepository(this.db);
  final Database db;

  static Future<SqliteChatRepository> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final driver = factory ?? databaseFactory;
    final db = await driver.openDatabase(
      path ?? p.join(await driver.getDatabasesPath(), 'wordly_chat.db'),
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''CREATE TABLE conversations (
          account TEXT NOT NULL,
          id TEXT NOT NULL,
          updated_at INTEGER NOT NULL,
          messages TEXT NOT NULL,
          pending INTEGER NOT NULL DEFAULT 0,
          PRIMARY KEY (account, id)
        )''');
          await db.execute(
            'CREATE INDEX conversation_history ON conversations(account, updated_at DESC)',
          );
        },
      ),
    );
    return SqliteChatRepository(db);
  }

  @override
  Future<List<ChatConversation>> load(String account) async {
    final rows = await db.query(
      'conversations',
      where: 'account = ?',
      whereArgs: [account],
      orderBy: 'updated_at DESC, id DESC',
    );
    return rows
        .map(
          (row) => ChatConversation(
            id: row['id'] as String,
            updatedAt: DateTime.fromMicrosecondsSinceEpoch(
              row['updated_at'] as int,
            ),
            pending: row['pending'] == 1,
            messages: (jsonDecode(row['messages'] as String) as List).map((
              value,
            ) {
              final message = value as Map<String, dynamic>;
              return ChatMessage.fromJson(message);
            }).toList(),
          ),
        )
        .toList();
  }

  @override
  Future<void> save(String account, ChatConversation conversation) async {
    if (conversation.messages.isEmpty) return;
    await db.insert('conversations', {
      'account': account,
      'id': conversation.id,
      'updated_at': conversation.updatedAt.microsecondsSinceEpoch,
      'messages': jsonEncode(
        conversation.messages.map((m) => m.toJson()).toList(),
      ),
      'pending': conversation.pending ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> delete(String account, String id) async {
    await db.delete(
      'conversations',
      where: 'account = ? AND id = ?',
      whereArgs: [account, id],
    );
  }
}
