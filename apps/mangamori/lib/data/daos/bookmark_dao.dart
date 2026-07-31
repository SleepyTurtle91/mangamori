import 'package:sqflite/sqflite.dart';
import '../../domain/models/bookmark.dart';

class BookmarkDao {
  final Database db;

  const BookmarkDao(this.db);

  Future<void> insert(Bookmark bookmark) async {
    await db.insert(
      'bookmarks',
      bookmark.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Bookmark>> getByReadingItemId(String readingItemId) async {
    final results = await db.query(
      'bookmarks',
      where: 'reading_item_id = ?',
      whereArgs: [readingItemId],
      orderBy: 'created_at DESC',
    );
    return results.map((map) => Bookmark.fromMap(map)).toList();
  }

  Future<void> delete(String id) async {
    await db.delete(
      'bookmarks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
