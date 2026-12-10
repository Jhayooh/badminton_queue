# AGENTS.md: CourtQueue

Offline-first Flutter app for recreational badminton doubles: matchup generation, player queue, court scheduling, expense splitting and payment tracking. **All data lives on the device.**

## Read first
- `docs/PRD.md`: full product spec (background).
- `docs/courtqueue_architecture_context.md`: approved decisions and as-built details. **Wins on conflict with the PRD.**
- Read the architecture file before starting any issue that touches scheduling, the database, or billing.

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
- Billing count = players who were Present at any point (`ever_present`); organizer may override. Attendance and billing are separate concepts. `finalizeBilling` writes an immutable snapshot.
- Compatibility rules are **data** (JSON in `scheduling_config`), not code.
- Court visualization: isometric `CustomPainter`, no 3D package. Painter takes a plain view model, never the engine.

## Commands
Run from the package folder you changed.
```
dart pub get
dart analyze
dart test                          # engine and db packages
flutter analyze && flutter test    # app/ (Phase 3+)
dart run build_runner build        # after any Drift schema change (db package)
```
- Run analyze and tests in **every package you touched** before committing. Fix failures. Do not open a PR with failing checks.
- Generated files (`*.g.dart`) **are committed**. After a schema change, run `build_runner` and commit the output.
- In the PR description, paste the commands you ran and their results. If you could not run something, say so explicitly. Never claim code was tested if it was not.

## Git workflow
- **One issue per run.** Read it with `gh issue view <n>`. Do only what it asks. Do not start other issues or the next phase.
- Work on a branch named `issue-<n>-<short-slug>`. Never commit to `main`.
- Small, focused commits. Open a PR with `gh pr create`; include `Closes #<n>`, a summary of what changed, the list of files changed, and the test output.
- **NEVER merge a PR, push to `main`, or force-push.** The user reviews and merges.
- If the issue is ambiguous, or conflicts with this file or the architecture file, stop and comment on the issue instead of guessing.
- Do not edit `AGENTS.md` or `docs/courtqueue_architecture_context.md` unless the issue explicitly says to.

## Conventions
- Plain immutable classes (`final` fields, `const` constructors). No freezed yet.
- Feature-first app structure: `features/<name>/{presentation,domain,data}`.
- Repositories hide Drift; widgets and domain services never run raw SQL.
- Add tests with every behavior change: scheduling scenarios (late arrival, departure, break, early/late finish, simultaneous courts, invalid matchups), financial rounding/payments, DB transactions and constraints.
- **Dependencies:** do not add or upgrade a dependency unless the issue says so. If one seems necessary, ask in the issue first. Never add networking packages (`http`, `dio`, `firebase_*`, `supabase*`, etc.).
- Keep code compact and preserve working code (no unnecessary rewrites). Explain major architectural decisions in the PR before or while changing them.

## Definition of done
Acceptance criteria in the issue are met; analyze is clean; tests pass and cover the new behavior; no new dependencies; no hard rule violated; PR opened, not merged.

## Phases
Work **one phase at a time**. Do not start a later phase's work until the user approves. Update the Status column only when the issue says to.

| Phase | Scope | Status |
|---|---|---|
| 0 | Engine core, rules, ExpenseCalculator, PaymentLedger | done |
| 1 | Dynamic scheduling | done |
| 2 | Drift DB package: tables, indexes, migrations, DAOs, repos, transactional ops, row→SessionState mapper, DB tests | done |
| 3 | App shell: Riverpod, GoRouter, session/player CRUD, queue | done |
| 4 | Live matches: timers, completion, overtime, restart recovery | done |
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