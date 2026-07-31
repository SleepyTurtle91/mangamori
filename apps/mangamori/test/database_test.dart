import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:mangamori/core/database/database_helper.dart';
import 'package:mangamori/data/daos/reading_item_dao.dart';
import 'package:mangamori/data/daos/reading_session_dao.dart';
import 'package:mangamori/data/daos/bookmark_dao.dart';
import 'package:mangamori/data/repositories/reading_item_repository.dart';
import 'package:mangamori/data/repositories/reading_session_repository.dart';
import 'package:mangamori/domain/models/reading_item.dart';
import 'package:mangamori/domain/models/bookmark.dart';
import 'package:mangamori/domain/usecases/save_reading_progress.dart';

void main() {
  late Database db;
  late ReadingItemDao itemDao;
  late ReadingSessionDao sessionDao;
  late BookmarkDao bookmarkDao;
  late ReadingItemRepository itemRepository;
  late ReadingSessionRepository sessionRepository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await DatabaseHelper.initDatabase(inMemoryPath: inMemoryDatabasePath);
    itemDao = ReadingItemDao(db);
    sessionDao = ReadingSessionDao(db);
    bookmarkDao = BookmarkDao(db);

    itemRepository = ReadingItemRepository(
      itemDao: itemDao,
      bookmarkDao: bookmarkDao,
    );
    sessionRepository = ReadingSessionRepository(sessionDao);
  });

  tearDown(() async {
    await db.close();
  });

  group('SQLite DAOs & Repositories', () {
    test('inserts and retrieves ReadingItem', () async {
      final item = ReadingItem(
        id: 'item_1',
        title: 'Solo Leveling',
        type: ReadingItemType.manhwa,
        sourceUrl: 'https://example.com/solo',
        lastReadChapter: 'Chapter 1',
        lastReadPosition: 0.5,
        lastReadAt: DateTime.now(),
      );

      await itemRepository.saveItem(item);
      final retrieved = await itemRepository.getItemById('item_1');

      expect(retrieved, isNotNull);
      expect(retrieved!.title, 'Solo Leveling');
      expect(retrieved.type, ReadingItemType.manhwa);
      expect(retrieved.lastReadPosition, 0.5);
    });

    test('adds and retrieves bookmarks', () async {
      final item = ReadingItem(
        id: 'item_1',
        title: 'Solo Leveling',
        type: ReadingItemType.manhwa,
        sourceUrl: 'https://example.com/solo',
        lastReadAt: DateTime.now(),
      );
      await itemRepository.saveItem(item);

      final bookmark = Bookmark(
        id: 'bm_1',
        readingItemId: 'item_1',
        chapterTitle: 'Chapter 10',
        scrollPosition: 0.85,
        note: 'Important event',
        createdAt: DateTime.now(),
      );

      await itemRepository.addBookmark(bookmark);
      final bookmarks = await itemRepository.getBookmarks('item_1');

      expect(bookmarks.length, 1);
      expect(bookmarks.first.chapterTitle, 'Chapter 10');
      expect(bookmarks.first.note, 'Important event');
    });

    test('SaveReadingProgress usecase updates item and records session', () async {
      final initialItem = ReadingItem(
        id: 'item_2',
        title: 'Tower of God',
        type: ReadingItemType.manhwa,
        sourceUrl: 'https://example.com/tog',
        lastReadAt: DateTime.now(),
      );
      await itemRepository.saveItem(initialItem);

      final useCase = SaveReadingProgress(
        itemRepository: itemRepository,
        sessionRepository: sessionRepository,
      );

      final startedAt = DateTime.now().subtract(const Duration(minutes: 10));
      final endedAt = DateTime.now();

      await useCase.execute(
        item: initialItem,
        chapterTitle: 'Chapter 42',
        startPosition: 0.1,
        endPosition: 0.9,
        startedAt: startedAt,
        endedAt: endedAt,
      );

      final updatedItem = await itemRepository.getItemById('item_2');
      expect(updatedItem!.lastReadChapter, 'Chapter 42');
      expect(updatedItem.lastReadPosition, 0.9);

      final sessions = await sessionRepository.getSessionsForItem('item_2');
      expect(sessions.length, 1);
      expect(sessions.first.chapterTitle, 'Chapter 42');
      expect(sessions.first.endPosition, 0.9);
    });
  });
}
