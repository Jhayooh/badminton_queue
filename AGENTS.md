# AGENTS.md: CourtQueue

Offline-first Flutter app for recreational badminton doubles: matchup generation, player queue, court scheduling, expense splitting and payment tracking. **All data lives on the device.** Full spec: `Updated_Project_Context` (PRD). Decisions and as-built details: `courtqueue_architecture_context.md` (**wins on conflict**).

## Hard rules (never break)
- **Local-only.** No Supabase, Firebase, cloud, auth, accounts, remote APIs, sync or network features. Do not add `connectivity_plus` or online indicators. Change this only if the user explicitly says so.
- SQLite via **Drift** is the permanent source of truth. SharedPreferences is for simple UI prefs only.
- **No scheduling or financial logic in widgets.** Widgets call notifier methods and watch derived providers.
- Dependency direction: `app → badminton_queue_db → badminton_queue`. Never reverse.
- Money is **integer centavos**. Never use `double` for money.
- Timestamps are **UTC epoch milliseconds**. Timers are computed from stored timestamps (`now − actual_start − paused_total`), never from periodic timers.
- Never silently generate a matchup that violates a hard skill rule. Never auto-complete a match. Never edit completed, in-progress, locked or non-auto matches in the engine.
- Never report "saved" if a write failed. Never silently discard local data. Never do destructive migrations.

## Packages
```
badminton_queue/      pure Dart engine (no Flutter, Drift or I/O)         BUILT, tests pass
badminton_queue_db/   pure Dart: Drift tables, DAOs, repos, mappers       Phase 2 (next)
app/                  Flutter: Riverpod, GoRouter, Material 3 UI          Phase 3+
```
Engine layout (`badminton_queue/lib/src/`): `models/` · `events/` (sealed `SessionEvent`) · `rules/` (CompatibilityMatrix, SkillCompatibilityValidator) · `scoring/` (FairnessScoringEngine) · `scheduling/` (MatchupGenerator, DynamicScheduleManager, SchedulePlan, SchedulingConfig) · `billing/` (ExpenseCalculator, PaymentLedger, formatPeso).

## Core design
- Engine entry point: `SchedulePlan reschedule(SessionState, SessionEvent, SchedulingConfig, DateTime now)`. Pure and deterministic (ties broken by id/key). Partial rescheduling scoped by event.
- Data flow: UI action → use case → repository → Drift transaction → `watch()` streams → `SessionState` → `engine.reschedule` → `applySuggestions` (transaction) → UI.
- Riverpod: one `sessionStateProvider` fed by Drift streams; everything else is a derived read-only provider.
- Every write operation is one Drift transaction taking a `cmd_id` (duplicates are no-ops). `applySuggestions` rejects a stale session `version`.
- DB guards: partial unique indexes (one in-progress match per court; unique `player_session_id WHERE is_locked`).
- Billing count = players who were Present at any point (`ever_present`), organizer may override. Attendance and billing are separate concepts. `finalizeBilling` writes an immutable snapshot.
- Compatibility rules are **data** (JSON in `scheduling_config`), not code.
- Court visualization: isometric `CustomPainter`, no 3D package. Painter takes a plain view model, never the engine.

## Commands
```
dart pub get
dart test                                   # run in each package folder
dart run build_runner build                 # after any Drift schema change (db package)
dart analyze
```
The AI sandbox cannot run Dart. The user runs the commands and reports failures; do not claim code was tested unless the user confirms.

## Conventions
- Plain immutable classes (`final` fields, `const` constructors). No freezed yet.
- Feature-first app structure: `features/<name>/{presentation,domain,data}`.
- Repositories hide Drift; widgets and domain services never run raw SQL.
- Add tests with every behavior change: scheduling scenarios (late arrival, departure, break, early/late finish, simultaneous courts, invalid matchups), financial rounding/payments, DB transactions and constraints.
- Keep code compact, avoid new dependencies, verify package versions before pinning, preserve working code (no unnecessary rewrites).
- Prefer complete runnable files over fragments. State which files you will create or modify before large changes.

## Workflow
Work **one phase at a time** and wait for the user's approval before starting the next. Explain major architectural decisions before changing them.

| Phase | Scope | Status |
|---|---|---|
| 0 | Engine core, rules, ExpenseCalculator, PaymentLedger | done |
| 1 | Dynamic scheduling | done |
| 2 | Drift DB package: tables, indexes, migrations, DAOs, repos, transactional ops, row→SessionState mapper, DB tests | next |
| 3 | App shell: Riverpod, GoRouter, session/player CRUD, queue | |
| 4 | Live matches: timers, completion, overtime, restart recovery | |
| 5 | Expenses and payments UI, finalization | |
| 6 | Isometric court, dashboard, tablet layout, drag-and-drop | |
| 7 | Statistics and reports | |
| 8 | Backup/restore, reliability, migration tests | |
| 9 | Optimization and release | |

## Known engine limitations
1. A player appears in at most one auto suggestion at a time.
2. Scheduled-games term (w3) is not in scoring yet.
3. Paused matches are not handled in slot projection.
4. The engine reads `waitingSince`, game counts and teammate/opponent counts from its input; the DB layer must supply them from `player_game_history`.
