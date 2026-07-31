import '../../domain/models/reading_item.dart';
import '../../domain/models/bookmark.dart';
import '../../domain/repositories/i_reading_item_repository.dart';
import '../daos/reading_item_dao.dart';
import '../daos/bookmark_dao.dart';

class ReadingItemRepository implements IReadingItemRepository {
  final ReadingItemDao itemDao;
  final BookmarkDao bookmarkDao;

  const ReadingItemRepository({
    required this.itemDao,
    required this.bookmarkDao,
  });

  @override
  Future<void> saveItem(ReadingItem item) async {
    await itemDao.insertOrUpdate(item);
  }

  @override
  Future<ReadingItem?> getItemById(String id) async {
    return await itemDao.getById(id);
  }

  @override
  Future<List<ReadingItem>> getAllItems() async {
    return await itemDao.getAll();
  }

  @override
  Future<void> deleteItem(String id) async {
    await itemDao.delete(id);
  }

  @override
  Future<void> addBookmark(Bookmark bookmark) async {
    await bookmarkDao.insert(bookmark);
  }

  @override
  Future<List<Bookmark>> getBookmarks(String readingItemId) async {
    return await bookmarkDao.getByReadingItemId(readingItemId);
  }

  @override
  Future<void> removeBookmark(String bookmarkId) async {
    await bookmarkDao.delete(bookmarkId);
  }
}
