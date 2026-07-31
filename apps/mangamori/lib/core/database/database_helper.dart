import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  static DatabaseHelper? _instance;
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() {
    _instance ??= DatabaseHelper._internal();
    return _instance!;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  static Future<Database> initDatabase({String? inMemoryPath}) async {
    if (Platform.isLinux || Platform.isWindows || Platform.isMacOS || inMemoryPath != null) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final String dbPath = inMemoryPath ?? join(await getDatabasesPath(), 'mangamori.db');

    return await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE reading_items (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            type TEXT NOT NULL,
            source_url TEXT NOT NULL,
            cover_url TEXT,
            last_read_chapter TEXT,
            last_read_position REAL NOT NULL DEFAULT 0.0,
            last_read_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE reading_sessions (
            id TEXT PRIMARY KEY,
            reading_item_id TEXT NOT NULL,
            chapter_title TEXT NOT NULL,
            start_position REAL NOT NULL,
            end_position REAL NOT NULL,
            started_at TEXT NOT NULL,
            ended_at TEXT NOT NULL,
            FOREIGN KEY(reading_item_id) REFERENCES reading_items(id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE bookmarks (
            id TEXT PRIMARY KEY,
            reading_item_id TEXT NOT NULL,
            chapter_title TEXT NOT NULL,
            scroll_position REAL NOT NULL,
            note TEXT,
            created_at TEXT NOT NULL,
            FOREIGN KEY(reading_item_id) REFERENCES reading_items(id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
