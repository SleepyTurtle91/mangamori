# ADR 0005: Library as User-Owned Reading Metadata

* **Status**: Accepted
* **Date**: 2026-08-01

## Context
In reading applications, the term "Library" often causes confusion—implying an online manga/novel content catalog, scraping directory, or cloud media store.

MangaMori is strictly a local-first user reading companion that operates as the user's personal reading memory layer.

## Decision
1. **Library Definition**: "Library" is defined strictly as the local collection of [`ReadingItem`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/models/reading_item.dart), [`ReadingSession`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/models/reading_session.dart), and [`Bookmark`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/models/bookmark.dart) records created by user reading activity or manual URL entry.
2. **Metadata Ownership**: The library does NOT fetch or host external catalogs. It represents user-owned metadata, progress stats, and chapter history stored securely in local SQLite.
3. **User Ownership Principle**: Reading records belong exclusively to the user. Removing MangaMori does not imply ownership loss; users may export their metadata through future backup mechanisms (Phase 4).

## Consequences
- **Positive**: Prevents scope-creep into catalog crawlers or cloud scrapers; reinforces local-first privacy; keeps the UI clean, fast, and local-memory focused.
- **Negative**: Users must open/add reading URLs to populate their personal reading memory library.
