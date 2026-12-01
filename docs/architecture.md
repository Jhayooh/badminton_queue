# CourtQueue — Architecture

## 1. Architectural overview

CourtQueue uses a layered, local-only architecture:

```text
Flutter app
  ├─ presentation (screens, widgets)
  ├─ application (use cases, Riverpod providers/notifiers)
  └─ app composition (router, theme, storage paths)
          │ depends on
          ▼
badminton_queue_db
  ├─ Drift tables and migrations
  ├─ DAOs and repositories
  ├─ row/domain mappers
  └─ transactional commands and reactive queries
          │ depends on
          ▼
badminton_queue
  ├─ immutable domain models
  ├─ events and rules
  ├─ compatibility validation
  ├─ fairness scoring
  ├─ dynamic scheduling
  └─ expense and payment calculations
```

Dependency direction is strictly `app → db → engine`. The engine has no Flutter, Drift, database, filesystem or I/O dependency. The DB package is pure Dart and can be tested with `dart test` using `NativeDatabase.memory()`. The Flutter app supplies the real private-storage database path.

## 2. Package boundaries

### `badminton_queue/` — built
Pure Dart engine. Contains models, sealed session events, compatibility rules/validator, fairness scoring, matchup generation, dynamic scheduling, schedule plans, expense calculator, payment ledger and peso formatting.

### `badminton_queue_db/` — Phase 2, not started
Pure Dart Drift/SQLite package. Contains tables, custom indexes/migrations, DAOs, repositories, mappers, transaction commands and database consistency tests. Depends on the engine, Drift and sqlite3.

### `app/` — Phase 3+
Flutter application. Contains feature-first UI and application orchestration using Riverpod and GoRouter. Depends on both packages. The app is responsible for obtaining the application-private database path and wiring providers.

## 3. Runtime data flow

```text
User action
  → application use case/notifier
  → repository command
  → Drift transaction (validate + persist + append event)
  → Drift watch() streams
  → session state/provider
  → engine.reschedule(state, event, config, now)
  → applySuggestions(sessionVersion, plan) transaction
  → updated streams/providers
  → UI
```

The engine returns a plan; it does not write to the database. The DB layer maps persisted rows and match history into the immutable `SessionState` input expected by the engine.

## 4. State management

Use one authoritative `sessionStateProvider` fed by Drift streams. Other UI state—queue, court views, statistics, expense estimate, billing count and payment summary—must be derived read-only providers.

Widgets watch providers and call notifier/use-case methods. They must not contain scheduling, compatibility, financial or raw SQL logic. Avoid parallel mutable copies of database state.

## 5. Persistence model

### Conventions
- IDs: UUID text.
- Timestamps: UTC epoch milliseconds.
- Money: integer centavos.
- Foreign keys enabled.
- SQLite WAL mode.
- Versioned migrations; never destructive-reset user data.
- Backups are files in application-private storage.

### Core tables
| Table | Purpose |
|---|---|
| `players` | Reusable local player profiles |
| `sessions` | Session lifecycle, timing, status and version |
| `player_sessions` | Per-session attendance, availability and `ever_present` |
| `courts` | Session courts and operational status |
| `matches` | Suggested/confirmed/ready/in-progress/completed/cancelled matches |
| `match_players` | Player-session membership, team and lock state |
| `player_game_history` | Source of truth written only by `completeMatch` |
| `session_events` | Append-only event/audit log and command idempotency |
| `scheduling_config` | Session compatibility rules and fairness weights |
| `session_expenses`, `court_expenses` | Expense inputs |
| `billing_members` | Included status and per-player charge policy |
| `billing_snapshots` | Immutable finalized totals and per-player dues |
| `player_payments`, `payment_transactions` | Due records and append-only payment history |
| `app_settings` | Small application preferences |

`present_player_count` is derived, not stored. Game counts and teammate/opponent counts are queries or views over `player_game_history`.

### Match states and locking
Match statuses: `suggested`, `confirmed`, `ready`, `in_progress`, `completed`, `cancelled`. Origins: `auto`, `confirmed`, `manual`. `is_locked` covers confirmed/ready/in-progress/manual matches.

Custom SQL partial unique indexes enforce:
- At most one in-progress match per court.
- A player-session assignment can be locked in at most one match (`UNIQUE player_session_id WHERE is_locked`).

The database is the final integrity boundary even when the engine validates first.

## 6. Transactional repository commands

Each operation is one Drift transaction and accepts a `cmd_id`; duplicate command IDs are no-ops:
- `startMatch`
- `completeMatch`
- `cancelMatch`
- `confirmMatch`
- `applySuggestions(sessionVersion, plan)`
- `setPlayerStatus`
- `recordPayment`
- `finalizeBilling`

`applySuggestions` rejects stale session versions. Use session versioning and command IDs to protect against stale engine output, double taps and retries. Never show a successful-save state before the transaction commits.

### Completion transaction
`completeMatch` validates the active match, records end time/duration, marks it completed, writes player game history, releases court/player assignments and records the session event atomically. History is written only here.

### Payment transaction
Record payment transactions append-only and derive balance/status from due and transactions. Payment writes are idempotent and do not affect scheduling.

