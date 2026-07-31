import 'package:flutter_test/flutter_test.dart';
import 'package:mangaharu_engine/mangaharu_engine.dart';

void main() {
  group('EngineEvent', () {
    test('parses raw JSON string correctly', () {
      const rawJson = '{"event": "POSITION_CHANGED", "version": 1, "timestamp": 1600000000000, "data": {"position": 0.73, "title": "Test Title"}}';
      final event = EngineEvent.fromJson(rawJson);

      expect(event.type, EngineEventType.positionChanged);
      expect(event.version, 1);
      expect(event.data['position'], 0.73);
      expect(event.data['title'], 'Test Title');
    });

    test('serializes to map correctly', () {
      final event = EngineEvent(
        type: EngineEventType.titleDetected,
        version: 1,
        timestamp: DateTime.fromMillisecondsSinceEpoch(1600000000000),
        data: {'title': 'Manga Title'},
      );

      final json = event.toJson();
      expect(json['event'], 'TITLE_DETECTED');
      expect(json['version'], 1);
      expect(json['timestamp'], 1600000000000);
      expect(json['data']['title'], 'Manga Title');
    });
  });

  group('AdapterRegistry & GenericSiteAdapter', () {
    test('finds generic fallback adapter for unmatched URL', () {
      final registry = AdapterRegistry();
      final adapter = registry.resolve(Uri.parse('https://example.com/read'));

      expect(adapter, isA<GenericSiteAdapter>());
      expect(adapter.id, 'generic_web');
      expect(adapter.version, 1);
    });

    test('registers custom versioned adapter', () {
      final registry = AdapterRegistry();
      final testAdapter = _MockSiteAdapter();
      registry.register(testAdapter);

      final adapter = registry.resolve(Uri.parse('https://custommanga.com/chapter-1'));
      expect(adapter.id, 'custom_manga');
      expect(adapter.version, 2);
    });
  });
}

class _MockSiteAdapter implements SiteAdapter {
  @override
  String get id => 'custom_manga';

  @override
  String get name => 'Custom Manga Adapter';

  @override
  int get version => 2;

  @override
  bool supports(Uri url) => url.host == 'custommanga.com';

  @override
  ReadingMetadata? extractMetadata(Map<String, dynamic> domPayload) => null;

  @override
  String get injectScript => '// mock script';
}
