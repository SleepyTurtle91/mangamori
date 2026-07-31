# ROADMAP.md — MangaMori & MangaHaru Execution Plan

> **Governance Principle**: *ADR documents decisions. Roadmap tracks execution.*

---

## 🟢 Phase 1: Engine Foundation & Local Persistence (COMPLETED)
- [x] Monorepo layout (`apps/mangamori` and `packages/mangaharu_engine`).
- [x] Generalized domain entities (`ReadingItem`, `ReadingSession`, `Bookmark`).
- [x] Standardized JS Bridge payload protocol (`EngineEvent`).
- [x] SQLite database helper & schema v1 migration.
- [x] Data Access Objects (DAOs) & Repository contracts.
- [x] Unit test suite with 100% pass rate & 0 analyzer warnings.

---

## 🟢 Phase 2: Embedded Reader & Engine Event Bridge Integration (COMPLETED)
- [x] Implement Flutter embedded WebView reader view in `apps/mangamori` ([`ReaderScreen`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/reader/presentation/reader_screen.dart)).
- [x] Connect `MangaHaru Engine` observer script injection runtime ([`ReaderEngineController`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/reader/controllers/reader_engine_controller.dart)).
- [x] Implement `EngineEvent.positionChanged` stream listener & debounced persistence binder ([`ReadingProgressBinder`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/reader/controllers/reading_progress_binder.dart)).
- [x] Build Base Adapter Contract Test Suite ([`site_adapter_contract_test.dart`](file:///home/user/development/projects/mangamori/packages/mangaharu_engine/test/site_adapter_contract_test.dart)).
- [x] Implement site adapter V1 ([`MangakakalotAdapterV1`](file:///home/user/development/projects/mangamori/packages/mangaharu_engine/lib/adapter/implementations/mangakakalot/mangakakalot_adapter_v1.dart)).

---

## 🟢 Phase 3: Local Library & Reading History UI (COMPLETED)
- [x] Domain Use Cases ([`GetRecentReadings`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/usecases/get_recent_readings.dart), [`GetReadingHistory`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/usecases/get_reading_history.dart), [`SearchReadingItems`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/usecases/search_reading_items.dart)).
- [x] Continue Reading Hero Card ([`ContinueReadingCard`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/library/presentation/widgets/continue_reading_card.dart)).
- [x] Add Reading Entry Flow: "Open Reading URL" dialog and FloatingActionButton in [`LibraryScreen`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/library/presentation/library_screen.dart) for user-driven URL entry respecting ADR 0005.
- [x] Add Reader Navigation Shell: Back (`[←]`), Forward (`[→]`), Reload (`[⟳]`), and interactive URL Address Bar in [`ReaderScreen`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/reader/presentation/reader_screen.dart) respecting ADR 0008.
- [x] Local Library Memory View ([`LibraryScreen`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/library/presentation/library_screen.dart)) with type filter chips (`Manga`, `Manhwa`, `Novel`, `Comic`) and search filter.
- [x] Session History Timeline ([`HistoryScreen`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/library/presentation/history_screen.dart)).
- [x] Bookmarks Drawer ([`BookmarkDrawer`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/library/presentation/bookmark_drawer.dart)).
- [x] Integrated Phase 3 Test Suite ([`library_test.dart`](file:///home/user/development/projects/mangamori/apps/mangamori/test/library_test.dart)).

---

## 🟢 Phase 4: Platform Companion & Data Portability (COMPLETED)
- [x] Formulate [`ADR 0006: User Data Portability & Backup Schema Strategy`](file:///home/user/development/projects/mangamori/docs/ADR/0006-user-data-portability-strategy.md).
- [x] Implement schema validator ([`ValidateBackupSchema`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/usecases/validate_backup_schema.dart)) checking `schemaVersion` & `engineProtocolVersion`.
- [x] Implement JSON export ([`ExportUserMemory`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/usecases/export_user_memory.dart)).
- [x] Implement transactional JSON import ([`ImportUserMemory`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/usecases/import_user_memory.dart)) with `db.transaction()` rollback protection.
- [x] Build Settings Screen ([`SettingsScreen`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/settings/presentation/settings_screen.dart)).
- [x] Build Portability Round-Trip Test Suite ([`portability_test.dart`](file:///home/user/development/projects/mangamori/apps/mangamori/test/portability_test.dart)).

---

## 🟢 Phase 5: Product Hardening & Embedded Browser Navigation Flow (COMPLETED)
- [x] Formulate [`ADR 0007: Release Stability & Compatibility Policy`](file:///home/user/development/projects/mangamori/docs/ADR/0007-release-stability-and-compatibility-policy.md).
- [x] Formulate [`ADR 0008: Embedded Browser Navigation Ownership`](file:///home/user/development/projects/mangamori/docs/ADR/0008-embedded-browser-navigation-ownership.md).
- [x] Error handling & failure isolation audit for malformed payloads and corrupted backup imports.
- [x] Implement Manual Adapter Override Menu (`Auto-Detect`, `Mangakakalot V1`, `Generic Web Companion`, `Disable Tracking`) in [`ReaderScreen`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/reader/presentation/reader_screen.dart).
- [x] Add Address Bar URL tracking & Refresh action to Reader UI.
- [x] Built Hardening & Override Test Suite ([`hardening_test.dart`](file:///home/user/development/projects/mangamori/apps/mangamori/test/hardening_test.dart)).
- [x] Monorepo static analysis check (`flutter analyze`: 0 issues found).
- [x] Monorepo test suite check (`flutter test`: 100% passing across 8 test suites).
