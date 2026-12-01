# CourtQueue — Progress

**Last updated:** 2026-12-01  
**Source of status:** user-provided approved architecture and decisions document.

## Current status

| Area | Status | Notes |
|---|---|---|
| Phase 0 — Engine core, rules, billing | <span>Complete</span> | Tests pass |
| Phase 1 — Dynamic scheduling | <span>Complete</span> | Tests pass |
| Phase 2 — Drift database layer | <span>Next</span> | Not started |
| Phase 3+ — Flutter app | Not started | Begins after DB package milestone |

## Confirmed project decisions
- Engine package: `badminton_queue`.
- Product/app name: CourtQueue (working name).
- Architecture: `app → db → engine`.
- Single writer: organizer's device only.
- Storage: SQLite via Drift is the permanent source of truth.
- No cloud backend, accounts, authentication, sync, remote APIs or network features unless the product owner explicitly changes scope.
- Billing count: every player Present at any point (`ever_present`); organizer override is allowed and must be indicated.
- Engine is pure Dart and deterministic; DB writes are transactional and enforce invariants.

## Immediate next steps — Phase 2

1. Scaffold `badminton_queue_db` as a pure Dart package.
2. Add Drift/sqlite3 dependencies and code generation setup.
3. Implement tables, foreign keys, indexes and schema version.
4. Implement custom partial unique indexes in migrations.
5. Implement DAOs, repositories and row-to-`SessionState` mapping.
6. Implement transactional commands with `cmd_id` idempotency and session version checks.
7. Implement Drift watch streams.
8. Add in-memory DB tests for constraints, rollback, idempotency, completion/history, payments and immutable billing finalization.

## Important implementation notes
- Use `NativeDatabase.memory()` for DB package tests; the Flutter app provides the real private-storage path.
- Run `dart run build_runner build` after schema changes.
- Do not use destructive migrations.
- `player_game_history` is written only by `completeMatch`.
- `present_player_count` is derived, not stored.
- The engine input mapper must supply waiting time and game/teammate/opponent history from DB records.
- Paused matches are not yet handled in slot projection; keep this limitation visible.
- The scheduled-games scoring term is not yet included.
- One automatic suggestion per player currently limits lookahead.

## Validation checklist

- [ ] `badminton_queue_db` has no Flutter dependency.
- [ ] Foreign keys are enabled and WAL configured.
- [ ] Partial unique indexes enforce locked assignment and one active match per court.
- [ ] All listed repository commands are transactional and idempotent.
- [ ] `applySuggestions` rejects stale session versions.
- [ ] Match completion and history writes are atomic.
- [ ] Payment transactions are append-only; balances/statuses are derived.
- [ ] Billing count uses `ever_present`; override is visible.
- [ ] Billing snapshots are immutable after finalization.
- [ ] Migrations preserve existing data.
- [ ] In-memory DB tests pass.

## Progress update policy
Update this file only when work is actually completed or a decision/status changes. Do not mark a milestone complete based solely on planned work.
