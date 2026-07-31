# ARCHITECTURE.md — MangaMori & MangaHaru Engine Architecture

## Overview
MangaMori is a local-first cross-platform reading companion application built with Flutter & Dart. It operates as the user's reading memory layer (progress tracking, bookmarks, reading history, personal library management).

---

## Ecosystem Conceptual Model

$$\begin{array}{ccc}
\textbf{MangaMori} & \quad\longleftrightarrow\quad & \textbf{MangaHaru} \\
\text{(Flutter Cross-Platform App)} & & \text{(Native Kotlin Companion Concept)} \\
\Big\downarrow & & \Big\downarrow \\
\hline
\multicolumn{3}{c}{\textbf{MangaHaru Engine Contract \& Event Protocol}} \\
\multicolumn{3}{c}{\text{(JS Bridge, Versioned Site Adapters, Reading Progress Spec)}} \\
\hline
\Big\uparrow & & \Big\uparrow \\
\multicolumn{3}{c}{\textbf{L.I.S.A. Governance Protocol (\texttt{AGENTS.md})}} \\
\multicolumn{3}{c}{\text{(Health Audits, Architect/Critic Analysis, 2nd Brain Memory)}}
\end{array}$$

- **MangaMori**: Primary Flutter implementation targeting Android and Desktop Linux.
- **MangaHaru**: Native Kotlin implementation targeting high-performance Android integration.
- **MangaHaru Engine**: Shared concept, event protocol specification, and Dart package implementation (`packages/mangaharu_engine`).
- **L.I.S.A.**: Autonomous engineering governance engine driving architectural consistency across implementations.

---

## Package Boundaries

$$\begin{array}{ccc}
\textbf{MangaMori App} (\text{\texttt{apps/mangamori}}) & \longrightarrow & \textbf{MangaHaru Engine} (\text{\texttt{packages/mangaharu\_engine}}) \\
\text{(UI, Shelves, SQLite DB, Features)} & & \text{(JS Bridge, Adapters, Engine Contracts)}
\end{array}$$

### 1. `packages/mangaharu_engine`
Independent Dart/Flutter engine package decoupled from MangaMori UI. Responsible for:
- JS Bridge message parsing and event streaming (`EngineEvent`).
- Versioned site adapter contract (`SiteAdapter`).
- Site adapter lookup registry (`AdapterRegistry`).
- Web engine abstraction contract (`IMangaHaruEngine`).

### 2. `apps/mangamori`
Primary cross-platform application (Android, Linux Desktop) using Feature-First Clean Architecture:
- `lib/app/`: Material 3 design system & app routing.
- `lib/core/`: SQLite local persistence driver & shared UI components.
- `lib/domain/`: Pure Dart generalized entities (`ReadingItem`, `ReadingSession`, `Bookmark`) and repository contracts.
- `lib/data/`: Database DAOs & repository implementations.
- `lib/features/`: Feature modules (`dashboard/`, `library/`, `reader/`, `history/`, `settings/`).

---

## Generalized Domain Entities
To support future expansion (manga, manhwa, manhua, web novels, media tracking), domain entities do not restrict themselves to manga:

```dart
class ReadingItem {
  final String id;
  final String title;
  final ReadingItemType type; // comic, manga, manhwa, manhua, novel, custom
  final String sourceUrl;
  final String? coverUrl;
  final String? lastReadChapter;
  final double lastReadPosition;
  final DateTime lastReadAt;
}

class ReadingSession {
  final String id;
  final String readingItemId;
  final String chapterTitle;
  final double startPosition;
  final double endPosition;
  final DateTime startedAt;
  final DateTime endedAt;
}

class Bookmark {
  final String id;
  final String readingItemId;
  final String chapterTitle;
  final double scrollPosition;
  final String? note;
  final DateTime createdAt;
}
```

---

## JS Bridge Contract Specification
Communication between embedded WebViews and MangaHaru Engine uses a standardized JSON event stream over `MangaHaruBridge.postMessage()`:

```json
{
  "event": "POSITION_CHANGED",
  "version": 1,
  "timestamp": 1700000000000,
  "data": {
    "title": "Solo Leveling",
    "chapter": "Chapter 120",
    "position": 0.73
  }
}
```

### Standard Event Definitions
1. `PAGE_READY`: Emitted when the target reading document/page completes DOM loading.
2. `TITLE_DETECTED`: Emitted when title metadata is resolved from DOM node selectors or URL patterns.
3. `CHAPTER_DETECTED`: Emitted when active chapter index or title is parsed.
4. `POSITION_CHANGED`: Emitted on scroll/page changes (throttled delta > 0.05).
5. `READING_ENDED`: Emitted when closing reader or reaching chapter end.

---

## Versioned Adapter Strategy
Website DOM structure changes frequently. The `SiteAdapter` contract includes an explicit `version` property and URI matching rules:

```dart
abstract class SiteAdapter {
  String get id;
  String get name;
  int get version;
  bool supports(Uri url);
  ReadingMetadata? extractMetadata(Map<String, dynamic> domPayload);
  String get injectScript;
}
```
When sites mutate DOM layout, new versioned adapters (e.g. `MangakakalotAdapterV2`) can be added without breaking existing behavior or historical sessions.
