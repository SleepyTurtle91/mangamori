import '../models/reading_item.dart';
import '../models/bookmark.dart';

abstract class IReadingItemRepository {
  Future<void> saveItem(ReadingItem item);
  Future<ReadingItem?> getItemById(String id);
  Future<List<ReadingItem>> getAllItems();
  Future<void> deleteItem(String id);
  Future<void> addBookmark(Bookmark bookmark);
  Future<List<Bookmark>> getBookmarks(String readingItemId);
  Future<void> removeBookmark(String bookmarkId);
}
