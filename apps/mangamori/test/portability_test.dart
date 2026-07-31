import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:mangamori/core/database/database_helper.dart';
import 'package:mangamori/data/daos/reading_item_dao.dart';
import 'package:mangamori/data/daos/reading_session_dao.dart';
import 'package:mangamori/data/daos/bookmark_dao.dart';
import 'package:mangamori/data/repositories/reading_item_repository.dart';
import 'package:mangamori/data/repositories/reading_session_repository.dart';
import 'package:mangamori/domain/models/reading_item.dart';
import 'package:mangamori/domain/models/reading_session.dart';
import 'package:mangamori/domain/models/bookmark.dart';
import 'package:mangamori/domain/usecases/export_user_memory.dart';
import 'package:mangamori/domain/usecases/import_user_memory.dart';
import 'package:mangamori/domain/usecases/validate_backup_schema.dart';

void main() {
  late Database db;
  late ReadingItemRepository itemRepository;
  late ReadingSessionRepository sessionRepository;
  late ExportUserMemory exportUserMemory;
  late ImportUserMemory importUserMemory;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await DatabaseHelper.initDatabase(inMemoryPath: inMemoryDatabasePath);
    final itemDao = ReadingItemDao(db);
    final sessionDao = ReadingSessionDao(db);
    final bookmarkDao = BookmarkDao(db);

    itemRepository = ReadingItemRepository(itemDao: itemDao, bookmarkDao: bookmarkDao);
    sessionRepository = ReadingSessionRepository(sessionDao);

    exportUserMemory = ExportUserMemory(
      itemRepository: itemRepository,
      sessionRepository: sessionRepository,
    );
    importUserMemory = ImportUserMemory(db: db);
  });

  tearDown(() async {
    await db.close();
  });

  group('Phase 4 User Data Portability (ADR 0006)', () {
    test('ValidateBackupSchema rejects invalid version or malformed JSON', () {
      final validator = const ValidateBackupSchema();
      final invalidVersion = validator.execute('{"schemaVersion": 99, "data": {}}');
      expect(invalidVersion.isValid, isFalse);
      expect(invalidVersion.error, contains('Unsupported backup schema version'));

      final malformed = validator.execute('invalid json');
      expect(malformed.isValid, isFalse);
    });

    test('Round-trip Export and Import restores exact local reading memory', () async {
      final now = DateTime.parse('2026-08-01T02:00:00.000Z');
      final originalItem = ReadingItem(
        id: 'port_1',
        title: 'Kingdom',
        type: ReadingItemType.manga,
        sourceUrl: 'https://example.com/kingdom',
        lastReadChapter: 'Chapter 750',
        lastReadPosition: 0.82,
        lastReadAt: now,
      );

      final originalSession = ReadingSession(
        id: 'sess_1',
        readingItemId: 'port_1',
        chapterTitle: 'Chapter 750',
        startPosition: 0.1,
        endPosition: 0.82,
        startedAt: now.subtract(const Duration(minutes: 20)),
        endedAt: now,
      );

      final originalBookmark = Bookmark(
        id: 'bm_port_1',
        readingItemId: 'port_1',
        chapterTitle: 'Chapter 750',
        scrollPosition: 0.5,
        note: 'Epic battle start',
        createdAt: now,
      );

      // 1. Populate original memory
      await itemRepository.saveItem(originalItem);
      await sessionRepository.recordSession(originalSession);
      await itemRepository.addBookmark(originalBookmark);

      // 2. Export JSON backup
      final backupJson = await exportUserMemory.execute();
      expect(backupJson, contains('"schemaVersion": 1'));
      expect(backupJson, contains('"engineProtocolVersion": 1'));
      expect(backupJson, contains('Kingdom'));

      // 3. Wipe database completely
      await db.delete('bookmarks');
      await db.delete('reading_sessions');
      await db.delete('reading_items');

      final emptyItems = await itemRepository.getAllItems();
      expect(emptyItems.isEmpty, isTrue);

      // 4. Import JSON backup
      final restored = await importUserMemory.execute(backupJson);
      expect(restored, isTrue);

      // 5. Verify 100% restored memory match
      final restoredItem = await itemRepository.getItemById('port_1');
      expect(restoredItem, isNotNull);
      expect(restoredItem!.title, 'Kingdom');
      expect(restoredItem.type, ReadingItemType.manga);
      expect(restoredItem.lastReadPosition, 0.82);

      final restoredSessions = await sessionRepository.getSessionsForItem('port_1');
      expect(restoredSessions.length, 1);
      expect(restoredSessions.first.chapterTitle, 'Chapter 750');

      final restoredBookmarks = await itemRepository.getBookmarks('port_1');
      expect(restoredBookmarks.length, 1);
      expect(restoredBookmarks.first.note, 'Epic battle start');
    });
  });
}
