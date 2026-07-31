import 'dart:async';
import '../domain/models/engine_event.dart';

/// Tracks active reading state, scroll position depth, and duration metrics.
class ProgressTracker {
  final StreamController<EngineEvent> _eventController = StreamController<EngineEvent>.broadcast();

  double _currentPosition = 0.0;
  DateTime? _sessionStartTime;

  Stream<EngineEvent> get eventStream => _eventController.stream;
  double get currentPosition => _currentPosition;

  void startSession() {
    _sessionStartTime = DateTime.now();
  }

  int get sessionDurationSeconds {
    if (_sessionStartTime == null) return 0;
    return DateTime.now().difference(_sessionStartTime!).inSeconds;
  }

  void processEngineEvent(EngineEvent event) {
    if (event.type == EngineEventType.positionChanged) {
      final double? pos = (event.data['position'] as num?)?.toDouble();
      if (pos != null) {
        _currentPosition = pos.clamp(0.0, 1.0);
      }
    }
    _eventController.add(event);
  }

  void dispose() {
    _eventController.close();
  }
}
