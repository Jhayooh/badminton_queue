import 'package:drift/drift.dart';

import 'src/session_types.dart';

export 'package:badminton_queue/badminton_queue.dart' show SessionState;

export 'src/player_repository.dart';
export 'src/session_repository.dart';
export 'src/session_types.dart';

part 'badminton_queue_db.g.dart';

class Players extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get avatarPath => text().nullable()();
  IntColumn get skillLevel => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (skill_level BETWEEN 1 AND 4)'];
}

@DataClassName('AppliedPlayerProfileCommand')
class PlayerProfileCommands extends Table {
  TextColumn get cmdId => text()();

  @override
  Set<Column<Object>> get primaryKey => {cmdId};
}

class AppliedCommands extends Table {
  TextColumn get cmdId => text()();

  @override
  Set<Column<Object>> get primaryKey => {cmdId};
}

class Sessions extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get status => textEnum<SessionStatus>()();
  IntColumn get plannedStartAt => integer()();
  IntColumn get plannedEndAt => integer()();
  IntColumn get actualStartAt => integer().nullable()();
  IntColumn get actualEndAt => integer().nullable()();
  IntColumn get defaultMatchDurationMinutes => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (default_match_duration_minutes > 0)',
    'CHECK (planned_end_at > planned_start_at)',
    'CHECK (actual_end_at IS NULL OR '
        '(actual_start_at IS NOT NULL AND actual_end_at >= actual_start_at))',
  ];
}

class PlayerSessions extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(Sessions, #id)();
  TextColumn get playerId =>
      text().references(Players, #id, onDelete: KeyAction.restrict)();
  TextColumn get status => textEnum<AttendanceStatus>()();
  IntColumn get expectedArrivalAt => integer().nullable()();
  IntColumn get expectedDepartureAt => integer().nullable()();
  IntColumn get actualArrivalAt => integer().nullable()();
  IntColumn get actualDepartureAt => integer().nullable()();
  IntColumn get waitingSince => integer().nullable()();
  BoolColumn get everPresent => boolean().withDefault(const Constant(false))();
  IntColumn get removedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {sessionId, playerId},
  ];
}

class SessionEvents extends Table {
  TextColumn get cmdId => text()();
  TextColumn get sessionId => text().references(Sessions, #id)();
  TextColumn get kind => textEnum<SessionCommandKind>()();
  IntColumn get occurredAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {cmdId};
}

@DriftDatabase(
  tables: [
    Players,
    PlayerProfileCommands,
    AppliedCommands,
    Sessions,
    PlayerSessions,
    SessionEvents,
  ],
)
class CourtQueueDatabase extends _$CourtQueueDatabase {
  CourtQueueDatabase(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) => transaction(() async {
      if (from < 2) await migrator.createTable(playerProfileCommands);
      if (from < 3) {
        await migrator.createTable(sessions);
        await migrator.createTable(playerSessions);
        await migrator.createTable(sessionEvents);
      }
      if (from < 4) {
        await migrator.createTable(appliedCommands);
        await customStatement('''
          INSERT INTO applied_commands (cmd_id)
          SELECT cmd_id FROM player_profile_commands
          UNION SELECT cmd_id FROM session_events
        ''');
      }
      if (from == 3) {
        // Preserve existing rows while enforcing the new constraint on writes.
        await _protectLegacySessionTiming('insert', 'INSERT');
        await _protectLegacySessionTiming(
          'update',
          'UPDATE OF actual_start_at, actual_end_at',
        );
      }
    }),
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
    },
  );

  Future<void> _protectLegacySessionTiming(String name, String operation) =>
      customStatement('''
      CREATE TRIGGER sessions_require_actual_start_on_$name
      BEFORE $operation ON sessions
      WHEN NEW.actual_end_at IS NOT NULL AND NEW.actual_start_at IS NULL
      BEGIN
        SELECT RAISE(ABORT, 'Actual end requires an actual start');
      END
    ''');
}
