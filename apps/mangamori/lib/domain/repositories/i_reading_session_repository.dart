import '../models/reading_session.dart';

abstract class IReadingSessionRepository {
  Future<void> recordSession(ReadingSession session);
  Future<List<ReadingSession>> getSessionsForItem(String readingItemId);
  Future<List<ReadingSession>> getRecentSessions({int limit = 20});
}
