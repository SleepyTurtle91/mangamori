import 'package:flutter/material.dart';
import '../../../domain/models/reading_item.dart';
import '../../../domain/usecases/get_recent_readings.dart';
import '../../../domain/usecases/search_reading_items.dart';
import '../../../domain/usecases/get_reading_history.dart';
import 'widgets/continue_reading_card.dart';
import 'widgets/reading_item_tile.dart';
import 'history_screen.dart';

class LibraryScreen extends StatefulWidget {
  final GetRecentReadings getRecentReadings;
  final SearchReadingItems searchReadingItems;
  final GetReadingHistory getReadingHistory;
  final Function(ReadingItem) onSelectItem;
  final Function(String url)? onOpenUrl;

  const LibraryScreen({
    super.key,
    required this.getRecentReadings,
    required this.searchReadingItems,
    required this.getReadingHistory,
    required this.onSelectItem,
    this.onOpenUrl,
  });

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late Future<List<ReadingItem>> _recentFuture;
  late Future<List<ReadingItem>> _searchFuture;

  String _searchQuery = '';
  ReadingItemType? _selectedType;

  @override
  void initState() {
    super.initState();
    _recentFuture = widget.getRecentReadings.execute(limit: 1);
    _refreshSearch();
  }

  void _refreshSearch() {
    _searchFuture = widget.searchReadingItems.execute(
      query: _searchQuery,
      filterType: _selectedType,
    );
  }

  void _showOpenUrlDialog(BuildContext context) {
    final textController = TextEditingController(text: 'https://mangakakalot.gg');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Open Reading Memory URL'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter any reading URL. MangaHaru Engine will observe progress and store reading memory automatically.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: textController,
              decoration: const InputDecoration(
                labelText: 'Reading Web Page URL',
                hintText: 'https://mangakakalot.com/...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.link),
              ),
              keyboardType: TextInputType.url,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open Reader'),
            onPressed: () {
              final url = textController.text.trim();
              if (url.isNotEmpty) {
                Navigator.pop(ctx);
                if (widget.onOpenUrl != null) {
                  widget.onOpenUrl!(url);
                }
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MangaMori Library'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_link),
            tooltip: 'Open Reading URL',
            onPressed: () => _showOpenUrlDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Reading History',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HistoryScreen(getReadingHistory: widget.getReadingHistory),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_link),
        label: const Text('Open URL'),
        onPressed: () => _showOpenUrlDialog(context),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FutureBuilder<List<ReadingItem>>(
                    future: _recentFuture,
                    builder: (context, snapshot) {
                      final items = snapshot.data ?? [];
                      if (items.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Continue Reading',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          ContinueReadingCard(
                            item: items.first,
                            onTapResume: () => widget.onSelectItem(items.first),
                          ),
                          const SizedBox(height: 16),
                        ],
                      );
                    },
                  ),

                  // Search Bar
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Search local reading memory...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                        _refreshSearch();
                      });
                    },
                  ),
                  const SizedBox(height: 12),

                  // Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          label: const Text('All'),
                          selected: _selectedType == null,
                          onSelected: (_) => setState(() {
                            _selectedType = null;
                            _refreshSearch();
                          }),
                        ),
                        const SizedBox(width: 8),
                        ...ReadingItemType.values.map((type) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: FilterChip(
                              label: Text(type.name.toUpperCase()),
                              selected: _selectedType == type,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedType = selected ? type : null;
                                  _refreshSearch();
                                });
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Library List Stream / Future
          FutureBuilder<List<ReadingItem>>(
            future: _searchFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.collections_bookmark_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text(
                          'No reading items in memory.',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.add_link),
                          label: const Text('Open Reading URL'),
                          onPressed: () => _showOpenUrlDialog(context),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = items[index];
                    return ReadingItemTile(
                      item: item,
                      onTap: () => widget.onSelectItem(item),
                    );
                  },
                  childCount: items.length,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
