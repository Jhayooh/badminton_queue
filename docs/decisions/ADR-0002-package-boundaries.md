# ADR-0002: Separate pure Dart engine, pure Dart database package and Flutter app

- **Status:** Accepted
- **Date:** 2026-12-01 (documentation date; decision supplied as already approved)

## Context
Scheduling and financial rules need deterministic tests independent of UI and persistence. Drift is required for local persistence, but the engine should not be coupled to database technology.

## Decision
Use three packages with one-way dependencies:

```text
app/                 Flutter, Riverpod, GoRouter, UI
  ↓
badminton_queue_db/  Pure Dart, Drift tables/DAOs/repositories/mappers
  ↓
badminton_queue/     Pure Dart domain engine
```

The engine package name is `badminton_queue`; the app/product remains CourtQueue. The DB package is tested with `dart test` and `NativeDatabase.memory()`. The Flutter app supplies the real private database file path.

## Consequences
- Scheduling and billing remain independently testable.
- The DB layer maps rows/history into engine input and persists returned plans.
- Widgets do not own scheduling, financial or SQL logic.
- Dependency inversion is not permitted in the reverse direction; neither engine nor DB package depends on Flutter.
