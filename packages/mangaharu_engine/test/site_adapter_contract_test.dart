import 'package:flutter_test/flutter_test.dart';
import 'package:mangaharu_engine/mangaharu_engine.dart';

void main() {
  final List<SiteAdapter> adaptersToTest = [
    GenericSiteAdapter(),
    MangakakalotAdapterV1(),
  ];

  for (final adapter in adaptersToTest) {
    group('SiteAdapter Contract Compliance: ${adapter.name} (${adapter.id})', () {
      test('declares non-empty metadata fields', () {
        expect(adapter.id, isNotEmpty);
        expect(adapter.name, isNotEmpty);
        expect(adapter.version, greaterThanOrEqualTo(1));
      });

      test('provides executable injection script', () {
        expect(adapter.injectScript, contains('function'));
        expect(adapter.injectScript, contains('MangaHaruBridge'));
      });

      test('extracts metadata safely without throw on empty payload', () {
        final metadata = adapter.extractMetadata({});
        if (metadata != null) {
          expect(metadata.title, isNotEmpty);
        }
      });
    });
  }

  group('MangakakalotAdapterV1 Specifics', () {
    test('supports target URLs correctly', () {
      final adapter = MangakakalotAdapterV1();
      expect(adapter.supports(Uri.parse('https://mangakakalot.com/chapter/123')), isTrue);
      expect(adapter.supports(Uri.parse('https://mangakakalot.gg/manga/abc')), isTrue);
      expect(adapter.supports(Uri.parse('https://manganato.com/manga-abc')), isTrue);
      expect(adapter.supports(Uri.parse('https://other-site.com/read')), isFalse);
    });

    test('extracts chapter and title correctly', () {
      final adapter = MangakakalotAdapterV1();
      final metadata = adapter.extractMetadata({
        'title': 'Solo Leveling',
        'chapter': 'Chapter 100',
      });
      expect(metadata, isNotNull);
      expect(metadata!.title, 'Solo Leveling');
      expect(metadata.chapterTitle, 'Chapter 100');
    });
  });
}
