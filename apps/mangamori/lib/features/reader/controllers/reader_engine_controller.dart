import 'dart:async';
import 'package:mangaharu_engine/mangaharu_engine.dart';

enum AdapterOverrideMode { auto, mangakakalot, generic, disabled }

/// Bridge controller linking WebView runtime events to MangaHaru Engine event stream.
class ReaderEngineController {
  final AdapterRegistry registry;
  final StreamController<EngineEvent> _eventController = StreamController<EngineEvent>.broadcast();

  SiteAdapter? _activeAdapter;
  AdapterOverrideMode _overrideMode = AdapterOverrideMode.auto;

  String _currentTitle = 'Web Reading';
  String _currentChapter = 'Chapter 1';
  double _currentPosition = 0.0;

  ReaderEngineController({AdapterRegistry? adapterRegistry})
      : registry = adapterRegistry ?? AdapterRegistry(initialAdapters: [MangakakalotAdapterV1()]);

  Stream<EngineEvent> get eventStream => _eventController.stream;
  SiteAdapter? get activeAdapter => _activeAdapter;
  AdapterOverrideMode get overrideMode => _overrideMode;
  String get currentTitle => _currentTitle;
  String get currentChapter => _currentChapter;
  double get currentPosition => _currentPosition;

  void setOverrideMode(AdapterOverrideMode mode) {
    _overrideMode = mode;
  }

  /// Call when navigating to a new URL to resolve adapter and inject observer.
  SiteAdapter onUrlLoaded(Uri url) {
    switch (_overrideMode) {
      case AdapterOverrideMode.mangakakalot:
        _activeAdapter = MangakakalotAdapterV1();
        break;
      case AdapterOverrideMode.generic:
        _activeAdapter = GenericSiteAdapter();
        break;
      case AdapterOverrideMode.disabled:
        _activeAdapter = null;
        break;
      case AdapterOverrideMode.auto:
        _activeAdapter = registry.resolve(url);
        break;
    }
    return _activeAdapter ?? GenericSiteAdapter();
  }

  /// Entry point for raw messages received from JavascriptChannel('MangaHaruBridge').
  void handleRawMessage(String rawJson) {
    if (_overrideMode == AdapterOverrideMode.disabled) return;

    try {
      final event = EngineEvent.fromJson(rawJson);

      switch (event.type) {
        case EngineEventType.titleDetected:
          final title = event.data['title'] as String?;
          if (title != null && title.isNotEmpty) _currentTitle = title;
          break;
        case EngineEventType.chapterDetected:
          final chapter = event.data['chapter'] as String?;
          if (chapter != null && chapter.isNotEmpty) _currentChapter = chapter;
          break;
        case EngineEventType.positionChanged:
          final pos = (event.data['position'] as num?)?.toDouble();
          if (pos != null) _currentPosition = pos;
          break;
        default:
          break;
      }

      _eventController.add(event);
    } catch (e) {
      _eventController.add(EngineEvent(
        type: EngineEventType.error,
        version: 1,
        timestamp: DateTime.now(),
        data: {'error': e.toString()},
      ));
    }
  }

  void dispose() {
    _eventController.close();
  }
}
