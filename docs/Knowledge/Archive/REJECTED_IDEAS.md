# REJECTED_IDEAS.md — System Memory of Architectural Non-Goals

This log records proposed features, architectures, and design patterns that were explicitly evaluated and rejected, along with the rationale and date of decision.

---

## 1. Direct Web Scraper Engine inside Core App

* **Status**: REJECTED
* **Date**: 2026-08-01
* **Context**: Initially considered writing direct HTML scrapers / selectors inside `apps/mangamori` to fetch and parse comic chapters directly.
* **Reason for Rejection**:
  - Maintenance nightmare: Site DOM structures change constantly, breaking direct scraping.
  - High risk of IP blocking / anti-bot challenges.
  - Coupling scraper logic into the main app bloats codebase and violates separation of concerns.
* **Alternative Selected**:
  - `MangaHaru Engine`: Local-first JS bridge & web view companion layer operating as the user's reading memory layer while preserving zero server scraping overhead.

---

## 2. Manga-Specific Monolithic Domain Model

* **Status**: REJECTED
* **Date**: 2026-08-01
* **Context**: Naming domain models strictly as `MangaEntity`, `MangaSession`, `MangaBookmark`.
* **Reason for Rejection**:
  - Locks domain logic into manga only, blocking future support for manhwa, manhua, web novels, or custom media formats.
* **Alternative Selected**:
  - Generalized `ReadingItem`, `ReadingSession`, and `Bookmark` with `ReadingItemType` classification.
