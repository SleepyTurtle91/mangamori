# CHANGELOG

## [0.1.0] - 2026-08-01

### Added
- Project monorepo scaffolding for `mangamori` and `mangaharu_engine`.
- `mangaharu_engine` independent package boundary for JS bridge, versioned site adapters, and reading progress tracking.
- Domain entities: `ReadingItem` (with `ReadingType`), `ReadingSession`, `Bookmark`.
- SQLite database persistence engine and initial schema migrations.
- Architecture and ADR documentation.
