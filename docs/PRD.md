# CourtQueue — Product Requirements Document

**Product:** CourtQueue (working name)  
**Platforms:** Android and iOS  
**Primary user:** Game organizer  
**Operating model:** One organizer, one device, fully offline  
**Primary currency:** Philippine Peso (₱)

## 1. Product overview

CourtQueue is a mobile application for organizing recreational doubles badminton sessions. It helps an organizer manage players, attendance, skill-compatible matchups, independent courts, queues, match history, session statistics, expenses and payments.

The product is an event-driven scheduling system, not merely a fixed timetable generator. It should react to arrivals, departures, breaks, court changes and match completion while preserving completed, active and organizer-protected matches.

## 2. Problem and product goals

The organizer should spend less time deciding:
- Who plays next and on which court.
- Which players can form compatible teams and opponents.
- How to account for skill balance, games played, waiting time and repeat pairings.
- How to respond to late arrivals, early departures, breaks and different match durations.
- How to divide session expenses and track outstanding payments.

### Goals
1. Generate valid, reasonably fair doubles matchups.
2. Maintain a live queue and independent court timelines.
3. Adapt only the affected part of the schedule when possible.
4. Preserve match history and recover active sessions after app/device interruption.
5. Calculate and finalize expenses and payments reliably.
6. Keep all core functionality available without internet access.

### Non-goals
- Multi-user collaboration or simultaneous writers.
- Player accounts, online authentication or account registration.
- Cloud databases, backend servers, remote APIs or synchronization.
- Server-side scheduling or internet-dependent timers.
- Payment processing or online collection.
- Full 3D rendering as a requirement; a lightweight isometric/pseudo-3D view with a 2D fallback is acceptable.

## 3. Users and permissions

The initial product has one operational role: the organizer, who controls the app on their device. Players are represented as local records and do not need app accounts.

The organizer can create sessions, manage players and attendance, configure courts and rules, confirm or edit matchups, start/complete matches, enter expenses, record payments, finalize billing and manage backups.

## 4. Core product principles

- **Local source of truth:** SQLite through Drift is the permanent store.
- **Single writer:** only the organizer's device writes session data.
- **Engine isolation:** scheduling is pure Dart and independent of Flutter and persistence.
- **Hard constraints before optimization:** never recommend a matchup that violates hard rules.
- **Event-driven updates:** regenerate only affected automatic suggestions.
- **Preserve human intent:** completed, in-progress, confirmed, locked and manual matches are protected as specified by the scheduling contract.
- **Financial integrity:** use integer centavos, append-only payment transactions and immutable finalized billing snapshots.
- **Honest persistence:** never report a write as saved if its transaction failed.

## 5. Feature scope

### 5.1 Players and attendance
- Create and edit local player profiles.
- Store name, optional avatar path and skill level.
- Track per-session attendance and expected/actual arrival and departure.
- Support Present, Waiting, Playing, Break and Departed states as appropriate to the session model.
- Support temporary breaks and return; a return restarts the waiting clock at the return time.
- Track expected departure times and warn when a projected match may exceed availability.

### 5.2 Sessions and courts
- Create and manage sessions, planned end time and default match duration.
- Configure courts and mark courts operational/unavailable.
- Maintain independent queues and timelines per court.
- Allow the session to be extended.
- Keep active sessions recoverable from persisted timestamps and state.

### 5.3 Matchups and queue
- Generate doubles matches with exactly four players.
- Apply configurable skill compatibility rules and fairness scoring.
- Show waiting players with skill, games played, scheduled games, waiting time, attendance and expected departure.
- Allow manual matchup creation/editing and organizer confirmation.
- Preserve protected matches during automatic rescheduling.
- Explain when no valid matchup can be generated and provide alternatives.

### 5.4 Live match management
- Start, pause/resume where supported, complete and cancel matches.
- Track actual start/end and paused duration using timestamps, not a periodic timer as source of truth.
- Keep overtime matches in progress; do not auto-complete them.
- On match completion, record player game history, release the court and players, and trigger scheduling for that court.
- Simultaneous completion operations must serialize safely.

### 5.5 Statistics and reports
Show session totals including matches, session duration, playing time, average match duration, matches per court, games per player, playing time per player, average waiting time, teammate/opponent combinations and financial summaries. Reports are generated from local records and may be exported on request.

### 5.6 Expenses and billing
Inputs include combined court rental or per-court rental (one source only), shuttlecock unit price and quantity. Total expense is divided among the billing participants using integer centavos and largest-remainder allocation so shares sum exactly to the total.

