import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/note.dart';

class NoteDatabaseException implements Exception {
  const NoteDatabaseException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

class NoteDatabase {
  NoteDatabase._();

  static final NoteDatabase instance = NoteDatabase._();
  static const _databaseName = 'note_app.db';
  static const _tableName = 'notes';
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    try {
      final databasePath = await getDatabasesPath();
      final path = p.join(databasePath, _databaseName);
      _database = await openDatabase(
        path,
        version: 1,
        onCreate: (database, version) async {
          await database.execute('''
            CREATE TABLE $_tableName (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT NOT NULL,
              description TEXT NOT NULL,
              created_at TEXT NOT NULL,
              updated_at TEXT
            )
          ''');
        },
      );
      return _database!;
    } catch (error) {
      throw NoteDatabaseException('Не удалось открыть базу заметок.', error);
    }
  }

  Future<List<Note>> getAllNotes() async {
    try {
      final db = await database;
      final rows = await db.query(_tableName, orderBy: 'created_at DESC');
      return rows.map(Note.fromMap).toList();
    } catch (error) {
      throw NoteDatabaseException('Не удалось загрузить заметки.', error);
    }
  }

  Future<int> insertNote(Note note) async {
    try {
      final db = await database;
      return await db.insert(
        _tableName,
        note.toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (error) {
      throw NoteDatabaseException('Не удалось сохранить заметку.', error);
    }
  }

  Future<int> updateNote(Note note) async {
    try {
      if (note.id == null) {
        throw const NoteDatabaseException('У заметки отсутствует id.');
      }
      final db = await database;
      return await db.update(
        _tableName,
        note.toMap()..remove('id'),
        where: 'id = ?',
        whereArgs: [note.id],
      );
    } catch (error) {
      if (error is NoteDatabaseException) rethrow;
      throw NoteDatabaseException('Не удалось изменить заметку.', error);
    }
  }

  Future<int> deleteNote(int id) async {
    try {
      final db = await database;
      return await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
    } catch (error) {
      throw NoteDatabaseException('Не удалось удалить заметку.', error);
    }
  }
}
