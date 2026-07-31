import '../models/reading_item.dart';
import '../repositories/i_reading_item_repository.dart';

class GetRecentReadings {
  final IReadingItemRepository repository;

  const GetRecentReadings(this.repository);

  Future<List<ReadingItem>> execute({int limit = 10}) async {
    final allItems = await repository.getAllItems();
    return allItems.take(limit).toList();
  }
}
