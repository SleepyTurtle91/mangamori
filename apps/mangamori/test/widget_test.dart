import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:mangamori/core/database/database_helper.dart';
import 'package:mangamori/data/daos/reading_item_dao.dart';
import 'package:mangamori/data/daos/reading_session_dao.dart';
import 'package:mangamori/data/daos/bookmark_dao.dart';
import 'package:mangamori/data/repositories/reading_item_repository.dart';
import 'package:mangamori/data/repositories/reading_session_repository.dart';
import 'package:mangamori/domain/usecases/get_recent_readings.dart';
import 'package:mangamori/domain/usecases/get_reading_history.dart';
import 'package:mangamori/domain/usecases/search_reading_items.dart';
import 'package:mangamori/domain/usecases/export_user_memory.dart';
import 'package:mangamori/domain/usecases/import_user_memory.dart';
import 'package:mangamori/domain/usecases/save_reading_progress.dart';
import 'package:mangamori/main.dart';

void main() {
  late Database db;
  late ReadingItemRepository itemRepository;
  late ReadingSessionRepository sessionRepository;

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
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('MangaMoriApp launches with NavigationBar and Library screen', (WidgetTester tester) async {
    final getRecentReadings = GetRecentReadings(itemRepository);
    final searchReadingItems = SearchReadingItems(itemRepository);
    final getReadingHistory = GetReadingHistory(sessionRepository);

    final exportUserMemory = ExportUserMemory(
      itemRepository: itemRepository,
      sessionRepository: sessionRepository,
    );
    final importUserMemory = ImportUserMemory(db: db);
    final saveReadingProgress = SaveReadingProgress(
      itemRepository: itemRepository,
      sessionRepository: sessionRepository,
    );

    await tester.pumpWidget(MangaMoriApp(
      getRecentReadings: getRecentReadings,
      searchReadingItems: searchReadingItems,
      getReadingHistory: getReadingHistory,
      exportUserMemory: exportUserMemory,
      importUserMemory: importUserMemory,
      saveReadingProgress: saveReadingProgress,
      itemRepository: itemRepository,
      sessionRepository: sessionRepository,
    ));

    await tester.runAsync(() async {
      await Future.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    expect(find.text('MangaMori Library'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Reader'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
