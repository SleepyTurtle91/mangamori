enum ReadingItemType {
  comic,
  manga,
  manhwa,
  manhua,
  novel,
  custom,
}

class ReadingItem {
  final String id;
  final String title;
  final ReadingItemType type;
  final String sourceUrl;
  final String? coverUrl;
  final String? lastReadChapter;
  final double lastReadPosition;
  final DateTime lastReadAt;

  const ReadingItem({
    required this.id,
    required this.title,
    required this.type,
    required this.sourceUrl,
    this.coverUrl,
    this.lastReadChapter,
    this.lastReadPosition = 0.0,
    required this.lastReadAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'type': type.name,
        'source_url': sourceUrl,
        'cover_url': coverUrl,
        'last_read_chapter': lastReadChapter,
        'last_read_position': lastReadPosition,
        'last_read_at': lastReadAt.toIso8601String(),
      };

  factory ReadingItem.fromMap(Map<String, dynamic> map) {
    return ReadingItem(
      id: map['id'] as String,
      title: map['title'] as String,
      type: ReadingItemType.values.firstWhere(
        (t) => t.name == map['type'],
        orElse: () => ReadingItemType.comic,
      ),
      sourceUrl: map['source_url'] as String,
      coverUrl: map['cover_url'] as String?,
      lastReadChapter: map['last_read_chapter'] as String?,
      lastReadPosition: (map['last_read_position'] as num?)?.toDouble() ?? 0.0,
      lastReadAt: DateTime.parse(map['last_read_at'] as String),
    );
  }
}
