import 'dart:convert';

/// Supported types of real-time events emitted from the JS bridge.
enum EngineEventType {
  pageReady,
  titleDetected,
  chapterDetected,
  positionChanged,
  readingEnded,
  error,
  unknown,
}

/// Standardized JSON event payload emitted from the embedded web engine runtime.
class EngineEvent {
  final EngineEventType type;
  final int version;
  final DateTime timestamp;
  final Map<String, dynamic> data;

  const EngineEvent({
    required this.type,
    required this.version,
    required this.timestamp,
    required this.data,
  });

  /// Factory constructor to parse raw JS bridge message strings or JSON objects.
  factory EngineEvent.fromJson(dynamic rawJson) {
    final Map<String, dynamic> map = rawJson is String
        ? jsonDecode(rawJson) as Map<String, dynamic>
        : rawJson as Map<String, dynamic>;

    final String eventName = map['event'] as String? ?? 'unknown';
    final EngineEventType eventType = _parseEventType(eventName);
    final int eventVersion = map['version'] as int? ?? 1;
    final int tsMillis = map['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch;
    final Map<String, dynamic> eventData = map['data'] is Map<String, dynamic>
        ? map['data'] as Map<String, dynamic>
        : <String, dynamic>{};

    return EngineEvent(
      type: eventType,
      version: eventVersion,
      timestamp: DateTime.fromMillisecondsSinceEpoch(tsMillis),
      data: eventData,
    );
  }

  static EngineEventType _parseEventType(String typeStr) {
    switch (typeStr.toUpperCase()) {
      case 'PAGE_READY':
        return EngineEventType.pageReady;
      case 'TITLE_DETECTED':
        return EngineEventType.titleDetected;
      case 'CHAPTER_DETECTED':
        return EngineEventType.chapterDetected;
      case 'POSITION_CHANGED':
        return EngineEventType.positionChanged;
      case 'READING_ENDED':
        return EngineEventType.readingEnded;
      case 'ERROR':
        return EngineEventType.error;
      default:
        return EngineEventType.unknown;
    }
  }

  String get _eventName {
    switch (type) {
      case EngineEventType.pageReady:
        return 'PAGE_READY';
      case EngineEventType.titleDetected:
        return 'TITLE_DETECTED';
      case EngineEventType.chapterDetected:
        return 'CHAPTER_DETECTED';
      case EngineEventType.positionChanged:
        return 'POSITION_CHANGED';
      case EngineEventType.readingEnded:
        return 'READING_ENDED';
      case EngineEventType.error:
        return 'ERROR';
      case EngineEventType.unknown:
        return 'UNKNOWN';
    }
  }

  Map<String, dynamic> toJson() => {
        'event': _eventName,
        'version': version,
        'timestamp': timestamp.millisecondsSinceEpoch,
        'data': data,
      };
}
