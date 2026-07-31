import 'package:flutter/material.dart';
import '../../../../domain/models/reading_item.dart';

class ReadingItemTile extends StatelessWidget {
  final ReadingItem item;
  final VoidCallback onTap;

  const ReadingItemTile({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
        child: Icon(_getIconForType(item.type)),
      ),
      title: Text(
        item.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${item.lastReadChapter ?? "Chapter 1"} • ${(item.lastReadPosition * 100).toInt()}%',
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }

  IconData _getIconForType(ReadingItemType type) {
    switch (type) {
      case ReadingItemType.manga:
      case ReadingItemType.manhwa:
      case ReadingItemType.manhua:
      case ReadingItemType.comic:
        return Icons.auto_stories;
      case ReadingItemType.novel:
        return Icons.book;
      case ReadingItemType.custom:
        return Icons.bookmark;
    }
  }
}
