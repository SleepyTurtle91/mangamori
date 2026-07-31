import 'dart:async';
import 'package:mangaharu_engine/mangaharu_engine.dart';
import '../../../domain/models/reading_item.dart';
import '../../../domain/usecases/save_reading_progress.dart';
import 'reader_engine_controller.dart';

/// Binds EngineEvent stream to SQLite persistence with configurable debouncing.
class ReadingProgressBinder {
  final ReaderEngineController engineController;
  final SaveReadingProgress saveReadingProgress;
  final Duration debounceDuration;

  StreamSubscription<EngineEvent>? _subscription;
  Timer? _debounceTimer;
  DateTime? _sessionStartedAt;

  ReadingProgressBinder({
    required this.engineController,
    required this.saveReadingProgress,
    this.debounceDuration = const Duration(milliseconds: 1500),
  });

  void startBinding(ReadingItem initialItem) {
    _sessionStartedAt = DateTime.now();
    _subscription = engineController.eventStream.listen((event) {
      if (event.type == EngineEventType.positionChanged ||
          event.type == EngineEventType.chapterDetected ||
          event.type == EngineEventType.readingEnded) {
        _scheduleSave(initialItem);
      }
    });
  }

  void _scheduleSave(ReadingItem initialItem) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounceDuration, () async {
      final now = DateTime.now();
      await saveReadingProgress.execute(
        item: initialItem,
        chapterTitle: engineController.currentChapter,
        startPosition: initialItem.lastReadPosition,
        endPosition: engineController.currentPosition,
        startedAt: _sessionStartedAt ?? now.subtract(const Duration(seconds: 5)),
        endedAt: now,
      );
    });
  }

  Future<void> flushSave(ReadingItem initialItem) async {
    _debounceTimer?.cancel();
    final now = DateTime.now();
    await saveReadingProgress.execute(
      item: initialItem,
      chapterTitle: engineController.currentChapter,
      startPosition: initialItem.lastReadPosition,
      endPosition: engineController.currentPosition,
      startedAt: _sessionStartedAt ?? now.subtract(const Duration(seconds: 5)),
      endedAt: now,
    );
  }

  void stopBinding() {
    _debounceTimer?.cancel();
    _subscription?.cancel();
  }
}
