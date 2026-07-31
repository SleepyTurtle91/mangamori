# CHANGELOG

## [1.0.0] - 2026-08-01

### Added
- **MangaMori & MangaHaru Engine v1.0 Initial Release**.
- Full Monorepo layout (`apps/mangamori` and `packages/mangaharu_engine`).
- ADRs 0001 - 0008 governing monorepo boundaries, state ownership, library metadata principles, data portability schema, stability policy, and embedded browser navigation ownership.
- Reader Navigation Shell (`[←]`, `[→]`, `[⟳]`, Address Bar URL entry) and `AdapterOverrideMode` menu in `ReaderScreen`.
- Support for `mangakakalot.gg`, `mangakakalot.com`, and `manganato.com` in `MangakakalotAdapterV1`.
- User Data Portability JSON backup export/import with schema version validation and transactional rollback protection.
- Hardening test suite with 100% pass rate across 13 test cases.
- Android APK debug build (`app-debug.apk`) and Linux GTK Desktop executable.
- Published to GitHub repository `SleepyTurtle91/mangamori`.

## [0.1.0] - 2026-08-01

### Added
- Project monorepo scaffolding for `mangamori` and `mangaharu_engine`.
- `mangaharu_engine` independent package boundary for JS bridge, versioned site adapters, and reading progress tracking.
- Domain entities: `ReadingItem` (with `ReadingType`), `ReadingSession`, `Bookmark`.
- SQLite database persistence engine and initial schema migrations.
- Architecture and ADR documentation.
