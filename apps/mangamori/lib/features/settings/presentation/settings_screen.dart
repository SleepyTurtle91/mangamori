import 'package:flutter/material.dart';
import '../../../domain/usecases/export_user_memory.dart';
import '../../../domain/usecases/import_user_memory.dart';

class SettingsScreen extends StatelessWidget {
  final ExportUserMemory exportUserMemory;
  final ImportUserMemory importUserMemory;

  const SettingsScreen({
    super.key,
    required this.exportUserMemory,
    required this.importUserMemory,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MangaMori Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('MangaMori Companion'),
            subtitle: Text('Version 1.0.0 • Schema V1 • Engine Protocol V1'),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'User Memory & Portability (ADR 0006)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Export Reading Memory JSON'),
            subtitle: const Text('Save point-in-time snapshot of items, sessions, and bookmarks.'),
            onTap: () async {
              try {
                final jsonStr = await exportUserMemory.execute();
                if (context.mounted) {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Backup Exported (Schema V1)'),
                      content: SingleChildScrollView(
                        child: Text(
                          jsonStr,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Export failed: $e')),
                  );
                }
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.upload),
            title: const Text('Import / Restore Reading Memory'),
            subtitle: const Text('Replace local SQLite memory with a verified JSON snapshot.'),
            onTap: () {
              final textController = TextEditingController();
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Restore Memory JSON'),
                  content: TextField(
                    controller: textController,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      hintText: 'Paste mangamori_backup.json contents here...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () async {
                        try {
                          await importUserMemory.execute(textController.text);
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Reading memory restored successfully!')),
                            );
                          }
                        } catch (e) {
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(content: Text('Import failed: $e')),
                            );
                          }
                        }
                      },
                      child: const Text('Restore'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
