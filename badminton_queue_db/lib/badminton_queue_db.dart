import 'package:badminton_queue/badminton_queue.dart'
    show MatchOrigin, MatchStatus, SchedulingConfig;
import 'package:drift/drift.dart';

import 'src/scheduling_config_json.dart';
import 'src/session_types.dart';

export 'package:badminton_queue/badminton_queue.dart'
    show
        CompatibilityMatrix,
        FairnessWeights,
        formatPeso,
        MatchOrigin,
        MatchStatus,
        MatchValidation,
        PaymentStatus,
        SchedulingConfig,
        SessionState,
        SkillLevel;

export 'src/manual_match_validation.dart';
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
  IntColumn get billingCountOverride => integer().nullable().customConstraint(
    'NULL CHECK (billing_count_override > 0)',
  )();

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

@DataClassName('SchedulingConfigRow')
class SchedulingConfigs extends Table {
  @override
  String get tableName => 'scheduling_config';

  TextColumn get sessionId => text().references(Sessions, #id)();
  TextColumn get configJson => text()();
  IntColumn get compatibilityRevision =>
      integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {sessionId};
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
  TextColumn get matchId => text().nullable().references(Matches, #id)();

  @override
  Set<Column<Object>> get primaryKey => {cmdId};
}

@DataClassName('CourtRow')
class Courts extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(Sessions, #id)();
  IntColumn get number => integer()();
  BoolColumn get isOperational => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {sessionId, id},
  ];
}

class SessionExpenses extends Table {
  TextColumn get sessionId => text().references(Sessions, #id)();
  IntColumn get combinedRentalCentavos => integer().nullable()();
  IntColumn get shuttleUnitPriceCentavos => integer()();
  IntColumn get shuttleQuantity => integer()();

  @override
  Set<Column<Object>> get primaryKey => {sessionId};

  @override
  List<String> get customConstraints => [
    'CHECK (combined_rental_centavos >= 0)',
    'CHECK (shuttle_unit_price_centavos >= 0 AND shuttle_quantity >= 0)',
  ];
}

class CourtExpenses extends Table {
  TextColumn get sessionId => text().references(SessionExpenses, #sessionId)();
  TextColumn get courtId => text()();
  IntColumn get rentalCentavos => integer()();

  @override
  Set<Column<Object>> get primaryKey => {sessionId, courtId};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (session_id, court_id) REFERENCES courts (session_id, id)',
    'CHECK (rental_centavos >= 0)',
  ];
}

class MatchStatusConverter extends TypeConverter<MatchStatus, String> {
  const MatchStatusConverter();

  @override
  MatchStatus fromSql(String fromDb) => fromDb == 'in_progress'
      ? MatchStatus.inProgress
      : MatchStatus.values.byName(fromDb);

