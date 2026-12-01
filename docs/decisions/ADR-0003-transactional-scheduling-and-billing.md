# ADR-0003: Transactional scheduling persistence and immutable billing

- **Status:** Accepted
- **Date:** 2026-12-01 (documentation date; decision supplied as already approved)

## Context
Scheduling may run against a state snapshot while user actions or other court events occur. Retries/double taps can duplicate operations. Attendance can change after a player has already incurred an obligation.

## Decision
1. Scheduling runs in pure Dart and returns a `SchedulePlan`; it never writes to storage.
2. Repository commands persist changes in Drift transactions.
3. Every command accepts a unique `cmd_id`; duplicates are no-ops.
4. Session `version` is checked when applying a plan; stale plans are rejected.
5. Partial unique indexes provide final DB-level protection against overlapping locked assignments and multiple in-progress matches on a court.
6. `player_game_history` is written only by `completeMatch`.
7. Automatic billing count is `ever_present`, not end-of-session attendance. Organizer override is permitted and indicated.
8. Payment transactions are append-only; balances and payment status are derived.
9. Finalized billing snapshots are immutable. Corrections require explicit adjustment entries.

## Consequences
- A failed transaction must be surfaced as a failure; UI must not claim the operation was saved.
- Completion, history, resource release and event logging succeed or fail together.
- Attendance changes cannot silently rewrite finalized obligations.
- DB consistency remains authoritative even when engine validation has already run.
