import '../models/reading_item.dart';
import '../repositories/i_reading_item_repository.dart';

class SearchReadingItems {
  final IReadingItemRepository repository;

  const SearchReadingItems(this.repository);

  Future<List<ReadingItem>> execute({
    String query = '',
    ReadingItemType? filterType,
  }) async {
    final allItems = await repository.getAllItems();
    final cleanQuery = query.trim().toLowerCase();

    return allItems.where((item) {
      final matchesQuery = cleanQuery.isEmpty ||
          item.title.toLowerCase().contains(cleanQuery) ||
          item.sourceUrl.toLowerCase().contains(cleanQuery);
      final matchesType = filterType == null || item.type == filterType;
      return matchesQuery && matchesType;
    }).toList();
  }
}
