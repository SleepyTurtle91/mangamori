class Bookmark {
  final String id;
  final String readingItemId;
  final String chapterTitle;
  final double scrollPosition;
  final String? note;
  final DateTime createdAt;

  const Bookmark({
    required this.id,
    required this.readingItemId,
    required this.chapterTitle,
    required this.scrollPosition,
    this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'reading_item_id': readingItemId,
        'chapter_title': chapterTitle,
        'scroll_position': scrollPosition,
        'note': note,
        'created_at': createdAt.toIso8601String(),
      };

  factory Bookmark.fromMap(Map<String, dynamic> map) {
    return Bookmark(
      id: map['id'] as String,
      readingItemId: map['reading_item_id'] as String,
      chapterTitle: map['chapter_title'] as String,
      scrollPosition: (map['scroll_position'] as num).toDouble(),
      note: map['note'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