### Billing finalization
Use `ever_present` as the automatic participant set, apply organizer overrides and per-player policies, then write an immutable billing snapshot. Subsequent attendance edits cannot mutate it; corrections are explicit adjustment entries.

## 7. Scheduling engine contract

The engine API is conceptually:

```dart
SchedulePlan reschedule(
  SessionState state,
  SessionEvent event,
  SchedulingConfig config,
  DateTime now,
)
```

It must be pure and deterministic; ties are broken by stable IDs/keys.

### Pipeline
1. Scope work based on event.
2. Build the pool from Present/Waiting players not in surviving open matches.
3. Create slots from operational courts and open queue depths (default lookahead 2).
4. Generate candidates from top-K 10 players by priority, widening to 16 if no valid candidate; evaluate three team splits per four-player set.
5. Hard-filter through `SkillCompatibilityValidator`.
6. Score valid candidates.
7. Beam search (width 3), preferring to fill more slots.
8. Diff with hysteresis; unchanged suggestions are not removed or rewritten.
9. Return upserts, removals, flags and explanations.

### Protected records
Never edit completed, in-progress, locked, or any match that is not both `origin=auto` and `status=suggested`. If a locked match contains an unavailable player, flag it and offer a replacement suggestion; do not rewrite the locked match.

### Event scoping
| Event | Regeneration scope |
|---|---|
| InitialSchedule, PlayerArrived, PlayerReturned, CourtsChanged, ManualChange | All automatic suggestions |
| PlayerUnavailable, ExpectedDepartureChanged | Automatic suggestions containing that player; flags on locked/active matches |
| CourtFreed(courtId) | Automatic suggestions on that court only |

Departure while playing never edits the active match. The organizer decides whether the player finishes or leaves immediately. `leavingAfterMatch` raises no flag. Return resets `waitingSince` to return time. Expected departure before projected end is a warning only. Fewer than four eligible players or no compatible matchup yields no suggestion plus an explanation. Overtime remains in progress and locked; projected slot start becomes now; never auto-complete.

### Independent courts and time
Each court has its own queue depth and timeline. Early completion emits `CourtFreed` and refills only that court. Elapsed time is `now - actual_start - paused_total`; do not rely on periodic timers. DB transactions serialize simultaneous completions.

## 8. Skill compatibility and fairness

Compatibility is data in `scheduling_config` JSON. Team type is a sorted level pair, e.g. `1-3`. Rules include `allowedTeamTypes`, explicit team-vs-team verdicts (`allowed`, `needsApproval`, `forbidden`), `maxStrengthDiff=1` and `maxIntraTeamGap=2`.

Seed rules:
- Same-type matchups allowed.
- `(1,3)` vs `(2,2)` allowed.
- Teams with intra-team gap greater than 2 (e.g. Beginner + Advanced) forbidden.
- Other matchups need approval when strength differs by at most 1; otherwise forbidden.
- Equal team totals alone do not establish compatibility.
- Needs-approval candidates may be offered with penalty and warning.

Lower cost is better:

`strengthImbalance(3) + needsApproval(4) − mean(playerPriority) + repeatTeammate(1) + repeatOpponent(0.5) + playMinutesGap(0.3) + departureRisk(2) − keepExisting(1 when unchanged)`

Priority:
`gamesDeficit(2) × clamp(avgGames − games, ±catchUpCap=3) + waitTime(1) × min(waitMin,30)/10 − consecutiveGames(1.5) × n`

Averages include players still in the session; departed players are ignored. Completed games are primary; play minutes are secondary. All weights live in `FairnessWeights`.

## 9. Expense and payment calculation

Use integer centavos. Total is court total plus shuttlecock unit price times quantity. Court rental must come from exactly one source: combined rental or per-court rental. Divide shares using largest remainder in stable player order; first remainder players receive one extra centavo so allocations sum exactly to total. Optional round-up-to-peso reports surplus. `isOverridden` identifies a manually overridden billing count.

The `PaymentLedger` derives Unpaid/Partial/Paid and balance from due and append-only transactions. Payments never affect scheduling.

## 10. Visualization boundary

Court views receive plain view-model data and never call the engine. Use one `CustomPainter` per court and a `RepaintBoundary` around each. A 2D fallback must implement the same view interface. Visualization is presentation only; scheduling and match state remain in engine/database layers.

## 11. Reliability and threat controls

| Risk | Mitigation |
|---|---|
| Double taps/retries | `cmd_id` idempotency and transactions |
| Stale engine output | Session version check in `applySuggestions` |
| Duplicate player assignment | Partial unique indexes and transaction validation |
| Suggestion churn | Hysteresis and protected matches |
| Greedy scheduling | Beam search and windowed candidate pool |
| Timer drift/background kill | Persisted timestamps and duration arithmetic |
| Data loss/device loss | Automatic local backups, export/import and clear limitation warning |
| Interrupted migration/restore | Safety backup, validation and non-destructive migration |
| Fairness regressions | Deterministic engine and scenario fixtures |
| No valid match | Explicit explanation and alternatives |

## 12. Known technical limitations
- Only one automatic suggestion per player at a time limits lookahead.
- Scheduled-games scoring term is not yet used.
- Paused matches are not yet included in slot projection.
- DB mapper must supply waiting time and game/teammate/opponent history from persisted records.
