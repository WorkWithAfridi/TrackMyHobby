import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/hobby.dart';
import '../utils/app_date.dart';

class DatabaseService {
  static const _databaseName = 'track_my_hobby.db';
  static const _databaseVersion = 3;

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
            description TEXT NOT NULL DEFAULT '',
            reminder_enabled INTEGER NOT NULL DEFAULT 0,
            reminder_hour INTEGER,
            reminder_minute INTEGER,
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
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE hobbies ADD COLUMN description TEXT NOT NULL DEFAULT ''",
          );
        }
        if (oldVersion < 3) {
          await db.execute(
            "ALTER TABLE hobbies ADD COLUMN reminder_enabled INTEGER NOT NULL DEFAULT 0",
          );
          await db.execute(
            "ALTER TABLE hobbies ADD COLUMN reminder_hour INTEGER",
          );
          await db.execute(
            "ALTER TABLE hobbies ADD COLUMN reminder_minute INTEGER",
          );
        }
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

  Future<int> insertHobby({
    required String name,
    String? description,
    required bool reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) async {
    return _database.insert('hobbies', {
      'name': name.trim(),
      'description': description?.trim() ?? '',
      'reminder_enabled': reminderEnabled ? 1 : 0,
      'reminder_hour': reminderEnabled ? reminderHour : null,
      'reminder_minute': reminderEnabled ? reminderMinute : null,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> deleteHobby(int hobbyId) async {
    await _database.delete('hobbies', where: 'id = ?', whereArgs: [hobbyId]);
  }

  Future<void> updateHobby({
    required int hobbyId,
    required String name,
    String? description,
    required bool reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) async {
    await _database.update(
      'hobbies',
      {
        'name': name.trim(),
        'description': description?.trim() ?? '',
        'reminder_enabled': reminderEnabled ? 1 : 0,
        'reminder_hour': reminderEnabled ? reminderHour : null,
        'reminder_minute': reminderEnabled ? reminderMinute : null,
      },
      where: 'id = ?',
      whereArgs: [hobbyId],
    );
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

  Future<Map<String, Object?>> exportSnapshot() async {
    final hobbies = await _database.query('hobbies', orderBy: 'id ASC');
    final logs = await _database.query('hobby_logs', orderBy: 'id ASC');

    return {
      'version': 2,
      'exported_at': DateTime.now().toIso8601String(),
      'hobbies': hobbies,
      'logs': logs,
    };
  }

  Future<void> importSnapshot(Map<String, dynamic> snapshot) async {
    final rawHobbies = snapshot['hobbies'];
    final rawLogs = snapshot['logs'];
    if (rawHobbies is! List || rawLogs is! List) {
      throw const FormatException(
        'Invalid backup format: expected hobbies and logs lists.',
      );
    }

    final hobbies = rawHobbies.cast<Map>().map((e) {
      return {
        'id': e['id'] as int,
        'name': e['name'] as String,
        'description': (e['description'] as String?) ?? '',
        'reminder_enabled': ((e['reminder_enabled'] as int?) ?? 0),
        'reminder_hour': e['reminder_hour'] as int?,
        'reminder_minute': e['reminder_minute'] as int?,
        'created_at': e['created_at'] as String,
      };
    }).toList();

    final logs = rawLogs.cast<Map>().map((e) {
      return {
        'id': e['id'] as int,
        'hobby_id': e['hobby_id'] as int,
        'date_key': e['date_key'] as String,
        'completed': e['completed'] as int,
      };
    }).toList();

    await _database.transaction((txn) async {
      await txn.delete('hobby_logs');
      await txn.delete('hobbies');

      for (final hobby in hobbies) {
        await txn.insert('hobbies', hobby);
      }

      for (final log in logs) {
        await txn.insert('hobby_logs', log);
      }
    });
  }
}
