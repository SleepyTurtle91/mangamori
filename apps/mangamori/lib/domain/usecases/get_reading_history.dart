import '../models/reading_session.dart';
import '../repositories/i_reading_session_repository.dart';

class GetReadingHistory {
  final IReadingSessionRepository repository;

  const GetReadingHistory(this.repository);

  Future<List<ReadingSession>> execute({int limit = 50}) async {
    return await repository.getRecentSessions(limit: limit);
  }
}
