# ADR 0001: MangaHaru Engine Independent Package Boundary

* **Status**: Accepted
* **Date**: 2026-08-01

## Context
MangaMori requires an embedded web communication runtime, site adapter system, and JS bridge progress tracker. Coupling this logic directly inside the main application presentation/feature directory risks leaking web parsing and adapter code across UI widgets, while restricting reusability for future reading products (e.g. `NovelMori`).

## Decision
Extract the engine into an independent reusable Dart package located at `packages/mangaharu_engine/`.

`packages/mangaharu_engine/` contains:
1. `domain/`: Pure engine events and web controller abstractions.
2. `adapter/`: Site adapter contracts, versioning rules (`int version`), and matching logic (`bool supports(Uri url)`).
3. `progress/`: Progress tracking metrics and session state calculation.

The app `apps/mangamori` imports `mangaharu_engine` as a path package dependency.

## Consequences
- **Positive**: Clean architectural separation; MangaHaru Engine can be tested independently without UI dependencies; future applications can consume the same engine.
- **Negative**: Requires maintaining two `pubspec.yaml` dependency manifests.
