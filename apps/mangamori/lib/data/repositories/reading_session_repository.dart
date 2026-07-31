import '../../domain/models/reading_session.dart';
import '../../domain/repositories/i_reading_session_repository.dart';
import '../daos/reading_session_dao.dart';

class ReadingSessionRepository implements IReadingSessionRepository {
  final ReadingSessionDao sessionDao;

  const ReadingSessionRepository(this.sessionDao);

  @override
  Future<void> recordSession(ReadingSession session) async {
    await sessionDao.insert(session);
  }

  @override
  Future<List<ReadingSession>> getSessionsForItem(String readingItemId) async {
    return await sessionDao.getByReadingItemId(readingItemId);
  }

  @override
  Future<List<ReadingSession>> getRecentSessions({int limit = 20}) async {
    return await sessionDao.getRecentSessions(limit: limit);
  }
}
