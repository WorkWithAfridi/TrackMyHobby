import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/hobby.dart';
import '../models/hobby_log_entry.dart';
import '../utils/app_date.dart';

class DatabaseService {
  static const _databaseName = 'track_my_hobby.db';
  static const _databaseVersion = 6;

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
            sort_order INTEGER NOT NULL,
            reminder_enabled INTEGER NOT NULL DEFAULT 0,
            reminder_hour INTEGER,
            reminder_minute INTEGER,
            weekly_goal INTEGER NOT NULL DEFAULT 7,
            archived INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE hobby_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            hobby_id INTEGER NOT NULL,
            date_key TEXT NOT NULL,
            completed INTEGER NOT NULL DEFAULT 1,
            note TEXT NOT NULL DEFAULT '',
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
        if (oldVersion < 4) {
          await db.execute(
            "ALTER TABLE hobbies ADD COLUMN sort_order INTEGER NOT NULL DEFAULT 0",
          );
          final rows = await db.query(
            'hobbies',
            columns: ['id'],
            orderBy: 'created_at ASC, id ASC',
          );
          for (var index = 0; index < rows.length; index++) {
            await db.update(
              'hobbies',
              {'sort_order': index},
              where: 'id = ?',
              whereArgs: [rows[index]['id']],
            );
          }
        }
        if (oldVersion < 5) {
          await db.execute(
            "ALTER TABLE hobby_logs ADD COLUMN note TEXT NOT NULL DEFAULT ''",
          );
        }
        if (oldVersion < 6) {
          await db.execute(
            'ALTER TABLE hobbies ADD COLUMN weekly_goal INTEGER NOT NULL DEFAULT 7',
          );
          await db.execute(
            'ALTER TABLE hobbies ADD COLUMN archived INTEGER NOT NULL DEFAULT 0',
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
    final rows = await _database.query(
      'hobbies',
      orderBy: 'sort_order ASC, created_at ASC, id ASC',
    );

    return rows.map(Hobby.fromMap).toList();
  }

  Future<int> insertHobby({
    required String name,
    String? description,
    required bool reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    int weeklyGoal = 7,
  }) async {
    final nextSortOrder = await _nextSortOrder();
    return _database.insert('hobbies', {
      'name': name.trim(),
      'description': description?.trim() ?? '',
      'sort_order': nextSortOrder,
      'reminder_enabled': reminderEnabled ? 1 : 0,
      'reminder_hour': reminderEnabled ? reminderHour : null,
      'reminder_minute': reminderEnabled ? reminderMinute : null,
      'weekly_goal': weeklyGoal.clamp(1, 7),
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
    int weeklyGoal = 7,
  }) async {
    await _database.update(
      'hobbies',
      {
        'name': name.trim(),
        'description': description?.trim() ?? '',
        'reminder_enabled': reminderEnabled ? 1 : 0,
        'reminder_hour': reminderEnabled ? reminderHour : null,
        'reminder_minute': reminderEnabled ? reminderMinute : null,
        'weekly_goal': weeklyGoal.clamp(1, 7),
      },
      where: 'id = ?',
      whereArgs: [hobbyId],
    );
  }

  Future<void> setArchived(int hobbyId, bool archived) async {
    await _database.update(
      'hobbies',
      {'archived': archived ? 1 : 0},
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
    String? note,
  }) async {
    final key = AppDate.storageKey(date);
    final trimmedNote = note?.trim() ?? '';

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
      'note': trimmedNote,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Set<String>> getCompletionKeys(int hobbyId) async {
    final entries = await getLogEntries(hobbyId);
    return entries.keys.toSet();
  }

  Future<Map<String, HobbyLogEntry>> getLogEntries(int hobbyId) async {
    final rows = await _database.query(
      'hobby_logs',
      where: 'hobby_id = ? AND completed = 1',
      whereArgs: [hobbyId],
      orderBy: 'date_key ASC',
    );

    final entries = <String, HobbyLogEntry>{};
    for (final row in rows) {
      final entry = HobbyLogEntry.fromMap(row);
      entries[entry.dateKey] = entry;
    }
    return entries;
  }

  Future<void> updateHobbyOrder(List<int> orderedIds) async {
    await _database.transaction((txn) async {
      for (var index = 0; index < orderedIds.length; index++) {
        await txn.update(
          'hobbies',
          {'sort_order': index},
          where: 'id = ?',
          whereArgs: [orderedIds[index]],
        );
      }
    });
  }

  Future<Map<String, Object?>> exportSnapshot() async {
    final hobbies = await _database.query(
      'hobbies',
      orderBy: 'sort_order ASC, id ASC',
    );
    final logs = await _database.query('hobby_logs', orderBy: 'id ASC');

    return {
      'version': 5,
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

    final hobbies = rawHobbies.cast<Map>().asMap().entries.map((entry) {
      final index = entry.key;
      final e = entry.value;
      return {
        'id': e['id'] as int,
        'name': e['name'] as String,
        'description': (e['description'] as String?) ?? '',
        'sort_order': (e['sort_order'] as int?) ?? index,
        'reminder_enabled': ((e['reminder_enabled'] as int?) ?? 0),
        'reminder_hour': e['reminder_hour'] as int?,
        'reminder_minute': e['reminder_minute'] as int?,
        // Older backups predate goals and pausing.
        'weekly_goal': ((e['weekly_goal'] as int?) ?? 7).clamp(1, 7),
        'archived': (e['archived'] as int?) == 1 ? 1 : 0,
        'created_at': e['created_at'] as String,
      };
    }).toList();

    final logs = rawLogs.cast<Map>().map((e) {
      return {
        'id': e['id'] as int,
        'hobby_id': e['hobby_id'] as int,
        'date_key': e['date_key'] as String,
        'completed': e['completed'] as int,
        'note': (e['note'] as String?) ?? '',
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

  Future<int> _nextSortOrder() async {
    final rows = await _database.rawQuery(
      'SELECT COALESCE(MAX(sort_order), -1) AS max_sort_order FROM hobbies',
    );
    final maxSortOrder = rows.first['max_sort_order'] as int? ?? -1;
    return maxSortOrder + 1;
  }
}
