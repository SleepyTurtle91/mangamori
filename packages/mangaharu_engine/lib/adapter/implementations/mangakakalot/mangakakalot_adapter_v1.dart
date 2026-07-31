import '../../site_adapter.dart';
import '../../../domain/models/reading_metadata.dart';

/// Version 1 Site Adapter for Mangakakalot reading domains.
class MangakakalotAdapterV1 implements SiteAdapter {
  @override
  String get id => 'mangakakalot';

  @override
  String get name => 'Mangakakalot Reader Adapter';

  @override
  int get version => 1;

  @override
  bool supports(Uri url) {
    return url.host.contains('mangakakalot.com') ||
        url.host.contains('mangakakalot.gg') ||
        url.host.contains('manganato.com');
  }

  @override
  ReadingMetadata? extractMetadata(Map<String, dynamic> domPayload) {
    final title = domPayload['title'] as String? ?? 'Mangakakalot Manga';
    final chapter = domPayload['chapter'] as String?;
    return ReadingMetadata(
      title: title,
      sourceDomain: 'mangakakalot.com',
      chapterTitle: chapter,
    );
  }

  @override
  String get injectScript => '''
    (function() {
      if (window.__mangakakalot_injected) return;
      window.__mangakakalot_injected = true;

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

      function detectMetadata() {
        let titleEl = document.querySelector('.story-info-right h1') || document.querySelector('h1');
        let chapterEl = document.querySelector('.current-chapter') || document.querySelector('select.navi-change-chapter option:checked');
        
        let title = titleEl ? titleEl.innerText.trim() : document.title;
        let chapter = chapterEl ? chapterEl.innerText.trim() : '';

        emit('TITLE_DETECTED', { title: title });
        if (chapter) {
          emit('CHAPTER_DETECTED', { chapter: chapter });
        }
      }

      window.addEventListener('load', function() {
        detectMetadata();
        emit('PAGE_READY', { url: window.location.href, title: document.title });
      });

      let lastScroll = 0;
      window.addEventListener('scroll', function() {
        let max = document.documentElement.scrollHeight - window.innerHeight;
        let pos = max > 0 ? window.scrollY / max : 0;
        if (Math.abs(pos - lastScroll) > 0.05) {
          lastScroll = pos;
          emit('POSITION_CHANGED', { position: pos });
        }
      });
    })();
  ''';
}
