# MangaMori & MangaHaru Engine 🦊☕

> **Core Philosophy**: *"MangaMori is a personal digital reading memory companion layer — NOT an online manga catalog, web scraper, or cloud recommendation network."*

[![Flutter](https://img.shields.io/badge/Flutter-^3.12-02569B?logo=flutter)](https://flutter.dev)
[![Architecture](https://img.shields.io/badge/Architecture-Clean_Monorepo-green.svg)](#monorepo-structure)
[![Governance](https://img.shields.io/badge/Governance-ADR_Compliant-purple.svg)](docs/Knowledge/Permanent/ADR_INDEX.md)
[![Platform](https://img.shields.io/badge/Platform-Android_%7C_Linux_Desktop-blue.svg)](#platform-support)

---

## 📖 Overview

**MangaMori** is an open, user-owned reading memory application powered by the **MangaHaru Engine**. Instead of acting as an internal catalog or content distributor, MangaMori observes user-initiated browser reading sessions reactively and saves reading history, scroll progress, and bookmarks locally into an isolated SQLite database.

```text
User Actions (Browser Session)
        ↓
MangaHaru Engine (Reactive Observer)
        ↓
EngineEvent Stream (PAGE_READY, CHAPTER_DETECTED, POSITION_CHANGED)
        ↓
ReadingProgressBinder (Debounced SQLite Persistence)
        ↓
MangaMori Library (User-Owned Reading Memory)
```

---

## 🏛️ Architectural Decision Records (ADRs)

MangaMori is governed by strict architectural principles documented under `docs/ADR/`:

- [**ADR 0001: Monorepo Architecture**](docs/ADR/0001-monorepo-architecture.md): Strict package boundaries between `apps/mangamori` and `packages/mangaharu_engine`.
- [**ADR 0004: Reading Progress State Ownership**](docs/ADR/0004-reading-progress-state-ownership.md): Decouples JavaScript DOM observation from Flutter UI state.
- [**ADR 0005: Library as User-Owned Metadata**](docs/ADR/0005-library-as-user-owned-metadata.md): Rejects internal catalog scraping; Library represents personal reading history.
- [**ADR 0006: User Data Portability & Backup Schema Strategy**](docs/ADR/0006-user-data-portability-strategy.md): Transactional snapshot backup/restore with schema version validation.
- [**ADR 0007: Release Stability & Compatibility Policy**](docs/ADR/0007-release-stability-and-compatibility-policy.md): Zero data loss policy, graceful adapter fallbacks, and DB migrations.
- [**ADR 0008: Embedded Browser Navigation Ownership**](docs/ADR/0008-embedded-browser-navigation-ownership.md): User-driven browser navigation, reactive observer script injection, and manual adapter override options.

Full index available at [**`docs/Knowledge/Permanent/ADR_INDEX.md`**](docs/Knowledge/Permanent/ADR_INDEX.md).

---

## 📂 Monorepo Structure

```text
mangamori/
├── apps/
│   └── mangamori/               # Primary Flutter Application (UI, SQLite, UseCases)
│       ├── lib/
│       │   ├── core/            # DatabaseHelper (SQLite FFI)
│       │   ├── data/            # DAOs & Repositories
│       │   ├── domain/          # Entities & UseCases
│       │   └── features/        # Library, Reader, Settings UI
│       └── test/                # Unit, Widget, Portability & Hardening Test Suites
├── packages/
│   └── mangaharu_engine/        # Decoupled Core Engine
│       ├── lib/
│       │   ├── adapter/         # SiteAdapter interface & Mangakakalot/Generic implementations
│       │   └── bridge/          # EngineEvent schemas & JSON parser
│       └── test/                # Contract compliance test suite
└── docs/                        # Architectural documentation & ADR records
```

---

## 💻 Platform Support

- **Android (Native)**: Full embedded Android System WebView (`Chromium`), reactive JS Bridge observation, and native SQLite.
- **Linux Desktop**: Native GTK + SQLite FFI executable with Desktop Web Companion Simulator panel for testing engine events.

---

## 🛠️ Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`^3.12.2`)
- Android SDK (for Android APK builds)
- C++ Build Tools & CMake (for Linux Desktop builds)

### 1. Clone & Fetch Dependencies

```bash
git clone https://github.com/SleepyTurtle91/mangamori.git
cd mangamori

# Fetch dependencies for all packages
cd packages/mangaharu_engine && flutter pub get
cd ../../apps/mangamori && flutter pub get
```

### 2. Run Test Suites

```bash
# Run Engine contract tests
cd packages/mangaharu_engine
flutter test

# Run App unit, widget, portability, and hardening tests
cd ../../apps/mangamori
flutter test
```

### 3. Build & Run Application

#### Linux Desktop:
```bash
cd apps/mangamori
flutter run -d linux
```

#### Android Debug APK:
```bash
cd apps/mangamori
flutter build apk --debug
```

---

## 📄 Documentation

- [**ARCHITECTURE.md**](docs/ARCHITECTURE.md) — System Architecture Specifications.
- [**ROADMAP.md**](docs/ROADMAP.md) — Execution Roadmap & Milestone Log.
- [**DEVELOPMENT_LOG.md**](docs/DEVELOPMENT_LOG.md) — Chronological Development Trail.

---

## 📜 License

Distributed under the MIT License. See `LICENSE` for more information.
