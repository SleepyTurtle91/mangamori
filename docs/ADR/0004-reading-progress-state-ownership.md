# ADR 0004: Reading Progress State Ownership

* **Status**: Accepted
* **Date**: 2026-08-01

## Context
A key design question in reactive web companion engines is determining which layer owns the responsibility for progress state calculation and persistence decisions.

Options considered:
1. **Engine-Owned Persistence**: The engine tracks position and writes directly to local storage or updates application state.
2. **App-Owned Business State (Selected)**: The engine operates strictly as an event observer (*"I observed position changed"*), while the application layer (`MangaMori`) decides when and how progress is saved (*"I decide if/when to update the database session"*).

## Decision
1. **MangaHaru Engine**: Remains a pure event provider emitting decoupled `EngineEvent.positionChanged` payload events over standard Rx/Stream interfaces.
2. **MangaMori App**: Consumes `EngineEvent` streams inside domain use cases (e.g. [`SaveReadingProgress`](file:///home/user/development/projects/mangamori/apps/mangamori/lib/domain/usecases/save_reading_progress.dart)) and enforces business rules (debouncing scroll events, calculating session duration, updating SQLite DAOs).

## Consequences
- **Positive**: 100% engine reusability across platforms; zero storage lock-in; flexible progress persistence rules per client app.
- **Negative**: Client applications must implement event debouncing and session tracking logic.
