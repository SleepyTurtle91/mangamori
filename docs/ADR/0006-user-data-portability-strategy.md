# ADR 0006: User Data Portability & Backup Schema Strategy

* **Status**: Accepted
* **Date**: 2026-08-01

## Context
As MangaMori evolves across multiple platforms (Flutter desktop/mobile `MangaMori` and future native Android `MangaHaru`), users require a reliable, transparent mechanism to export, backup, and restore their reading memory records without depending on cloud servers, user accounts, or proprietary databases.

## Decision
1. **Point-in-Time Snapshot Principle**:
   - Backup represents an offline point-in-time snapshot of user-owned reading memory.
   - It is explicitly NOT a real-time cloud synchronization engine, replication service, or multi-device state manager.
2. **Portable Backup Schema V1**:
   - Standardize a plain JSON export format (`mangamori_backup.json`):
   ```json
   {
     "schemaVersion": 1,
     "engineProtocolVersion": 1,
     "application": "MangaMori",
     "exportedAt": "2026-08-01T02:25:00.000Z",
     "data": {
       "readingItems": [...],
       "readingSessions": [...],
       "bookmarks": [...]
     }
   }
   ```
3. **Ownership Scope Boundary**:
   - **Included**: Reading item titles, source URLs, item types, last read chapters/positions, session durations, timestamps, and bookmarks.
   - **Excluded**: Downloaded website HTML, copyrighted image files, browser caches, or third-party cookies.
4. **Import & Restoration Strategy**:
   - V1 import operates under **Replace & Restore Local Memory** strategy wrapped in a single SQLite database transaction (`db.transaction()`). If any validation fails, the entire transaction rolls back cleanly.
5. **Cross-Platform Interoperability**:
   - Both `MangaMori` (Flutter) and `MangaHaru` (Kotlin) check `schemaVersion` and `engineProtocolVersion` headers for cross-implementation memory restoration.

## Consequences
- **Positive**: Complete user data sovereignty; zero cloud vendor lock-in; easy migration between Linux Desktop and Android; transparent human-readable JSON backups.
- **Negative**: Users are responsible for transferring or storing their backup JSON files.
