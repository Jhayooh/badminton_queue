# CourtQueue — Technology Stack

Package versions are intentionally not pinned here. Verify current stable versions and compatibility when adding dependencies.

## 1. Approved stack

| Area | Technology | Responsibility |
|---|---|---|
| Mobile framework | Flutter | Android/iOS application |
| Language | Dart | App, engine and DB package |
| UI | Flutter Material 3 | UI foundation and customized design system |
| State | Riverpod (`flutter_riverpod`, annotations/generator as needed) | Reactive state and use-case orchestration |
| Navigation | GoRouter | App navigation |
| Local database | SQLite | Permanent source of truth |
| DB integration | Drift | Typed schema, queries, migrations, streams and transactions |
| SQLite runtime | `sqlite3` (and app-side `drift_flutter` or `sqlite3_flutter_libs` as appropriate) | Database runtime |
| DB code generation | `drift_dev`, `build_runner` | Drift generated code |
| App storage paths | `path_provider` | Application-private DB/backup paths |
| Preferences | `shared_preferences` | Small UI preferences only |
| Backup file selection/share | `file_picker`, `share_plus` | User-directed import/export |
| Formatting | `intl` | Dates and currency presentation |
| IDs | `uuid` | UUID text identifiers |
| Screen behavior | `wakelock_plus` | Optional keep-awake during active session |
| Immutable models | Plain immutable Dart classes initially; Freezed may be added later | Domain model immutability |
| Visualization | `CustomPainter` | Lightweight isometric/pseudo-3D court; 2D fallback |
| Testing | `test`, Flutter tests, `mocktail`, `fake_async` as needed | Unit, DB and widget testing |

## 2. Package dependency rules

- `badminton_queue`: pure Dart; no Flutter, Drift, SQLite or I/O.
- `badminton_queue_db`: pure Dart; depends on engine, Drift and sqlite3.
- `app`: Flutter; depends on both packages.

Strict direction: `app → db → engine`. Never reverse it.

## 3. Package responsibilities

### Engine
Models, events, compatibility matrix and validator, fairness scoring, matchup generation, dynamic schedule manager, expense calculator, payment ledger and peso formatting.

### DB
Drift tables, DAOs, repositories, row-to-domain mappers, migrations, partial unique indexes, idempotent transactional operations and watchable queries.

### App
Feature-first Flutter UI, Riverpod providers/notifiers, GoRouter, Material 3 theme, private storage path setup, dashboard and visualization, backup/import UX.

## 4. Preferences vs relational data

Use SharedPreferences only for small preferences such as theme, last selected tab, default match duration and dashboard display settings. Player profiles, sessions, attendance, matches, history, expenses, billing and payments belong in SQLite.

## 5. Code generation

After Drift schema changes, run:

```bash
dart run build_runner build
```

Use versioned migrations and test each supported migration path. Do not use destructive resets to resolve schema changes.

## 6. Testing dependencies and environments

- Engine: `dart test`, deterministic fixtures.
- DB: `dart test` with `NativeDatabase.memory()`.
- App: Flutter unit/widget/integration tests.
- Useful test helpers: `mocktail`, `fake_async` where appropriate.

The Flutter app provides the real private database file path. The pure Dart DB package must not depend on Flutter path APIs.

## 7. Explicit exclusions

Do not add Supabase, Firebase, cloud databases, remote authentication, remote APIs, backend servers, online synchronization, cloud scheduling, connectivity-dependent behavior or a 3D package without an explicit product requirement change. No network is required for core operation.
