import 'package:flutter/material.dart';
import '../../../domain/usecases/get_reading_history.dart';
import '../../../domain/models/reading_session.dart';

class HistoryScreen extends StatelessWidget {
  final GetReadingHistory getReadingHistory;

  const HistoryScreen({
    super.key,
    required this.getReadingHistory,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reading Session History'),
      ),
      body: FutureBuilder<List<ReadingSession>>(
        future: getReadingHistory.execute(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final sessions = snapshot.data ?? [];
          if (sessions.isEmpty) {
            return const Center(
              child: Text('No reading session history logged yet.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sessions.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final session = sessions[index];
              final duration = session.endedAt.difference(session.startedAt).inSeconds;
              return ListTile(
                leading: const Icon(Icons.history),
                title: Text(session.chapterTitle),
                subtitle: Text('Duration: ${duration}s • Ended: ${_formatTime(session.endedAt)}'),
                trailing: Text('${(session.endPosition * 100).toInt()}%'),
              );
            },
          );
        },
      ),
    );
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, "0")}:${dt.minute.toString().padLeft(2, "0")}';
  }
}
