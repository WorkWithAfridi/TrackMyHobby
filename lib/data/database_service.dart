import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/hobby.dart';
import '../utils/app_date.dart';

class DatabaseService {
  static const _databaseName = 'track_my_hobby.db';
  static const _databaseVersion = 1;

  Database? _db;

  Future<void> init() async {
    if (_db != null) return;

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    _db = await openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE hobbies (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE hobby_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            hobby_id INTEGER NOT NULL,
            date_key TEXT NOT NULL,
            completed INTEGER NOT NULL DEFAULT 1,
            FOREIGN KEY (hobby_id) REFERENCES hobbies(id) ON DELETE CASCADE,
            UNIQUE (hobby_id, date_key)
          )
        ''');

        await db.execute(
          'CREATE INDEX idx_hobby_logs_hobby_date ON hobby_logs(hobby_id, date_key)',
        );
      },
    );
  }

  Database get _database {
    final db = _db;
    if (db == null) {
      throw StateError('Database has not been initialized.');
    }
    return db;
  }

  Future<List<Hobby>> getHobbies() async {
    final rows = await _database.query('hobbies', orderBy: 'created_at ASC');

    return rows.map(Hobby.fromMap).toList();
  }

  Future<int> insertHobby(String name) async {
    return _database.insert('hobbies', {
      'name': name.trim(),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> deleteHobby(int hobbyId) async {
    await _database.delete('hobbies', where: 'id = ?', whereArgs: [hobbyId]);
  }

  Future<void> clearAllData() async {
    await _database.transaction((txn) async {
      await txn.delete('hobby_logs');
      await txn.delete('hobbies');
    });
  }

  Future<void> setCompletion({
    required int hobbyId,
    required DateTime date,
    required bool completed,
  }) async {
    final key = AppDate.storageKey(date);

    if (!completed) {
      await _database.delete(
        'hobby_logs',
        where: 'hobby_id = ? AND date_key = ?',
        whereArgs: [hobbyId, key],
      );
      return;
    }

    await _database.insert('hobby_logs', {
      'hobby_id': hobbyId,
      'date_key': key,
      'completed': 1,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Set<String>> getCompletionKeys(int hobbyId) async {
    final rows = await _database.query(
      'hobby_logs',
      columns: ['date_key'],
      where: 'hobby_id = ? AND completed = 1',
      whereArgs: [hobbyId],
      orderBy: 'date_key ASC',
    );

    return rows.map((row) => row['date_key'] as String).toSet();
  }
}
