import 'package:sqflite/sqflite.dart';
import '../../domain/models/reading_session.dart';

class ReadingSessionDao {
  final Database db;

  const ReadingSessionDao(this.db);

  Future<void> insert(ReadingSession session) async {
    await db.insert(
      'reading_sessions',
      session.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ReadingSession>> getByReadingItemId(String readingItemId) async {
    final results = await db.query(
      'reading_sessions',
      where: 'reading_item_id = ?',
      whereArgs: [readingItemId],
      orderBy: 'started_at DESC',
    );
    return results.map((map) => ReadingSession.fromMap(map)).toList();
  }

  Future<List<ReadingSession>> getRecentSessions({int limit = 20}) async {
    final results = await db.query(
      'reading_sessions',
      orderBy: 'started_at DESC',
      limit: limit,
    );
    return results.map((map) => ReadingSession.fromMap(map)).toList();
  }
}
