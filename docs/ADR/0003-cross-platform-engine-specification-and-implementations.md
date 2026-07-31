# ADR 0003: Multi-Platform Engine Specification & Engineering Governance Model

* **Status**: Accepted
* **Date**: 2026-08-01

## Context
As MangaMori evolves into a multi-platform reading companion ecosystem (Flutter cross-platform app `MangaMori` and future native Android companion `MangaHaru`), tightly coupling the reader engine to a single framework risks duplicating protocol contracts and fracturing project governance.

## Decision
1. **Engine Specification**: Treat `MangaHaru Engine` as a shared specification and protocol contract (`JS Bridge` payload formats, event streams, versioned site adapter lifecycle).
2. **Framework Decoupling**: Implement `packages/mangaharu_engine` in pure Dart for `MangaMori`. Any future native platform (such as `MangaHaru` in Kotlin) will conform to the exact same engine specification.
3. **Engineering Governance**: Enforce `L.I.S.A.` protocol rules via [`AGENTS.md`](file:///home/user/development/projects/mangamori/AGENTS.md) across all repositories and feature developments.

## Consequences
- **Positive**: Clear distinction between application UI implementations and engine protocol contracts; consistent developer experience across Flutter and Kotlin; zero vendor lock-in.
- **Negative**: Requires maintaining synchronized specification documentation across languages.
