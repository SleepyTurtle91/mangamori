import 'dart:async';
import '../../adapter/site_adapter.dart';
import '../models/engine_event.dart';
import '../models/reading_metadata.dart';

/// Abstract engine contract separating engine operations from platform UI implementation.
abstract class IMangaHaruEngine {
  /// Stream of real-time events received from the JS bridge.
  Stream<EngineEvent> get events;

  /// Currently active site adapter.
  SiteAdapter get currentAdapter;

  /// Attaches engine to target URL and resolves matching site adapter.
  Future<void> attachUrl(Uri url);

  /// Evaluates JavaScript within active web context.
  Future<dynamic> evaluateJavaScript(String script);

  /// Triggers metadata extraction using current adapter.
  Future<ReadingMetadata?> extractCurrentMetadata();

  /// Disposes background streams and listeners.
  Future<void> dispose();
}
