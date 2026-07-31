# ADR 0007: Release Stability & Compatibility Policy

* **Status**: Accepted
* **Date**: 2026-08-01

## Context
Users entrust MangaMori with years of personal reading history and bookmarks. As the codebase hardens for v1.0 and beyond, clear release engineering rules are required to prevent silent data corruption, breaking adapter crashes, or non-backwards-compatible schema changes.

## Decision
1. **Never Silently Delete User Memory**: Local database tables (`reading_items`, `reading_sessions`, `bookmarks`) must never be dropped or silently reset during app updates or schema migrations.
2. **Backward-Compatible Schema Upgrades**: Future database migrations (e.g. SQLite Schema V2) must execute explicit `ALTER TABLE` statements or migration scripts without losing historical sessions.
3. **Graceful Adapter Fallback**: When website HTML layout mutates or a site-specific `SiteAdapter` throws an error, the engine MUST gracefully isolate the failure and fall back to `GenericSiteAdapter`. Site DOM changes must NEVER crash the embedded reader UI or corrupt local DB state.
4. **Protocol & Backup Version Bumps**: Any structural change to JSON exports (`schemaVersion`) or bridge payloads (`engineProtocolVersion`) requires an explicit version bump and backward-compatible import parser. Existing backups must remain importable across app versions and sibling implementations (`MangaMori` Flutter & `MangaHaru` Kotlin).

## Consequences
- **Positive**: Absolute reliability for user reading history; zero breaking updates; rock-solid user trust.
- **Negative**: Maintainers must write explicit backward-compatible migration handlers for future schema versions.
