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
- **One issue at a time.** Read it with `gh issue view <n>` and keep the PR within its scope. An owner instruction to pause or limit the run takes precedence over automatic progression.
- If the issue is ambiguous or conflicts with this file or the architecture file, stop and comment on the issue. Edit AGENTS.md or docs/courtqueue_architecture_context.md only when the issue explicitly authorizes that edit. Such an issue may amend the specified rules.
- Never commit to `main`, push directly to `main`, force-push, or bypass branch protection or checks.

### Developer
- Work on a branch named `issue-<n>-<short-slug>` and make small, focused commits. Open a PR against `main` with `gh pr create`. Include `Closes #<n>`, the change summary, the files changed, and the commands and actual results.
- Address blocking findings and provide updated check results for the revised head. Hand off the PR for independent review. The developer must not merge the PR.

### Independent reviewer/tester
- A separate agent from the developer reviews the PR at its full head SHA. Check each linked issue acceptance criterion, the scope, and the applicable tests. Record the reviewed SHA, findings, commands and results, and the approval or blocking decision on the PR.
- Re-review the current head after any new commit, even if GitHub still shows an earlier approval. The reviewer must not merge the PR.

### Merge agent
- A third agent, separate from the developer and reviewer, may merge eligible project PRs through GitHub. Fetch the current full head SHA and verify the PR is open, ready for review, mergeable, and targets `main`.
- Verify that the independent approval names that exact SHA, the linked issue acceptance criteria are covered, and all blocking findings have been resolved and verified.
- Require all four repository CI jobs to pass for that exact SHA, even when GitHub branch protection designates no required checks. The jobs are `Analyze and test (badminton_queue)`, `Analyze and test (badminton_queue_db)`, `Analyze and test (app)`, and `Local-only check`. Require any additional GitHub-mandated checks to pass as well. Pending, missing, failing, or unverifiable required checks block the merge.
- If any gate fails or cannot be verified, record the blocker and head SHA on the PR and leave it unmerged. Wait for pending CI, return changes or conflicts to the developer, request independent review when it is missing or stale, and refer unresolved permissions or policy blockers to the owner. Repeat all gates when the blocker clears. Any new head invalidates the prior verification.
- Use `gh pr merge <pr-number> --match-head-commit <verified-full-head-sha>` with a repository-permitted strategy flag if required. Respect branch protection and any required merge queue. If GitHub rejects the operation or the head changes, stop and verify all gates again before retrying. Confirm GitHub reports the PR as merged before progressing.

### After a confirmed merge
- Verify that the linked issue closed. If it remains open, report the discrepancy and resolve it through the normal issue workflow before advancing.
- Recheck dependent issues and update readiness labels based on merged prerequisites. Mark an issue `ready` only when all its prerequisites are satisfied and remove stale readiness labels when prerequisites remain open. Advance to the next ready issue in the current phase within the owner's authorized scope.
- When all work for the current phase is complete, update its status through a dedicated issue and PR under this same workflow. After that PR merges, proceed to the next documented phase unless the owner paused or narrowed work. If there is no eligible next issue, report the blocker or completed backlog.

## Conventions
- Plain immutable classes (`final` fields, `const` constructors). No freezed yet.
- Feature-first app structure: `features/<name>/{presentation,domain,data}`.
- Repositories hide Drift; widgets and domain services never run raw SQL.
- Add tests with every behavior change: scheduling scenarios (late arrival, departure, break, early/late finish, simultaneous courts, invalid matchups), financial rounding/payments, DB transactions and constraints.
- **Dependencies:** do not add or upgrade a dependency unless the issue says so. If one seems necessary, ask in the issue first. Never add networking packages (`http`, `dio`, `firebase_*`, `supabase*`, etc.).
- Keep code compact and preserve working code (no unnecessary rewrites). Explain major architectural decisions in the PR before or while changing them.

## Definition of done
Developer handoff requires acceptance criteria to be met, applicable analysis and tests to pass, new behavior to have test coverage, and repository rules to be followed. Issue completion requires a confirmed merge by the separate merge agent and verified issue closure.

## Phases
Work **one phase at a time**. Update the Status column through the phase-completion issue and PR, then follow the post-merge progression rules above. This automatic phase advancement rule supersedes the older per-phase owner-approval instruction in docs/plan.md and remains subject to the owner's current scope or pause instructions.

| Phase | Scope | Status |
|---|---|---|
| 0 | Engine core, rules, ExpenseCalculator, PaymentLedger | done |
| 1 | Dynamic scheduling | done |
| 2 | Drift DB package: tables, indexes, migrations, DAOs, repos, transactional ops, row→SessionState mapper, DB tests | done |
| 3 | App shell: Riverpod, GoRouter, session/player CRUD, queue | done |
| 4 | Live matches: timers, completion, overtime, restart recovery | done |
| 5 | Expenses and payments UI, finalization | done |
| 6 | Isometric court, dashboard, tablet layout, drag-and-drop | done |
| 7 | Statistics and reports | |
| 8 | Backup/restore, reliability, migration tests | |
| 9 | Optimization and release | |

## Known engine limitations
1. A player appears in at most one auto suggestion at a time.
2. Scheduled-games term (w3) is not in scoring yet.
3. Paused matches are not handled in slot projection.
4. The engine reads `waitingSince`, game counts and teammate/opponent counts from its input; the DB layer must supply them from `player_game_history`.