import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:mangamori/core/database/database_helper.dart';
import 'package:mangamori/data/daos/reading_item_dao.dart';
import 'package:mangamori/data/daos/bookmark_dao.dart';
import 'package:mangamori/data/repositories/reading_item_repository.dart';
import 'package:mangamori/domain/models/reading_item.dart';
import 'package:mangamori/domain/usecases/import_user_memory.dart';
import 'package:mangamori/features/reader/controllers/reader_engine_controller.dart';
import 'package:mangaharu_engine/mangaharu_engine.dart';

void main() {
  late Database db;
  late ReadingItemRepository itemRepository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await DatabaseHelper.initDatabase(inMemoryPath: inMemoryDatabasePath);
    final itemDao = ReadingItemDao(db);
    final bookmarkDao = BookmarkDao(db);
    itemRepository = ReadingItemRepository(itemDao: itemDao, bookmarkDao: bookmarkDao);
  });

  tearDown(() async {
    await db.close();
  });

  group('Phase 5 Hardening & Error Isolation (ADR 0007)', () {
    test('ReaderEngineController safely handles malformed JS payload without crash', () async {
      final controller = ReaderEngineController();
      final events = <EngineEvent>[];
      final subscription = controller.eventStream.listen(events.add);

      // Pass corrupted non-JSON message
      controller.handleRawMessage('{{malformed_js_payload');

      await Future.delayed(const Duration(milliseconds: 50));
      expect(events.length, 1);
      expect(events.first.type, EngineEventType.error);

      await subscription.cancel();
      controller.dispose();
    });

    test('ImportUserMemory transaction rolls back on malformed payload without corrupting existing DB data', () async {
      final item = ReadingItem(
        id: 'stable_1',
        title: 'Original Stable Item',
        type: ReadingItemType.manga,
        sourceUrl: 'https://example.com/stable',
        lastReadAt: DateTime.now(),
      );
      await itemRepository.saveItem(item);

      final importUseCase = ImportUserMemory(db: db);

      // Attempt importing invalid schema version
      const corruptJson = '{"schemaVersion": 999, "data": {}}';
      expect(() async => await importUseCase.execute(corruptJson), throwsFormatException);

      // Assert original database item remains completely untouched
      final retrieved = await itemRepository.getItemById('stable_1');
      expect(retrieved, isNotNull);
      expect(retrieved!.title, 'Original Stable Item');
    });

    test('AdapterRegistry falls back to GenericSiteAdapter for unknown domain', () {
      final registry = AdapterRegistry();
      final adapter = registry.resolve(Uri.parse('https://unknown-reading-site.org/novel/1'));
      expect(adapter, isA<GenericSiteAdapter>());
      expect(adapter.id, 'generic_web');
    });

    test('ReaderEngineController respects manual AdapterOverrideMode (ADR 0008)', () {
      final controller = ReaderEngineController();
      final uri = Uri.parse('https://mangakakalot.com/chapter/1');

      // Auto mode resolves MangakakalotAdapterV1
      final autoAdapter = controller.onUrlLoaded(uri);
      expect(autoAdapter, isA<MangakakalotAdapterV1>());

      // Manual override to Generic
      controller.setOverrideMode(AdapterOverrideMode.generic);
      final genericAdapter = controller.onUrlLoaded(uri);
      expect(genericAdapter, isA<GenericSiteAdapter>());

      // Manual override to Disabled
      controller.setOverrideMode(AdapterOverrideMode.disabled);
      final disabledAdapter = controller.onUrlLoaded(uri);
      expect(disabledAdapter, isA<GenericSiteAdapter>()); // Fallback safety

      controller.dispose();
    });
  });
}
