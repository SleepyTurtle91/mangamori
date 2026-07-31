import '../models/reading_item.dart';
import '../models/reading_session.dart';
import '../repositories/i_reading_item_repository.dart';
import '../repositories/i_reading_session_repository.dart';

class SaveReadingProgress {
  final IReadingItemRepository itemRepository;
  final IReadingSessionRepository sessionRepository;

  const SaveReadingProgress({
    required this.itemRepository,
    required this.sessionRepository,
  });

  Future<void> execute({
    required ReadingItem item,
    required String chapterTitle,
    required double startPosition,
    required double endPosition,
    required DateTime startedAt,
    required DateTime endedAt,
  }) async {
    final updatedItem = ReadingItem(
      id: item.id,
      title: item.title,
      type: item.type,
      sourceUrl: item.sourceUrl,
      coverUrl: item.coverUrl,
      lastReadChapter: chapterTitle,
      lastReadPosition: endPosition,
      lastReadAt: endedAt,
    );

    final session = ReadingSession(
      id: '${item.id}_${endedAt.millisecondsSinceEpoch}',
      readingItemId: item.id,
      chapterTitle: chapterTitle,
      startPosition: startPosition,
      endPosition: endPosition,
      startedAt: startedAt,
      endedAt: endedAt,
    );

    await itemRepository.saveItem(updatedItem);
    await sessionRepository.recordSession(session);
  }
}
