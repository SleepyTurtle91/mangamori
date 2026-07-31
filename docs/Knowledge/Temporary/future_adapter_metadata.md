# Future SourceAdapter Concept Note

* **Date**: 2026-08-01
* **Status**: Temporary Architectural Draft (Deferred to post-Phase 1)

## Motivation
Currently, [`ReadingItem`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/models/reading_item.dart) directly holds `sourceUrl`. When sites evolve, items may need to track the target site adapter identifier and adapter version.

## Proposed Concept
```dart
class SourceAdapterMetadata {
  final String adapterId; // e.g., 'mangakakalot'
  final int adapterVersion; // e.g., 2
  final String domain; // e.g., 'mangakakalot.com'
}
```

This concept will be evaluated for inclusion in Phase 2 or when adapter auto-updates are introduced.
