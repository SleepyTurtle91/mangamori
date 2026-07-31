# ADR 0002: Generalized Reading Domain & JS Bridge Event Protocol

* **Status**: Accepted
* **Date**: 2026-08-01

## Context
1. Specific entity naming such as `MangaEntity` restricts domain scope and creates friction when expanding to web novels, manhwa, manhua, or alternative media.
2. Web injection and progress tracking require a strict event contract before runtime implementation to avoid tight coupling between site scripts and Flutter stream listeners.

## Decision
1. **Generalized Naming**: Rename domain models to `ReadingItem`, `ReadingSession`, and `Bookmark`. Include `type` enum (`comic`, `manga`, `manhwa`, `manhua`, `novel`, `custom`).
2. **JS Bridge Contract**: Define standard JSON payload structure:
   ```json
   {
     "event": "<EVENT_TYPE>",
     "version": 1,
     "timestamp": 1700000000000,
     "data": { ... }
   }
   ```
   Supported events: `PAGE_READY`, `TITLE_DETECTED`, `CHAPTER_DETECTED`, `POSITION_CHANGED`, `READING_ENDED`, `ERROR`.
3. **Adapter Versioning**: All `SiteAdapter` implementations declare an explicit integer `version` field to support site DOM migration without breaking historical session data.

## Consequences
- **Positive**: Future-proof domain model; extensible JS bridge protocol; clear site adapter version migration path.
- **Negative**: Requires strict validation of incoming bridge JSON payloads.
