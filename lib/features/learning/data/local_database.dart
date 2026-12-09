import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../domain/learning_repository.dart';

class LocalDatabase implements LearningRepository {
  LocalDatabase(this.db);
  final Database db;
  static Future<LocalDatabase> open() async {
    final db = await openDatabase(
      p.join(await getDatabasesPath(), 'wordly.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
        );
        await db.execute('CREATE TABLE favorites (id TEXT PRIMARY KEY)');
        await db.execute(
          'CREATE TABLE learned (id TEXT PRIMARY KEY, date TEXT NOT NULL)',
        );
      },
    );
    return LocalDatabase(db);
  }

  @override
  Future<Map<String, String>> settings() async => {
    for (final row in await db.query('settings'))
      row['key'] as String: row['value'] as String,
  };
  @override
  Future<void> setSetting(String key, String value) async {
    await db.insert('settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<Set<String>> favorites() async =>
      (await db.query('favorites')).map((r) => r['id'] as String).toSet();
  @override
  Future<Map<String, String>> learned() async => {
    for (final row in await db.query('learned'))
      row['id'] as String: row['date'] as String,
  };
  @override
  Future<void> setFavorite(String id, bool value) async {
    if (value) {
      await db.insert('favorites', {
        'id': id,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await db.delete('favorites', where: 'id = ?', whereArgs: [id]);
    }
  }

  @override
  Future<void> markLearned(String id, String date) async {
    await db.insert('learned', {
      'id': id,
      'date': date,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }
}
