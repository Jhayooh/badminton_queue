# CourtQueue — Development Plan

The approved engine-first plan below supersedes the Master PRD's earlier phase ordering. Work one phase at a time and obtain approval between phases. Preserve working code; avoid broad rewrites.

## Status overview

| Phase | Milestone | Status |
|---|---|---|
| 0 | Engine core, rules and billing | Complete; tests pass |
| 1 | Dynamic scheduling | Complete; tests pass |
| 2 | Drift database package | Next; not started |
| 3 | Flutter app shell | Not started |
| 4 | Live match management | Not started |
| 5 | Expenses and payments UI | Not started |
| 6 | Isometric dashboard and tablet layout | Not started |
| 7 | Statistics and reports | Not started |
| 8 | Backup/restore and reliability | Not started |
| 9 | Optimization and release | Not started |

## Phase 0 — Engine core, rules and billing (complete)

**Scope:** pure Dart models, compatibility matrix and validator, fairness scoring foundation, matchup generation foundation, expense calculator, payment ledger and tests.

**Exit criteria:** engine is Flutter/DB/I/O independent; financial calculations use integer centavos; tests pass.

## Phase 1 — Dynamic scheduling (complete)

**Scope:** arrivals, departures, breaks/returns, partial rescheduling, court-specific regeneration, fairness and scenario tests.

**Exit criteria:** deterministic scheduling; hard compatibility constraints; protected matches; stable diff/hysteresis; tests pass.

## Phase 2 — Drift database package (next)

**Scope:**
1. Create `badminton_queue_db` as a pure Dart package depending on `badminton_queue`, Drift and sqlite3.
2. Define the approved schema and relationships.
3. Add custom SQL partial unique indexes for one in-progress match per court and one locked assignment per player-session.
4. Enable foreign keys and WAL; define versioned, non-destructive migrations.
5. Implement DAOs and repositories.
6. Implement row/domain mappers, including history-derived games, teammate/opponent counts and waiting-time inputs for `SessionState`.
7. Implement transactional, idempotent commands: `startMatch`, `completeMatch`, `cancelMatch`, `confirmMatch`, `applySuggestions`, `setPlayerStatus`, `recordPayment`, `finalizeBilling`.
8. Add session version validation and `cmd_id` deduplication.
9. Add Drift watch streams and DB consistency tests using `NativeDatabase.memory()`.

**Exit criteria:**
- All core tables and constraints exist.
- Transaction rollback and idempotency are tested.
- Stale `applySuggestions` plans are rejected.
- Completion writes history and releases resources atomically.
- Billing finalization uses `ever_present` and is immutable.
- Tests pass using the pure Dart DB test environment.

## Phase 3 — Flutter app shell

Set up Flutter app, Riverpod, GoRouter, Material 3 theme and private database path wiring. Implement session/player CRUD and initial queue UI. Keep feature-first presentation/domain/data boundaries.

## Phase 4 — Live match management

Implement match start/complete/cancel flows, persistent timers, overtime, independent court availability, restart recovery and engine integration through repository commands.

## Phase 5 — Expenses and payments UI

Implement expense entry, combined-vs-per-court rental selection, shuttlecock quantity, live estimate, billing override indicator, early-leaver policy, finalization snapshot, payment recording and balance summaries.

## Phase 6 — Dashboard and visualization

Implement phone dashboard, horizontally paged isometric court cards, waiting strip, upcoming match sheet, court detail actions, tablet two-pane layout and a 2D fallback. Use `CustomPainter` and `RepaintBoundary`; do not put scheduling logic in rendering code.

## Phase 7 — Statistics and reports

Implement session and player statistics from match history and financial summaries. Add local report export when requested.

## Phase 8 — Backup/restore and reliability

Implement automatic local backups, manual export/import, integrity validation, safety backup before restore, migration/recovery tests, storage error handling and clear local-data-loss warnings.

## Phase 9 — Optimization and release

Profile database and UI performance, test Android and iOS, optimize memory/rendering, verify offline operation, complete release preparation and regression testing.

## Working protocol
- Implement one phase at a time; wait for user approval before moving to the next phase.
- Explain major architectural decisions before changing them.
- Preserve working code and avoid unnecessary rewrites.
- Test scheduling, financial and DB edge cases before UI integration.
- Keep implementation guidance compact and prefer complete runnable changes.
- The user's local environment runs Dart tests; Claude's sandbox cannot run Dart. Ask the user to run `dart test` and share failures for diagnosis.
