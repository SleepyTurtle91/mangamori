# ADR 0008: Embedded Browser Navigation Ownership

* **Status**: Accepted
* **Date**: 2026-08-01

## Context
MangaMori is designed as a personal reading memory companion layer. Rather than operating as an internet manga catalog or scraping directory, MangaMori embeds a standard web browser view where users navigate web pages naturally.

To maintain architectural purity and prevent catalog replication, we must clarify ownership of the embedded browser session and the reactive role of the observer engine.

## Decision
1. **User-Owned Browsing Session**: WebView navigation belongs strictly to the user. MangaMori will NOT crawl homepages, download catalog indices, or build internal site directories.
2. **Reactive Engine Observer**: `MangaHaru Engine` listens reactively to page navigation events (`onPageFinished` / `onUrlLoaded`). On every URL change, `AdapterRegistry` resolves the URL to a matching `SiteAdapter` (or `GenericSiteAdapter`) and injects the corresponding observer script.
3. **Manual Adapter Override**: The Reader UI MUST provide a manual adapter selection menu (`Auto-Detect`, `Mangakakalot V1`, `Generic Web Companion`, `Disable Tracking`) to give users manual control if a website changes its DOM or domain layout.
4. **Memory Generation**: Reading memory items (`ReadingItem`, `ReadingSession`) are created or updated automatically as the observer script emits `TITLE_DETECTED`, `CHAPTER_DETECTED`, or `POSITION_CHANGED` events during live reading.

## Consequences
- **Positive**: Strict alignment with local-first user privacy; zero catalog maintenance burden; universal web reading support.
- **Negative**: The engine depends on browser page load signals to trigger script injections.
