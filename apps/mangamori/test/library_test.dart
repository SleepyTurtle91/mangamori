import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:mangamori/core/database/database_helper.dart';
import 'package:mangamori/data/daos/reading_item_dao.dart';
import 'package:mangamori/data/daos/reading_session_dao.dart';
import 'package:mangamori/data/daos/bookmark_dao.dart';
import 'package:mangamori/data/repositories/reading_item_repository.dart';
import 'package:mangamori/data/repositories/reading_session_repository.dart';
import 'package:mangamori/domain/models/reading_item.dart';
import 'package:mangamori/domain/usecases/get_recent_readings.dart';
import 'package:mangamori/domain/usecases/get_reading_history.dart';
import 'package:mangamori/domain/usecases/search_reading_items.dart';
import 'package:mangamori/features/library/presentation/library_screen.dart';

void main() {
  late Database db;
  late ReadingItemRepository itemRepository;
  late ReadingSessionRepository sessionRepository;
  late GetRecentReadings getRecentReadings;
  late SearchReadingItems searchReadingItems;
  late GetReadingHistory getReadingHistory;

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

    getRecentReadings = GetRecentReadings(itemRepository);
    searchReadingItems = SearchReadingItems(itemRepository);
    getReadingHistory = GetReadingHistory(sessionRepository);
  });

  tearDown(() async {
    await db.close();
  });

  group('Phase 3 Domain Use Cases', () {
    test('filters library items by title and type', () async {
      await itemRepository.saveItem(ReadingItem(
        id: '1',
        title: 'Solo Leveling',
        type: ReadingItemType.manhwa,
        sourceUrl: 'https://example.com/solo',
        lastReadAt: DateTime.now(),
      ));

      await itemRepository.saveItem(ReadingItem(
        id: '2',
        title: 'Lord of the Mysteries',
        type: ReadingItemType.novel,
        sourceUrl: 'https://example.com/lotm',
        lastReadAt: DateTime.now(),
      ));

      final manhwaItems = await searchReadingItems.execute(filterType: ReadingItemType.manhwa);
      expect(manhwaItems.length, 1);
      expect(manhwaItems.first.title, 'Solo Leveling');

      final searched = await searchReadingItems.execute(query: 'mysteries');
      expect(searched.length, 1);
      expect(searched.first.title, 'Lord of the Mysteries');
    });

    testWidgets('renders LibraryScreen with widgets cleanly', (WidgetTester tester) async {
      await tester.runAsync(() async {
        await itemRepository.saveItem(ReadingItem(
          id: '1',
          title: 'Solo Leveling',
          type: ReadingItemType.manhwa,
          sourceUrl: 'https://example.com/solo',
          lastReadChapter: 'Chapter 10',
          lastReadPosition: 0.5,
          lastReadAt: DateTime.now(),
        ));
      });

      await tester.pumpWidget(MaterialApp(
        home: LibraryScreen(
          getRecentReadings: getRecentReadings,
          searchReadingItems: searchReadingItems,
          getReadingHistory: getReadingHistory,
          onSelectItem: (_) {},
        ),
      ));

      await tester.runAsync(() async {
        await Future.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();

      expect(find.text('MangaMori Library'), findsOneWidget);
    });
  });
}
