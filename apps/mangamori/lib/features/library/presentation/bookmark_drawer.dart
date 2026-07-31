import 'package:flutter/material.dart';
import '../../../domain/models/bookmark.dart';
import '../../../domain/repositories/i_reading_item_repository.dart';

class BookmarkDrawer extends StatelessWidget {
  final String readingItemId;
  final IReadingItemRepository repository;

  const BookmarkDrawer({
    super.key,
    required this.readingItemId,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const ListTile(
              leading: Icon(Icons.bookmark),
              title: Text('Saved Bookmarks', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const Divider(),
            Expanded(
              child: FutureBuilder<List<Bookmark>>(
                future: repository.getBookmarks(readingItemId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final bookmarks = snapshot.data ?? [];
                  if (bookmarks.isEmpty) {
                    return const Center(child: Text('No bookmarks saved for this item.'));
                  }

                  return ListView.builder(
                    itemCount: bookmarks.length,
                    itemBuilder: (context, index) {
                      final bm = bookmarks[index];
                      return ListTile(
                        title: Text(bm.chapterTitle),
                        subtitle: Text(bm.note ?? 'Position: ${(bm.scrollPosition * 100).toInt()}%'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            await repository.removeBookmark(bm.id);
                            (context as Element).markNeedsBuild();
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
