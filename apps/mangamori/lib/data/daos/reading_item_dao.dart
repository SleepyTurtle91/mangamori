import 'package:sqflite/sqflite.dart';
import '../../domain/models/reading_item.dart';

class ReadingItemDao {
  final Database db;

  const ReadingItemDao(this.db);

  Future<void> insertOrUpdate(ReadingItem item) async {
    await db.insert(
      'reading_items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<ReadingItem?> getById(String id) async {
    final results = await db.query(
      'reading_items',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (results.isEmpty) return null;
    return ReadingItem.fromMap(results.first);
  }

  Future<List<ReadingItem>> getAll() async {
    final results = await db.query(
      'reading_items',
      orderBy: 'last_read_at DESC',
    );
    return results.map((map) => ReadingItem.fromMap(map)).toList();
  }

  Future<void> delete(String id) async {
    await db.delete(
      'reading_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
