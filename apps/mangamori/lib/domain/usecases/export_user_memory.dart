import 'dart:convert';
import '../repositories/i_reading_item_repository.dart';
import '../repositories/i_reading_session_repository.dart';

class ExportUserMemory {
  final IReadingItemRepository itemRepository;
  final IReadingSessionRepository sessionRepository;

  const ExportUserMemory({
    required this.itemRepository,
    required this.sessionRepository,
  });

  Future<String> execute() async {
    final items = await itemRepository.getAllItems();
    final sessions = await sessionRepository.getRecentSessions(limit: 10000);

    final List<Map<String, dynamic>> allBookmarks = [];
    for (final item in items) {
      final bms = await itemRepository.getBookmarks(item.id);
      allBookmarks.addAll(bms.map((b) => b.toMap()));
    }

    final backupPayload = {
      'schemaVersion': 1,
      'engineProtocolVersion': 1,
      'application': 'MangaMori',
      'exportedAt': DateTime.now().toIso8601String(),
      'data': {
        'readingItems': items.map((i) => i.toMap()).toList(),
        'readingSessions': sessions.map((s) => s.toMap()).toList(),
        'bookmarks': allBookmarks,
      },
    };

    return const JsonEncoder.withIndent('  ').convert(backupPayload);
  }
}
