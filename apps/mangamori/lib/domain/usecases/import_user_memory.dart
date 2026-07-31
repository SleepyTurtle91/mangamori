import 'dart:convert';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/reading_item.dart';
import '../models/reading_session.dart';
import '../models/bookmark.dart';
import 'validate_backup_schema.dart';

class ImportUserMemory {
  final Database db;
  final ValidateBackupSchema validator;

  const ImportUserMemory({
    required this.db,
    ValidateBackupSchema? backupValidator,
  }) : validator = backupValidator ?? const ValidateBackupSchema();

  Future<bool> execute(String rawJson) async {
    final validation = validator.execute(rawJson);
    if (!validation.isValid) {
      throw FormatException(validation.error ?? 'Invalid backup schema');
    }

    final Map<String, dynamic> map = jsonDecode(rawJson) as Map<String, dynamic>;
    final data = map['data'] as Map<String, dynamic>;

    final itemsList = (data['readingItems'] as List).cast<Map<String, dynamic>>();
    final sessionsList = (data['readingSessions'] as List).cast<Map<String, dynamic>>();
    final bookmarksList = (data['bookmarks'] as List).cast<Map<String, dynamic>>();

    final items = itemsList.map((m) => ReadingItem.fromMap(m)).toList();
    final sessions = sessionsList.map((m) => ReadingSession.fromMap(m)).toList();
    final bookmarks = bookmarksList.map((m) => Bookmark.fromMap(m)).toList();

    // Transactionally replace and restore local memory
    await db.transaction((txn) async {
      await txn.delete('bookmarks');
      await txn.delete('reading_sessions');
      await txn.delete('reading_items');

      for (final item in items) {
        await txn.insert('reading_items', item.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final session in sessions) {
        await txn.insert('reading_sessions', session.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final bookmark in bookmarks) {
        await txn.insert('bookmarks', bookmark.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });

    return true;
  }
}
