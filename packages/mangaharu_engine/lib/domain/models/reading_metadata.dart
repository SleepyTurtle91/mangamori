/// Extracted content metadata parsed from web runtime.
class ReadingMetadata {
  final String title;
  final String? chapterTitle;
  final String? chapterId;
  final String? coverUrl;
  final String sourceDomain;
  final Map<String, dynamic> extraAttributes;

  const ReadingMetadata({
    required this.title,
    this.chapterTitle,
    this.chapterId,
    this.coverUrl,
    required this.sourceDomain,
    this.extraAttributes = const {},
  });

  factory ReadingMetadata.fromJson(Map<String, dynamic> json) {
    return ReadingMetadata(
      title: json['title'] as String? ?? 'Unknown Title',
      chapterTitle: json['chapterTitle'] as String?,
      chapterId: json['chapterId'] as String?,
      coverUrl: json['coverUrl'] as String?,
      sourceDomain: json['sourceDomain'] as String? ?? '',
      extraAttributes: json['extraAttributes'] as Map<String, dynamic>? ?? const {},
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'chapterTitle': chapterTitle,
        'chapterId': chapterId,
        'coverUrl': coverUrl,
        'sourceDomain': sourceDomain,
        'extraAttributes': extraAttributes,
      };
}
