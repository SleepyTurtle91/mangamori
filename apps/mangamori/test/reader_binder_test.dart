import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:mangamori/core/database/database_helper.dart';
import 'package:mangamori/data/daos/reading_item_dao.dart';
import 'package:mangamori/data/daos/reading_session_dao.dart';
import 'package:mangamori/data/daos/bookmark_dao.dart';
import 'package:mangamori/data/repositories/reading_item_repository.dart';
import 'package:mangamori/data/repositories/reading_session_repository.dart';
import 'package:mangamori/domain/models/reading_item.dart';
import 'package:mangamori/domain/usecases/save_reading_progress.dart';
import 'package:mangamori/features/reader/controllers/reader_engine_controller.dart';
import 'package:mangamori/features/reader/controllers/reading_progress_binder.dart';

void main() {
  late Database db;
  late ReadingItemRepository itemRepository;
  late ReadingSessionRepository sessionRepository;
  late SaveReadingProgress saveReadingProgress;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await DatabaseHelper.initDatabase(inMemoryPath: inMemoryDatabasePath);
    final itemDao = ReadingItemDao(db);
    final sessionDao = ReadingSessionDao(db);
    final bookmarkDao = BookmarkDao(db);

    itemRepository = ReadingItemRepository(
      itemDao: itemDao,
      bookmarkDao: bookmarkDao,
    );
    sessionRepository = ReadingSessionRepository(sessionDao);
    saveReadingProgress = SaveReadingProgress(
      itemRepository: itemRepository,
      sessionRepository: sessionRepository,
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('ReadingProgressBinder & JS Bridge Integration', () {
    test('parses JS bridge position payload and debounces save to SQLite', () async {
      final item = ReadingItem(
        id: 'item_binder_1',
        title: 'Solo Leveling',
        type: ReadingItemType.manhwa,
        sourceUrl: 'https://mangakakalot.com/chapter/solo/chapter_10',
        lastReadAt: DateTime.now(),
      );

      await itemRepository.saveItem(item);

      final engineController = ReaderEngineController();
      final binder = ReadingProgressBinder(
        engineController: engineController,
        saveReadingProgress: saveReadingProgress,
        debounceDuration: const Duration(milliseconds: 100),
      );

      binder.startBinding(item);

      // Simulate raw JS Bridge event emissions
      engineController.handleRawMessage('{"event": "CHAPTER_DETECTED", "data": {"chapter": "Chapter 10"}}');
      engineController.handleRawMessage('{"event": "POSITION_CHANGED", "data": {"position": 0.45}}');

      // Wait for debounce timer
      await Future.delayed(const Duration(milliseconds: 150));

      final updatedItem = await itemRepository.getItemById('item_binder_1');
      expect(updatedItem, isNotNull);
      expect(updatedItem!.lastReadChapter, 'Chapter 10');
      expect(updatedItem.lastReadPosition, 0.45);

      final sessions = await sessionRepository.getSessionsForItem('item_binder_1');
      expect(sessions.isNotEmpty, isTrue);
      expect(sessions.first.chapterTitle, 'Chapter 10');
      expect(sessions.first.endPosition, 0.45);

      binder.stopBinding();
      engineController.dispose();
    });
  });
}