**Authoritative billing rule:** the automatic billing count is the number of players who were Present at any point in the session (`ever_present`), not merely those still present at the end. The organizer may override this count; the UI must indicate the override. Attendance changes must not silently reduce confirmed obligations.

Support per-player early-leaver policies: full charge, waive or custom amount. Live estimates may update, but finalized billing snapshots are immutable. Corrections require explicit adjustment entries.

### 5.7 Payments
- Track amount due and append-only payment transactions.
- Derive Unpaid, Partially Paid and Paid status and remaining balance.
- Record partial and full payments and show collected totals and outstanding balances.
- Payment status must never influence match scheduling.
- Prevent duplicate payment recording and preserve finalized records.

### 5.8 Local backup and restore
- Support automatic local backups and manual create/export/import/restore.
- Store private backups in an application-private directory; allow user-selected export locations through platform facilities.
- Validate schema version, file integrity, required tables and relationships before restore.
- Create a safety backup before replacing current data.
- Never overwrite a working database with an invalid backup.
- Clearly warn that uninstall, device loss or device damage can destroy private local data; local backup is not cloud disaster protection.

## 6. Scheduling requirements

### Hard constraints
- Exactly four players per doubles match.
- No player assigned to overlapping matches.
- Only present and available players may enter a new match.
- A playing player cannot be assigned elsewhere.
- Skill compatibility rules must be followed.
- Only operational courts may receive new matches.
- Completed and in-progress matches cannot be automatically changed.
- Confirmed/locked matches are preserved unless the organizer explicitly changes them.

### Soft objectives
Optimize completed-game balance first, then scheduled games, waiting time, consecutive games, repeat teammates/opponents, team strength, expected availability and schedule stability.

### Event response
Events include initial schedule, arrival, return, unavailability/break/departure, expected-departure changes, court changes, manual changes, match completion/cancellation and court becoming free.

The approved engine contract scopes regeneration:
- Initial schedule, arrival, return, court changes and manual change: all automatic suggestions.
- Player unavailable or expected departure changed: automatic suggestions containing that player, plus flags on protected matches.
- Court freed: automatic suggestions on that court only.

A player departing while playing does not cause the engine to edit the active match. The organizer chooses whether the player finishes or leaves immediately. Overtime keeps the court and players locked.

## 7. Dashboard and navigation

### Phone dashboard
1. Session top bar, clock, planned end/Extend and counters.
2. Horizontally paged isometric court cards with player initials, status and green/yellow/red timer states.
3. Waiting queue strip sorted by priority.
4. Upcoming matches in a bottom sheet, with drag-and-drop and tap-based alternatives.
5. Expense summary/chip.

Selecting a court opens actions such as edit/swap/start/complete/history. Tablet layout uses courts on one pane and queue/upcoming matches on the other.

Recommended bottom navigation: Dashboard, Players, Queue, Expenses, Settings. Settings exposes local database status, last backup and export/restore; do not show online/sync indicators.

## 8. UX and accessibility
The interface should be minimal, modern, responsive and usable beside a court. Use neutral surfaces, clear status colors, consistent skill indicators, accessible typography, generous spacing and large touch targets. Bottom sheets and compact dialogs are preferred for live operations. Every important drag interaction must also have a tap-based alternative.

## 9. Acceptance criteria

A release candidate must demonstrate:
- Core workflows work in airplane mode with no network dependency.
- A session, player, court and match survive app closure and device restart.
- Engine output is deterministic for the same state, event, configuration and time.
- Invalid skill combinations and overlapping player assignments are rejected.
- Completed, in-progress, locked and non-automatic matches are not silently rewritten.
- Court-freed events refill only the affected court.
- Match completion updates history and releases players/court atomically.
- `ever_present` determines automatic billing count; override is visible.
- Centavo allocation sums exactly to total expenses.
- Payments are append-only and derived balances/statuses remain consistent.
- Finalized billing snapshots do not change after later attendance edits.
- Invalid backups cannot replace the working database.
- Database migrations preserve existing session history.

## 10. Known limitations and deferred improvements
- At most one automatic suggestion per player at a time currently limits lookahead when many players are waiting.
- The scheduled-games scoring term is not yet included; it is currently less relevant under the one-suggestion limitation.
- Paused matches are not yet handled in slot projection.
- Engine fairness/history inputs must be assembled by the DB layer from persisted match history.
- Current scope is single-device and single-writer; multi-device collaboration is explicitly out of scope.
