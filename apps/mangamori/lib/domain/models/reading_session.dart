class ReadingSession {
  final String id;
  final String readingItemId;
  final String chapterTitle;
  final double startPosition;
  final double endPosition;
  final DateTime startedAt;
  final DateTime endedAt;

  const ReadingSession({
    required this.id,
    required this.readingItemId,
    required this.chapterTitle,
    required this.startPosition,
    required this.endPosition,
    required this.startedAt,
    required this.endedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'reading_item_id': readingItemId,
        'chapter_title': chapterTitle,
        'start_position': startPosition,
        'end_position': endPosition,
        'started_at': startedAt.toIso8601String(),
        'ended_at': endedAt.toIso8601String(),
      };

  factory ReadingSession.fromMap(Map<String, dynamic> map) {
    return ReadingSession(
      id: map['id'] as String,
      readingItemId: map['reading_item_id'] as String,
      chapterTitle: map['chapter_title'] as String,
      startPosition: (map['start_position'] as num).toDouble(),
      endPosition: (map['end_position'] as num).toDouble(),
      startedAt: DateTime.parse(map['started_at'] as String),
      endedAt: DateTime.parse(map['ended_at'] as String),
    );
  }
}
