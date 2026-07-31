import '../domain/models/reading_metadata.dart';

/// Contract for site-specific engine adapters with explicit versioning rules.
abstract class SiteAdapter {
  /// Unique identifier of the site adapter (e.g. 'generic_web', 'mangakakalot').
  String get id;

  /// Display name of the site adapter.
  String get name;

  /// Adapter schema version for backward/forward compatibility.
  int get version;

  /// Evaluates whether this adapter handles the target URI.
  bool supports(Uri url);

  /// Extracts reading metadata from parsed DOM payload.
  ReadingMetadata? extractMetadata(Map<String, dynamic> domPayload);

  /// JavaScript observer script injected into the web engine runtime.
  String get injectScript;
}

/// Fallback generic adapter applied when no site-specific adapter matches.
class GenericSiteAdapter implements SiteAdapter {
  @override
  String get id => 'generic_web';

  @override
  String get name => 'Generic Web Companion';

  @override
  int get version => 1;

  @override
  bool supports(Uri url) => true;

  @override
  ReadingMetadata? extractMetadata(Map<String, dynamic> domPayload) {
    return ReadingMetadata(
      title: domPayload['title'] as String? ?? 'Web Page',
      sourceDomain: domPayload['domain'] as String? ?? 'web',
    );
  }

  @override
  String get injectScript => '''
    (function() {
      if (window.__mangaharu_injected) return;
      window.__mangaharu_injected = true;

      function emit(event, data) {
        if (window.MangaHaruBridge) {
          window.MangaHaruBridge.postMessage(JSON.stringify({
            event: event,
            version: 1,
            timestamp: Date.now(),
            data: data || {}
          }));
        }
      }

      window.addEventListener('load', function() {
        emit('PAGE_READY', { url: window.location.href, title: document.title });
      });

      let lastScroll = 0;
      window.addEventListener('scroll', function() {
        let max = document.documentElement.scrollHeight - window.innerHeight;
        let pos = max > 0 ? window.scrollY / max : 0;
        if (Math.abs(pos - lastScroll) > 0.05) {
          lastScroll = pos;
          emit('POSITION_CHANGED', { position: pos, title: document.title });
        }
      });
    })();
  ''';
}
