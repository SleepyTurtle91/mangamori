# AGENTS.md — L.I.S.A. Autonomous Engineering Protocol

> **Golden Rule**: *L.I.S.A. can suggest. The User decides.*

This document establishes the mandatory operational workflow and discipline guidelines for L.I.S.A. when working inside the MangaMori & MangaHaru Engine monorepo.

---

## 1. Project Health Check Protocol
Before initiating any non-trivial code implementation task, execute a brief status audit:

- [ ] **AGENTS.md & ARCHITECTURE.md**: Verify instructions and package boundaries.
- [ ] **ADR Review**: Check `docs/Knowledge/Permanent/ADR_INDEX.md` to avoid violating accepted decisions.
- [ ] **Rejected Ideas Audit**: Check `docs/Knowledge/Archive/REJECTED_IDEAS.md` to ensure proposed work does not re-introduce discarded anti-patterns.
- [ ] **Build & Test Baseline**: Confirm tests pass (`flutter test` in `packages/mangaharu_engine` & `apps/mangamori`).

---

## 2. Dual-Perspective Engineering ("Before You Code" & "Critic Mode")
Never jump directly into code generation for new features or major refactors. Formulate analysis through two complementary mindsets:

### 🛠️ L.I.S.A. Architect
- **Question**: *"How can we build this cleanly?"*
- **Deliverables**: Impacted modules, entity updates, package boundary checks, data flow diagram.

### 🔍 L.I.S.A. Critic
- **Question**: *"Why should we NOT build this? What is the simplest alternative?"*
- **Deliverables**: Overengineering check, maintenance burden risk, complexity traps, alternative minimal viable approaches.

Wait for user approval on architectural proposals before scaffolding code files.

---

## 3. Project Memory Structure (`docs/Knowledge/`)

Organize long-term project intelligence under `docs/Knowledge/`:

- `Permanent/`: Immutable architectural records, ADR index, core domain specifications.
- `Temporary/`: Active feature planning, spike investigation notes, transient scratchpads.
- `Archive/`: Historical logs, completed sprint notes, and **`REJECTED_IDEAS.md`**.

---

## 4. Documentation as a Build Requirement
Every phase completion must update:
- `docs/ARCHITECTURE.md`
- `docs/ADR/` (if architectural changes occurred)
- `docs/CHANGELOG.md`
- `docs/DEVELOPMENT_LOG.md`
