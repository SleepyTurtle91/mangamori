# DEVELOPMENT_LOG

## Phase 1 Refinements & Scaffolding — 2026-08-01

- **Architecture Refinement Approval**: Applied 5 minor architectural adjustments prior to full Phase 1 feature development:
  1. Generalized domain models: `MangaEntity` -> `ReadingItem`, `ReadingSession`, `Bookmark` (supporting `comic`, `manga`, `manhwa`, `manhua`, `novel`).
  2. Isolated `MangaHaru Engine` package boundary under `packages/mangaharu_engine/`.
  3. Defined exact JS Bridge contract & standard event schemas (`PAGE_READY`, `TITLE_DETECTED`, `CHAPTER_DETECTED`, `POSITION_CHANGED`, `READING_ENDED`).
  4. Added `int version` to `SiteAdapter` interface for forward/backward compatibility.
  5. Established mandatory architecture & documentation update protocol in `docs/`.

---

## Phase 1 Database & Persistence Implementation — 2026-08-01

### Implemented Components
1. **Core Database Helper**:
   - Built [`DatabaseHelper`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/core/database/database_helper.dart) supporting cross-platform SQLite (Android via native sqflite, Linux/Desktop & Tests via FFI).
2. **Data Access Objects (DAOs)**:
   - [`ReadingItemDao`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/data/daos/reading_item_dao.dart)
   - [`ReadingSessionDao`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/data/daos/reading_session_dao.dart)
   - [`BookmarkDao`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/data/daos/bookmark_dao.dart)
3. **Repository Layer**:
   - Contracts: [`IReadingItemRepository`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/repositories/i_reading_item_repository.dart) & [`IReadingSessionRepository`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/repositories/i_reading_session_repository.dart).
   - Implementations: [`ReadingItemRepository`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/data/repositories/reading_item_repository.dart) & [`ReadingSessionRepository`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/data/repositories/reading_session_repository.dart).
4. **Architectural Decision Records**:
   - Added [`ADR 0004: Reading Progress State Ownership`](file:///home/user/development/projects/mangamori/docs/ADR/0004-reading-progress-state-ownership.md).

---

## Phase 2 Embedded Reader & Engine Event Bridge Implementation — 2026-08-01

### Implemented Components
1. **Site Adapter Contract Test Suite**:
   - Built [`site_adapter_contract_test.dart`](file:///home/user/development/projects/mangamori/packages/mangaharu_engine/test/site_adapter_contract_test.dart).
2. **Site Adapter V1**:
   - Built [`MangakakalotAdapterV1`](file:///home/user/development/projects/mangamori/packages/mangaharu_engine/lib/adapter/implementations/mangakakalot/mangakakalot_adapter_v1.dart).
3. **Reader Engine Controller & JS Bridge Channel**:
   - Built [`ReaderEngineController`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/reader/controllers/reader_engine_controller.dart).
4. **Debounced Progress Binder**:
   - Built [`ReadingProgressBinder`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/reader/controllers/reading_progress_binder.dart).
5. **Embedded Reader UI**:
   - Built [`ReaderScreen`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/reader/presentation/reader_screen.dart).

---

## Phase 3 Local Library & Reading History UI — 2026-08-01

### Implemented Components
1. **Architectural Decision Record 0005**:
   - Added [`ADR 0005: Library as User-Owned Reading Metadata`](file:///home/user/development/projects/mangamori/docs/ADR/0005-library-as-user-owned-metadata.md).
2. **Domain Use Cases**:
   - [`GetRecentReadings`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/usecases/get_recent_readings.dart)
   - [`GetReadingHistory`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/usecases/get_reading_history.dart)
   - [`SearchReadingItems`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/usecases/search_reading_items.dart)
3. **Library Presentation UI**:
   - [`ContinueReadingCard`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/library/presentation/widgets/continue_reading_card.dart)
   - [`ReadingItemTile`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/library/presentation/widgets/reading_item_tile.dart)
   - [`LibraryScreen`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/library/presentation/library_screen.dart)
   - [`HistoryScreen`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/library/presentation/history_screen.dart)
   - [`BookmarkDrawer`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/library/presentation/bookmark_drawer.dart)
   - **Phase 5.2 Reading Entry & Navigation Shell**: Built "Open Reading URL" dialog and FAB in [`LibraryScreen`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/library/presentation/library_screen.dart) and Reader Navigation Shell (`[←]`, `[→]`, `[⟳]`, Address Bar) in [`ReaderScreen`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/reader/presentation/reader_screen.dart) respecting ADR 0008.

---

## Phase 4 Platform Companion & Data Portability — 2026-08-01

### Implemented Components
1. **Architectural Decision Record 0006**:
   - Added [`ADR 0006: User Data Portability & Backup Schema Strategy`](file:///home/user/development/projects/mangamori/docs/ADR/0006-user-data-portability-strategy.md).
2. **Backup Schema Validator**:
   - Built [`ValidateBackupSchema`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/usecases/validate_backup_schema.dart).
3. **Export & Import Use Cases**:
   - Built [`ExportUserMemory`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/usecases/export_user_memory.dart).
   - Built [`ImportUserMemory`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/usecases/import_user_memory.dart).
4. **Settings Presentation UI**:
   - Built [`SettingsScreen`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/settings/presentation/settings_screen.dart).
5. **Round-Trip Test Suite**:
   - Built [`portability_test.dart`](file:///home/user/development/projects/mangamori/apps/mangamori/test/portability_test.dart).

---

## Phase 5 Product Hardening & Embedded Browser Navigation Flow — 2026-08-01

### Implemented Components
1. **Architectural Decision Record 0007**:
   - Added [`ADR 0007: Release Stability & Compatibility Policy`](file:///home/user/development/projects/mangamori/docs/ADR/0007-release-stability-and-compatibility-policy.md) establishing zero data loss principles, fallback mechanics for adapter changes, and schema migration rules.
2. **Architectural Decision Record 0008**:
   - Added [`ADR 0008: Embedded Browser Navigation Ownership`](file:///home/user/development/projects/mangamori/docs/ADR/0008-embedded-browser-navigation-ownership.md) establishing user-driven browser navigation, reactive observer script injection, and manual adapter override options.
3. **Manual Adapter Override Mode**:
   - Implemented `AdapterOverrideMode` (`auto`, `mangakakalot`, `generic`, `disabled`) in [`ReaderEngineController`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/reader/controllers/reader_engine_controller.dart).
4. **Reader UI Enhancements**:
   - Built Address Bar URL indicator, Page Refresh button, Observer Status Badge, and Manual Adapter Override Menu in [`ReaderScreen`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/features/reader/presentation/reader_screen.dart).
5. **Hardening Test Suite**:
   - Built [`hardening_test.dart`](file:///home/user/development/projects/mangamori/apps/mangamori/test/hardening_test.dart) verifying JS bridge parsing error isolation, import transaction rollback protection, generic adapter fallback, and `AdapterOverrideMode` manual switching.

### Final Monorepo Verification
- `flutter test`: 100% passing across all 8 test suites (`mangamori` and `mangaharu_engine`).
- `flutter analyze`: **0 issues found** across all packages.
- `flutter build linux`: Clean GTK + SQLite FFI native desktop executable generated at [`build/linux/x64/debug/bundle/mangamori`](file:///home/user/development/projects/mangamori/apps/mangamori/build/linux/x64/debug/bundle/mangamori).