  @override
  String toSql(MatchStatus value) =>
      value == MatchStatus.inProgress ? 'in_progress' : value.name;
}

@DataClassName('MatchRow')
@TableIndex.sql('''
CREATE UNIQUE INDEX one_in_progress_match_per_court ON matches (court_id)
WHERE status = 'in_progress'
''')
class Matches extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(Sessions, #id)();
  TextColumn get courtId => text().nullable()();
  TextColumn get status => text().map(const MatchStatusConverter())();
  TextColumn get origin => textEnum<MatchOrigin>()();
  IntColumn get queuePosition => integer().withDefault(const Constant(0))();
  IntColumn get expectedDurationSec => integer()();
  IntColumn get actualStartAt => integer().nullable()();
  IntColumn get actualEndAt => integer().nullable()();
  IntColumn get pausedAt => integer().nullable()();
  IntColumn get pausedTotalMs => integer().withDefault(const Constant(0))();
  IntColumn get playedDurationMs => integer().nullable().customConstraint(
    'CHECK (played_duration_ms >= 0)',
  )();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (session_id, court_id) REFERENCES courts (session_id, id)',
    "CHECK (status IN ('suggested', 'confirmed', 'ready', 'in_progress', "
        "'completed', 'cancelled'))",
    "CHECK (status <> 'in_progress' OR "
        '(court_id IS NOT NULL AND actual_start_at IS NOT NULL))',
    "CHECK (origin IN ('auto', 'confirmed', 'manual'))",
    'CHECK (queue_position >= 0 AND expected_duration_sec > 0)',
    'CHECK (paused_total_ms >= 0)',
    'CHECK (actual_end_at IS NULL OR '
        '(actual_start_at IS NOT NULL AND actual_end_at >= actual_start_at))',
    'CHECK (paused_at IS NULL OR (actual_start_at IS NOT NULL AND '
        'paused_at >= actual_start_at AND actual_end_at IS NULL))',
  ];
}

enum MatchTeam { a, b }

@TableIndex.sql('''
CREATE UNIQUE INDEX one_locked_assignment_per_player_session
ON match_players (player_session_id) WHERE is_locked = 1
''')
class MatchPlayers extends Table {
  TextColumn get matchId => text().references(Matches, #id)();
  TextColumn get playerSessionId => text().references(PlayerSessions, #id)();
  TextColumn get team => textEnum<MatchTeam>()();
  BoolColumn get isLocked => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {matchId, playerSessionId};

  @override
  List<String> get customConstraints => ["CHECK (team IN ('a', 'b'))"];
}

class PlayerGameHistory extends Table {
  TextColumn get matchId => text().references(Matches, #id)();
  TextColumn get playerSessionId => text().references(PlayerSessions, #id)();
  TextColumn get team => textEnum<MatchTeam>()();

  @override
  Set<Column<Object>> get primaryKey => {matchId, playerSessionId};

  @override
  List<String> get customConstraints => ["CHECK (team IN ('a', 'b'))"];
}

class BillingMembers extends Table {
  TextColumn get playerSessionId => text().references(PlayerSessions, #id)();
  TextColumn get policy => textEnum<EarlyLeaverPolicy>()();
  IntColumn get customCentavos => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {playerSessionId};

  @override
  List<String> get customConstraints => [
    "CHECK ((policy = 'custom' AND custom_centavos IS NOT NULL "
        "AND typeof(custom_centavos) = 'integer' AND custom_centavos >= 0) "
        "OR (policy IN ('full', 'waive') AND custom_centavos IS NULL))",
  ];
}

class BillingSnapshots extends Table {
  TextColumn get sessionId => text().references(Sessions, #id)();
  IntColumn get finalizedAt => integer()();
  IntColumn get courtTotal => integer()();
  IntColumn get shuttleTotal => integer()();
  IntColumn get expenseTotal => integer()();
  IntColumn get billingCount => integer()();
  IntColumn get billingCountOverride => integer().nullable()();
  // Several individually valid custom charges can exceed SQLite's int range.
  TextColumn get adjustedTotalCentavos => text()();
  TextColumn get shortfallCentavos => text()();
  TextColumn get surplusCentavos => text()();
  TextColumn get duesJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {sessionId};
}

@TableIndex(name: 'payment_transactions_session', columns: {#sessionId})
class PaymentTransactions extends Table {
  TextColumn get cmdId => text().references(AppliedCommands, #cmdId)();
  TextColumn get sessionId => text().references(BillingSnapshots, #sessionId)();
  TextColumn get membershipId => text()();
  IntColumn get amountCentavos => integer()();
  IntColumn get recordedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {cmdId};

  @override
  List<String> get customConstraints => [
    "CHECK (typeof(amount_centavos) = 'integer' AND amount_centavos > 0)",
  ];
}

@DriftDatabase(
  include: {
    'src/rental_guards.drift',
    'src/match_assignment_guards.drift',
    'src/billing_snapshot_guards.drift',
    'src/payment_transaction_guards.drift',
  },
  tables: [
    Players,
    PlayerProfileCommands,
    AppliedCommands,
    Sessions,
    PlayerSessions,
    SessionEvents,
    Courts,
    Matches,
    MatchPlayers,
    PlayerGameHistory,
    SchedulingConfigs,
    SessionExpenses,
    CourtExpenses,
    BillingMembers,
    BillingSnapshots,
    PaymentTransactions,
  ],
)
class CourtQueueDatabase extends _$CourtQueueDatabase {
  CourtQueueDatabase(super.executor);

  @override
  int get schemaVersion => 15;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await _createSchedulingConfigSeedTrigger();
      await _createCompatibilityRevisionTrigger();
    },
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
      if (from < 5) {
        await migrator.createTable(courts);
        await migrator.createTable(matches);
        await migrator.createTable(matchPlayers);
        await migrator.createIndex(oneInProgressMatchPerCourt);
        await migrator.createIndex(oneLockedAssignmentPerPlayerSession);
      }
      if (from == 5) {
        // A v5 review build could store cross-session assignments. Preserve
        // the file and fail the upgrade if their ownership cannot be inferred.
        final invalidAssignment = await customSelect('''
          SELECT 1 FROM match_players AS a
          JOIN matches AS m ON m.id = a.match_id
          JOIN player_sessions AS p ON p.id = a.player_session_id
          WHERE m.session_id <> p.session_id
          LIMIT 1
        ''').getSingleOrNull();
        if (invalidAssignment != null) {
          throw StateError(
            'Cannot upgrade a database with cross-session match assignments',
          );
        }
      }
      if (from < 6) {
        await migrator.createTrigger(matchPlayersSameSessionInsert);
        await migrator.createTrigger(matchPlayersSameSessionUpdate);
        await migrator.createTrigger(matchesSameSessionInsert);
        await migrator.createTrigger(matchesSameSessionUpdate);
        await migrator.createTrigger(playerSessionsSameSessionInsert);
        await migrator.createTrigger(playerSessionsSameSessionUpdate);
      }
      if (from < 7) {
        if (from >= 3) {
          await migrator.addColumn(sessionEvents, sessionEvents.matchId);
        }
        if (from >= 5) {
          await migrator.addColumn(matches, matches.playedDurationMs);
        }
        await migrator.createTable(playerGameHistory);
      }
      if (from < 8) {
        await migrator.createTable(schedulingConfigs);
        await customStatement(
          'INSERT INTO scheduling_config (session_id, config_json) '
          'SELECT id, ? FROM sessions',
          [_seedSchedulingConfigJson],
        );
        await _createSchedulingConfigSeedTrigger();
      }
      if (from == 8) {
        await migrator.addColumn(
          schedulingConfigs,
          schedulingConfigs.compatibilityRevision,
        );
      }
      if (from < 9) await _createCompatibilityRevisionTrigger();
      if (from < 10) {
        await migrator.createTable(sessionExpenses);
        await migrator.createTable(courtExpenses);
      }
      if (from < 11) {
        final mixed = await customSelect('''
          SELECT s.session_id FROM session_expenses AS s
          WHERE s.combined_rental_centavos IS NOT NULL AND EXISTS (
            SELECT 1 FROM court_expenses AS c WHERE c.session_id = s.session_id
          )
          LIMIT 1
        ''').getSingleOrNull();
        if (mixed != null) {
          throw StateError(
            'Cannot upgrade: session ${mixed.read<String>('session_id')} '
            'has both combined and per-court rental',
          );
        }
        await migrator.createTrigger(courtExpensePerCourtInsert);
        await migrator.createTrigger(courtExpensePerCourtUpdate);
        await migrator.createTrigger(sessionExpenseCombinedInsert);
        await migrator.createTrigger(sessionExpenseCombinedUpdate);
      }
      if (from >= 3 && from < 12) {
        await migrator.addColumn(sessions, sessions.billingCountOverride);
      }
      if (from < 13) await migrator.createTable(billingMembers);
      if (from < 14) {
        await migrator.createTable(billingSnapshots);
        await migrator.createTrigger(billingSnapshotRejectReplacement);
        await migrator.createTrigger(billingSnapshotRejectUpdate);
        await migrator.createTrigger(billingSnapshotRejectDelete);
      }
      if (from < 15) {
        await migrator.createTable(paymentTransactions);
        await migrator.createIndex(paymentTransactionsSession);
        await migrator.createTrigger(paymentTransactionRejectReplacement);
        await migrator.createTrigger(paymentTransactionRejectUpdate);
        await migrator.createTrigger(paymentTransactionRejectDelete);
      }
    }),
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
    },
  );

  static final _seedSchedulingConfigJson = encodeSchedulingConfig(
    SchedulingConfig.seed(),
  );

  Future<void> _createSchedulingConfigSeedTrigger() {
    final seed = _seedSchedulingConfigJson.replaceAll("'", "''");
    return customStatement('''
      CREATE TRIGGER seed_session_scheduling_config
      AFTER INSERT ON sessions
      BEGIN
        INSERT INTO scheduling_config (session_id, config_json)
        VALUES (NEW.id, '$seed');
      END
    ''');
  }

  // A restored matrix is a new revision even if watchers missed the change.
  Future<void> _createCompatibilityRevisionTrigger() => customStatement(r'''
    CREATE TRIGGER revise_session_compatibility
    AFTER UPDATE OF config_json ON scheduling_config
    WHEN (CASE WHEN json_valid(OLD.config_json)
               THEN json_extract(OLD.config_json, '$.matrix') END)
         IS NOT
         (CASE WHEN json_valid(NEW.config_json)
               THEN json_extract(NEW.config_json, '$.matrix') END)
    BEGIN
      UPDATE scheduling_config
      SET compatibility_revision = OLD.compatibility_revision + 1
      WHERE session_id = NEW.session_id;
    END
  ''');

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
