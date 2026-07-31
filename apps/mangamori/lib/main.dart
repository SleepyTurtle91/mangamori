import 'package:flutter/material.dart';
import 'package:mangaharu_engine/mangaharu_engine.dart';
import 'core/database/database_helper.dart';
import 'data/daos/reading_item_dao.dart';
import 'data/daos/reading_session_dao.dart';
import 'data/daos/bookmark_dao.dart';
import 'data/repositories/reading_item_repository.dart';
import 'data/repositories/reading_session_repository.dart';
import 'domain/models/reading_item.dart';
import 'domain/usecases/get_recent_readings.dart';
import 'domain/usecases/get_reading_history.dart';
import 'domain/usecases/search_reading_items.dart';
import 'domain/usecases/export_user_memory.dart';
import 'domain/usecases/import_user_memory.dart';
import 'domain/usecases/save_reading_progress.dart';
import 'features/library/presentation/library_screen.dart';
import 'features/reader/presentation/reader_screen.dart';
import 'features/reader/controllers/reader_engine_controller.dart';
import 'features/reader/controllers/reading_progress_binder.dart';
import 'features/settings/presentation/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await DatabaseHelper.initDatabase();

  final itemDao = ReadingItemDao(db);
  final sessionDao = ReadingSessionDao(db);
  final bookmarkDao = BookmarkDao(db);

  final itemRepository = ReadingItemRepository(itemDao: itemDao, bookmarkDao: bookmarkDao);
  final sessionRepository = ReadingSessionRepository(sessionDao);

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

  runApp(MangaMoriApp(
    getRecentReadings: getRecentReadings,
    searchReadingItems: searchReadingItems,
    getReadingHistory: getReadingHistory,
    exportUserMemory: exportUserMemory,
    importUserMemory: importUserMemory,
    saveReadingProgress: saveReadingProgress,
    itemRepository: itemRepository,
    sessionRepository: sessionRepository,
  ));
}

class MangaMoriApp extends StatefulWidget {
  final GetRecentReadings getRecentReadings;
  final SearchReadingItems searchReadingItems;
  final GetReadingHistory getReadingHistory;
  final ExportUserMemory exportUserMemory;
  final ImportUserMemory importUserMemory;
  final SaveReadingProgress saveReadingProgress;
  final ReadingItemRepository itemRepository;
  final ReadingSessionRepository sessionRepository;

  const MangaMoriApp({
    super.key,
    required this.getRecentReadings,
    required this.searchReadingItems,
    required this.getReadingHistory,
    required this.exportUserMemory,
    required this.importUserMemory,
    required this.saveReadingProgress,
    required this.itemRepository,
    required this.sessionRepository,
  });

  @override
  State<MangaMoriApp> createState() => _MangaMoriAppState();
}

class _MangaMoriAppState extends State<MangaMoriApp> {
  int _currentIndex = 0;
  ReadingItem? _activeItem;

  ReaderEngineController? _engineController;
  ReadingProgressBinder? _progressBinder;

  void _openReader(ReadingItem item) {
    _engineController?.dispose();
    _progressBinder?.stopBinding();

    final controller = ReaderEngineController();
    final binder = ReadingProgressBinder(
      engineController: controller,
      saveReadingProgress: widget.saveReadingProgress,
    );

    setState(() {
      _activeItem = item;
      _engineController = controller;
      _progressBinder = binder;
      _currentIndex = 1;
    });
  }

  void _openUrl(String rawUrl) {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null || !uri.hasScheme) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid URL format. Please include http:// or https://')),
        );
      }
      return;
    }

    final adapter = AdapterRegistry().resolve(uri);
    final titleName = adapter.name != 'Generic Web Companion' ? adapter.name : uri.host;

    final draftItem = ReadingItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'Reading $titleName',
      type: ReadingItemType.manga,
      sourceUrl: rawUrl,
      lastReadChapter: 'Chapter 1',
      lastReadAt: DateTime.now(),
    );

    _openReader(draftItem);
  }

  @override
  void dispose() {
    _engineController?.dispose();
    _progressBinder?.stopBinding();
    super.dispose();
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return LibraryScreen(
          getRecentReadings: widget.getRecentReadings,
          searchReadingItems: widget.searchReadingItems,
          getReadingHistory: widget.getReadingHistory,
          onSelectItem: _openReader,
          onOpenUrl: _openUrl,
        );
      case 1:
        final ReadingItem demoItem = _activeItem ??
            ReadingItem(
              id: 'demo_1',
              title: 'Mangakakalot Reader',
              type: ReadingItemType.manga,
              sourceUrl: 'https://mangakakalot.gg',
              lastReadChapter: 'Chapter 1',
              lastReadAt: DateTime.now(),
            );
        final controller = _engineController ?? ReaderEngineController();
        final binder = _progressBinder ??
            ReadingProgressBinder(
              engineController: controller,
              saveReadingProgress: widget.saveReadingProgress,
            );
        return ReaderScreen(
          item: demoItem,
          engineController: controller,
          progressBinder: binder,
        );
      case 2:
        return SettingsScreen(
          exportUserMemory: widget.exportUserMemory,
          importUserMemory: widget.importUserMemory,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MangaMori',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
          brightness: Brightness.dark,
        ),
      ),
      home: Scaffold(
        body: _buildBody(),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.collections_bookmark_outlined),
              selectedIcon: Icon(Icons.collections_bookmark),
              label: 'Library',
            ),
            NavigationDestination(
              icon: Icon(Icons.chrome_reader_mode_outlined),
              selectedIcon: Icon(Icons.chrome_reader_mode),
              label: 'Reader',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
