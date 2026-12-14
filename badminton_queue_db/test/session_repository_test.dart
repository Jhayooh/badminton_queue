import 'dart:async';
import 'dart:io';

import 'package:badminton_queue/badminton_queue.dart'
    show PlayerStatus, SkillLevel;
import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  final start = DateTime.utc(2026, 12, 2, 10);
  final end = start.add(const Duration(hours: 2));
  SessionDetails details({
    int minutes = 15,
    String name = 'Doubles',
    SessionStatus sessionStatus = SessionStatus.planned,
    DateTime? actualStartAt,
    DateTime? actualEndAt,
  }) => SessionDetails(
    name: name,
    status: sessionStatus,
    plannedStartAt: start,
    plannedEndAt: end,
    defaultMatchDurationMinutes: minutes,
    actualStartAt: actualStartAt,
    actualEndAt: actualEndAt,
  );

  late CourtQueueDatabase db;
  late SessionRepository sessions;
  late PlayerRepository players;

  Future<void> create({
    String cmdId = 'create',
    String id = 'session',
    int minutes = 15,
  }) => sessions.createSession(
    cmdId: cmdId,
    sessionId: id,
    details: details(minutes: minutes),
    now: start,
  );

  Future<void> add({
    String cmdId = 'add',
    String playerId = 'player',
    String id = 'member',
  }) => sessions.addPlayer(
    cmdId: cmdId,
    sessionId: 'session',
    membershipId: id,
    playerId: playerId,
    now: start,
    expectedArrivalAt: start.toLocal(),
    expectedDepartureAt: end,
  );

  Future<void> status(String cmdId, AttendanceStatus value, DateTime now) =>
      sessions.setPlayerStatus(
        cmdId: cmdId,
        sessionId: 'session',
        membershipId: 'member',
        status: value,
        now: now,
      );

  test('activation is idempotent and stale detail edits preserve it', () async {
    final database = CourtQueueDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = SessionRepository(database);
    await repository.createSession(
      cmdId: 'create-planned',
      sessionId: 'planned',
      details: details(),
      now: start,
    );
    final actualStart = start.add(const Duration(minutes: 10));
    await repository.startSession(
      cmdId: 'start',
      sessionId: 'planned',
      now: actualStart,
    );
    final active = (await repository.watchSession('planned').first)!;
    expect(active.status, SessionStatus.active);
    expect(active.actualStartAt, actualStart.millisecondsSinceEpoch);
    expect(active.plannedStartAt, start.millisecondsSinceEpoch);

    await repository.startSession(
      cmdId: 'start',
      sessionId: 'planned',
      now: end,
    );
    await expectLater(
      repository.startSession(cmdId: 'restart', sessionId: 'planned', now: end),
      throwsStateError,
    );
    expect(await repository.watchSession('planned').first, active);

    await repository.updateSession(
      cmdId: 'edit',
      sessionId: 'planned',
      details: details(name: 'Updated'),
      now: end,
      preserveLifecycle: true,
    );
    final updated = (await repository.watchSession('planned').first)!;
    expect(updated.name, 'Updated');
    expect(updated.status, SessionStatus.active);
    expect(updated.actualStartAt, active.actualStartAt);
    expect(updated.version, active.version + 1);
  });

  test(
    'competing court writes across SQLite connections stay unique',
    () async {
      final directory = await Directory.systemTemp.createTemp('court_writers');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/courts.sqlite');
      final first = CourtQueueDatabase(NativeDatabase(file));
      addTearDown(first.close);
      sessions = SessionRepository(first);
      await create();

      final second = CourtQueueDatabase(NativeDatabase(file));
      addTearDown(second.close);
      final competitor = SessionRepository(second);
      final baseline =
          (await competitor.watchSession('session').first)!.version;

      Future<void> addNumber(SessionRepository repository, String id) =>
          repository.addCourt(
            cmdId: id,
            sessionId: 'session',
            courtId: 'court-$id',
            number: 1,
            now: start,
          );

      final written = Completer<void>();
      final release = Completer<void>();
      final transaction = first.transaction(() async {
        try {
          await addNumber(sessions, 'first');
          written.complete();
          await release.future;
        } catch (error, stack) {
          if (!written.isCompleted) written.completeError(error, stack);
          rethrow;
        }
      });
      try {
        await written.future;
        expect(await second.select(second.courts).get(), isEmpty);
        await expectLater(
          addNumber(competitor, 'second'),
          throwsA(
            isA<SqliteException>().having(
              (error) => error.resultCode,
              'SQLite result code',
              5, // SQLITE_BUSY
            ),
          ),
        );
      } finally {
        release.complete();
        await transaction;
      }

      await expectLater(
        addNumber(competitor, 'second'),
        throwsA(isA<DuplicateCourtNumberException>()),
      );
      final committed = await competitor.watchSessionState('session').first;
      expect(committed!.courts.single.id, 'court-first');
      expect(
        (await second.select(second.sessions).getSingle()).version,
        baseline + 1,
      );
    },
  );

  test('court commands serialize, roll back failures and persist', () async {
    final directory = await Directory.systemTemp.createTemp('courts_test');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/courts.sqlite');
    db = CourtQueueDatabase(NativeDatabase(file));
    addTearDown(() => db.close());
    sessions = SessionRepository(db);
    await create();
    final initialSession = (await sessions.watchSession('session').first)!;
    await create(cmdId: 'create-other', id: 'other');
    await sessions.createSession(
      cmdId: 'create-ended',
      sessionId: 'ended',
      details: details(
        sessionStatus: SessionStatus.ended,
        actualStartAt: start,
        actualEndAt: end,
      ),
      now: end,
    );

    Future<void> addCourt(String cmd, String session, int number) =>
        sessions.addCourt(
          cmdId: cmd,
          sessionId: session,
          courtId: 'court-$cmd',
          number: number,
          now: start,
        );

    await expectLater(addCourt('retry', 'session', 0), throwsArgumentError);
    await expectLater(addCourt('retry', 'session', -1), throwsArgumentError);
    await expectLater(addCourt('missing', 'missing', 1), throwsStateError);
    await expectLater(addCourt('ended', 'ended', 1), throwsStateError);
    await db.customStatement('''
      CREATE TRIGGER reject_court_event BEFORE INSERT ON session_events
      WHEN NEW.kind = 'addCourt'
      BEGIN SELECT RAISE(ABORT, 'test court event failure'); END
    ''');
    await expectLater(
      addCourt('retry', 'session', 2),
      throwsA(isA<SqliteException>()),
    );
    expect(await db.select(db.courts).get(), isEmpty);
    expect(
      (await sessions.watchSession('session').first)!.version,
      initialSession.version,
    );
    await db.customStatement('DROP TRIGGER reject_court_event');
    await addCourt('retry', 'session', 2);
    await addCourt('retry', 'missing', 0);
    await addCourt('create', 'session', 3);

    Future<String> compete(String cmd) async {
      try {
        await addCourt(cmd, 'session', 1);
        return cmd;
      } on DuplicateCourtNumberException {
        return '';
      }
    }

    final results = await Future.wait([compete('a'), compete('b')]);
    expect(results.where((id) => id.isNotEmpty), hasLength(1));
    await addCourt(results.first.isEmpty ? 'a' : 'b', 'other', 1);

    final session = await sessions.watchSession('session').first;
    expect(session!.version, initialSession.version + 2);
    final events = await db.select(db.sessionEvents).get();
    expect(
      events.where(
        (event) =>
            event.sessionId == 'session' &&
            event.kind == SessionCommandKind.addCourt,
      ),
      hasLength(2),
    );
    await db.close();
    db = CourtQueueDatabase(NativeDatabase(file));
    final reopened = await SessionRepository(
      db,
    ).watchSessionState('session').first;
    expect(reopened!.courts.map((court) => court.number), [1, 2]);
    expect(reopened.courts.every((court) => court.isOperational), isTrue);
    final other = await SessionRepository(db).watchSessionState('other').first;
    expect(other!.courts.single.number, 1);
  });

  test(
    'watched session state follows committed session, roster and profile changes',
    () async {
      db = CourtQueueDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      sessions = SessionRepository(db);
      players = PlayerRepository(db);
      await players.createPlayer(
        cmdId: 'create-player',
        player: const Player(id: 'player', name: 'Alex', skillLevel: 4),
      );
      await players.createPlayer(
        cmdId: 'create-other',
        player: const Player(id: 'other', name: 'Zoe', skillLevel: 1),
      );
      final changes = StreamIterator(sessions.watchSessionState('session'));
      addTearDown(changes.cancel);

      Future<SessionState?> next() async {
        expect(await changes.moveNext(), isTrue);
        return changes.current;
      }

      expect(await next(), isNull);
      await create(minutes: 20);
      final empty = (await next())!;
      expect(empty.players, isEmpty);
      expect(empty.courts, isEmpty);
      expect(empty.matches, isEmpty);
      expect(empty.defaultMatchDuration, const Duration(minutes: 20));

      await add();
      final expected = (await next())!.players.single;
      expect(expected.id, 'member');
      expect(expected.status, PlayerStatus.expected);
      expect(expected.waitingSince, isNull);
      expect(expected.expectedDeparture, end);
      expect(expected.expectedDeparture!.isUtc, isTrue);

      await add(cmdId: 'add-other', playerId: 'other', id: 'a-member');
      expect((await next())!.players.map((player) => player.id), [
        'a-member',
        'member',
      ]);

      const statuses = {
        AttendanceStatus.present: PlayerStatus.present,
        AttendanceStatus.waiting: PlayerStatus.waiting,
        AttendanceStatus.playing: PlayerStatus.playing,
        AttendanceStatus.onBreak: PlayerStatus.temporarilyUnavailable,
        AttendanceStatus.departed: PlayerStatus.departed,
      };
      for (final entry in statuses.entries) {
        await status(entry.key.name, entry.key, start.toLocal());
        final player = (await next())!.players.last;
        expect(player.status, entry.value);
        expect(player.skill, SkillLevel.advanced);
        expect(player.completedGames, 0);
        expect(player.consecutiveGames, 0);
        expect(player.playMinutes, 0);
        expect(player.teammateCounts, isEmpty);
        expect(player.opponentCounts, isEmpty);
        if (entry.key.isWaiting) {
          expect(player.waitingSince, start);
          expect(player.waitingSince!.isUtc, isTrue);
        } else {
          expect(player.waitingSince, isNull);
        }
      }

      await players.updatePlayer(
        cmdId: 'edit-player',
        player: const Player(id: 'player', name: 'Abby', skillLevel: 2),
      );
      final updated = (await next())!.players;
      expect(updated.map((player) => player.name), ['Zoe', 'Abby']);
      expect(updated.last.skill, SkillLevel.lowIntermediate);

      await sessions.updateExpectedTimes(
        cmdId: 'clear-departure',
        sessionId: 'session',
        membershipId: 'member',
        now: start,
      );
      expect((await next())!.players.last.expectedDeparture, isNull);
      await sessions.removePlayer(
        cmdId: 'remove',
        sessionId: 'session',
        membershipId: 'member',
        now: start,
      );
      expect((await next())!.players.single.id, 'a-member');

      await sessions.removePlayer(
        cmdId: 'remove-other',
        sessionId: 'session',
        membershipId: 'a-member',
        now: start,
      );
      expect((await next())!.players, isEmpty);

      await add(cmdId: 'restore', id: 'replacement-id');
      final restored = (await next())!.players.single;
      expect(restored.id, 'member');
      expect(restored.name, 'Abby');
      expect(restored.status, PlayerStatus.expected);
      expect(restored.waitingSince, isNull);

      await sessions.updateSession(
        cmdId: 'update-duration',
        sessionId: 'session',
        details: details(minutes: 25),
        now: start,
      );
      expect((await next())!.defaultMatchDuration, const Duration(minutes: 25));
      await sessions.deleteSession(
        cmdId: 'delete',
        sessionId: 'session',
        now: end,
      );
      expect(await next(), isNull);
    },
  );

  group('session commands', () {
    setUp(() async {
      db = CourtQueueDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      sessions = SessionRepository(db);
      players = PlayerRepository(db);
      await players.createPlayer(
        cmdId: 'create-player',
        player: const Player(id: 'player', name: 'Alex', skillLevel: 2),
      );
    });

    test('command IDs are shared across player and session writes', () async {
      await create(cmdId: 'create-player');
      expect(await sessions.watchSessions().first, isEmpty);

      await create();
      await players.deletePlayer(cmdId: 'create', playerId: 'player');
      expect(await players.watchPlayer('player').first, isNotNull);

      await Future.wait([
        create(cmdId: 'race', id: 'racing-session'),
        players.createPlayer(
          cmdId: 'race',
          player: const Player(id: 'racing-player', name: 'Bea', skillLevel: 2),
        ),
      ]);
      final hasSession =
          await sessions.watchSession('racing-session').first != null;
      final hasPlayer =
          await players.watchPlayer('racing-player').first != null;
      expect(hasSession, isNot(hasPlayer));
    });

    test(
      'create and update require actual start when actual end is set',
      () async {
        final invalid = details(actualEndAt: end);
        await expectLater(
          sessions.createSession(
            cmdId: 'create',
            sessionId: 'session',
            details: invalid,
            now: end,
          ),
          throwsException,
        );
        expect(await sessions.watchSessions().first, isEmpty);
        await create();

        Future<void> update(SessionDetails values) => sessions.updateSession(
          cmdId: 'finish',
          sessionId: 'session',
          details: values,
          now: end,
        );
        await expectLater(update(invalid), throwsException);
        final unchanged = (await sessions.watchSession('session').first)!;
        expect(unchanged.actualEndAt, isNull);
        expect(unchanged.version, 1);
        expect(await db.select(db.sessionEvents).get(), hasLength(1));

        await update(details(actualStartAt: start, actualEndAt: end));
        final finished = (await sessions.watchSession('session').first)!;
        expect(finished.actualStartAt, start.millisecondsSinceEpoch);
        expect(finished.actualEndAt, end.millisecondsSinceEpoch);
        expect(finished.version, 2);
      },
    );

    test(
      'session CRUD emits persisted timing and versions and retains deletion history',
      () async {
        final changes = StreamIterator(sessions.watchSessions());
        addTearDown(changes.cancel);
        expect(await changes.moveNext(), isTrue);
        expect(changes.current, isEmpty);

        await create();
        expect(await changes.moveNext(), isTrue);
        final created = changes.current.single;
        expect(created.plannedStartAt, start.millisecondsSinceEpoch);
        expect(created.plannedEndAt, end.millisecondsSinceEpoch);
        expect(created.defaultMatchDurationMinutes, 15);
        expect(created.version, 1);

        await sessions.updateSession(
          cmdId: 'update',
          sessionId: 'session',
          details: SessionDetails(
            name: 'Evening',
            status: SessionStatus.active,
            plannedStartAt: start,
            plannedEndAt: end,
            actualStartAt: start.toLocal(),
            defaultMatchDurationMinutes: 20,
          ),
          now: start,
        );
        expect(await changes.moveNext(), isTrue);
        final updated = changes.current.single;
        expect(updated.name, 'Evening');
        expect(updated.status, SessionStatus.active);
        expect(updated.actualStartAt, start.millisecondsSinceEpoch);
        expect(updated.defaultMatchDurationMinutes, 20);
        expect(updated.version, 2);

        await sessions.deleteSession(
          cmdId: 'delete',
          sessionId: 'session',
          now: end,
        );
        expect(await changes.moveNext(), isTrue);
        expect(changes.current, isEmpty);
        expect(await sessions.watchSession('session').first, isNull);
        final retained = await db.select(db.sessions).getSingle();
        expect(retained.deletedAt, end.millisecondsSinceEpoch);
        expect(retained.version, 3);
        expect(await db.select(db.sessionEvents).get(), hasLength(3));
      },
    );

    test(
      'roster watches timing and attendance and preserves removed memberships',
      () async {
        await create();
        final changes = StreamIterator(sessions.watchRoster('session'));
        addTearDown(changes.cancel);
        expect(await changes.moveNext(), isTrue);
        expect(changes.current, isEmpty);
        await add();
        expect(await changes.moveNext(), isTrue);
        expect(
          changes.current.single.expectedArrivalAt,
          start.millisecondsSinceEpoch,
        );
        expect(changes.current.single.everPresent, isFalse);

        await sessions.updateExpectedTimes(
          cmdId: 'expected',
          sessionId: 'session',
          membershipId: 'member',
          now: start,
          expectedDepartureAt: end.toLocal(),
        );
        expect(await changes.moveNext(), isTrue);
        expect(changes.current.single.expectedArrivalAt, isNull);
        expect(
          changes.current.single.expectedDepartureAt,
          end.millisecondsSinceEpoch,
        );

        await status('arrival', AttendanceStatus.present, start);
        expect(await changes.moveNext(), isTrue);
        expect(changes.current.single.everPresent, isTrue);
        expect(
          changes.current.single.actualArrivalAt,
          start.millisecondsSinceEpoch,
        );
        expect(
          changes.current.single.waitingSince,
          start.millisecondsSinceEpoch,
        );

        final later = start.add(const Duration(minutes: 5));
        await status('break', AttendanceStatus.onBreak, start);
        expect(await changes.moveNext(), isTrue);
        expect(changes.current.single.waitingSince, isNull);
        await status('return', AttendanceStatus.waiting, later);
        expect(await changes.moveNext(), isTrue);
        expect(
          changes.current.single.waitingSince,
          later.millisecondsSinceEpoch,
        );
        await status('leave', AttendanceStatus.departed, end);
        expect(await changes.moveNext(), isTrue);
        expect(
          changes.current.single.actualDepartureAt,
          end.millisecondsSinceEpoch,
        );
        expect(changes.current.single.everPresent, isTrue);

        await sessions.removePlayer(
          cmdId: 'remove',
          sessionId: 'session',
          membershipId: 'member',
          now: end,
        );
        expect(await changes.moveNext(), isTrue);
        expect(changes.current, isEmpty);
        final history = await sessions
            .watchRoster('session', includeRemoved: true)
            .first;
        expect(history.single.everPresent, isTrue);
        expect(history.single.removedAt, end.millisecondsSinceEpoch);
        await add(cmdId: 'restore', id: 'new-member');
        expect(await changes.moveNext(), isTrue);
        expect(changes.current.single.id, 'member');
        expect(changes.current.single.everPresent, isTrue);
        expect((await sessions.watchSession('session').first)?.version, 9);
      },
    );

    test('duplicate command IDs are no-ops across session commands', () async {
      await Future.wait([create(), create(id: 'other')]);
      await add();
      await status('status', AttendanceStatus.waiting, start);
      await status('status', AttendanceStatus.departed, end);
      await sessions.deleteSession(
        cmdId: 'status',
        sessionId: 'session',
        now: end,
      );

      expect(await sessions.watchSessions().first, hasLength(1));
      expect((await sessions.watchSession('session').first)?.version, 3);
      expect(
        (await sessions.watchRoster('session').first).single.status,
        AttendanceStatus.waiting,
      );
      expect(await db.select(db.sessionEvents).get(), hasLength(3));
    });

    test('a membership can only be changed through its own session', () async {
      await create();
      await create(cmdId: 'create-other', id: 'other');
      await add();
      await sessions.addPlayer(
        cmdId: 'add-other',
        sessionId: 'other',
        membershipId: 'other-member',
        playerId: 'player',
        now: start,
      );

      await expectLater(
        sessions.setPlayerStatus(
          cmdId: 'arrival',
          sessionId: 'other',
          membershipId: 'member',
          status: AttendanceStatus.present,
          now: start,
        ),
        throwsStateError,
      );
      expect((await sessions.watchSession('other').first)?.version, 2);
      expect(await db.select(db.sessionEvents).get(), hasLength(4));

      await status('arrival', AttendanceStatus.present, start);
      expect((await sessions.watchSession('session').first)?.version, 3);
      expect(
        (await sessions.watchRoster('session').first).single.everPresent,
        isTrue,
      );
      expect(
        (await sessions.watchRoster('other').first).single.everPresent,
        isFalse,
      );
    });

    test('returning after departure starts a fresh wait', () async {
      await create();
      await add();
      final playing = start.add(const Duration(minutes: 10));
      final departure = start.add(const Duration(minutes: 20));
      final returned = start.add(const Duration(minutes: 30));

      await status('arrive', AttendanceStatus.present, start);
      await status('play', AttendanceStatus.playing, playing);
      await status('leave', AttendanceStatus.departed, departure);
      await status('return', AttendanceStatus.waiting, returned);
      await status('still-present', AttendanceStatus.present, end);

      final member = (await sessions.watchRoster('session').first).single;
      expect(member.actualArrivalAt, start.millisecondsSinceEpoch);
      expect(member.actualDepartureAt, departure.millisecondsSinceEpoch);
      expect(member.waitingSince, returned.millisecondsSinceEpoch);
      expect(member.everPresent, isTrue);
      expect((await sessions.watchSession('session').first)?.version, 7);
    });

    test(
      'FK failures roll back and failed command IDs can be retried',
      () async {
        await expectLater(create(minutes: 0), throwsException);
        await create();
        await expectLater(add(playerId: 'missing'), throwsException);
        expect(await sessions.watchRoster('session').first, isEmpty);
        expect((await sessions.watchSession('session').first)?.version, 1);

        await add();
        await sessions.removePlayer(
          cmdId: 'remove',
          sessionId: 'session',
          membershipId: 'member',
          now: end,
        );
        await sessions.deleteSession(
          cmdId: 'delete',
          sessionId: 'session',
          now: end,
        );
        await expectLater(
          players.deletePlayer(cmdId: 'delete-player', playerId: 'player'),
          throwsException,
        );
        expect(await players.watchPlayer('player').first, isNotNull);
        expect(await db.select(db.sessionEvents).get(), hasLength(4));
      },
    );

    test(
      'an event write failure rolls back the roster change and version',
      () async {
        await create();
        await db.customStatement("""
      CREATE TRIGGER reject_add_event BEFORE INSERT ON session_events
      WHEN NEW.cmd_id = 'add'
      BEGIN
        SELECT RAISE(ABORT, 'test event failure');
      END
    """);
        await expectLater(add(), throwsException);
        expect(await sessions.watchRoster('session').first, isEmpty);
        expect((await sessions.watchSession('session').first)?.version, 1);
        expect(await db.select(db.sessionEvents).get(), hasLength(1));

        await db.customStatement('DROP TRIGGER reject_add_event');
        await add();
        expect(await sessions.watchRoster('session').first, hasLength(1));
        expect((await sessions.watchSession('session').first)?.version, 2);
      },
    );
  });

  test(
    'v3 upgrade preserves history, replays both logs and guards timing',
    () async {
      final legacy = CourtQueueDatabase(
        NativeDatabase.memory(
          setup: (sqlite) {
            sqlite.execute('''
        CREATE TABLE players (
          id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, avatar_path TEXT,
          skill_level INTEGER NOT NULL CHECK (skill_level BETWEEN 1 AND 4)
        );
        CREATE TABLE player_profile_commands (cmd_id TEXT NOT NULL PRIMARY KEY);
        CREATE TABLE sessions (
          id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, status TEXT NOT NULL,
          planned_start_at INTEGER NOT NULL, planned_end_at INTEGER NOT NULL,
          actual_start_at INTEGER, actual_end_at INTEGER,
          default_match_duration_minutes INTEGER NOT NULL CHECK (default_match_duration_minutes > 0),
          version INTEGER NOT NULL DEFAULT 1, deleted_at INTEGER,
          CHECK (planned_end_at > planned_start_at),
          CHECK (actual_end_at IS NULL OR actual_end_at >= actual_start_at)
        );
        CREATE TABLE player_sessions (
          id TEXT NOT NULL PRIMARY KEY, session_id TEXT NOT NULL REFERENCES sessions(id),
          player_id TEXT NOT NULL REFERENCES players(id) ON DELETE RESTRICT,
          status TEXT NOT NULL, expected_arrival_at INTEGER, expected_departure_at INTEGER,
          actual_arrival_at INTEGER, actual_departure_at INTEGER, waiting_since INTEGER,
          ever_present INTEGER NOT NULL DEFAULT 0 CHECK (ever_present IN (0, 1)),
          removed_at INTEGER, UNIQUE (session_id, player_id)
        );
        CREATE TABLE session_events (
          cmd_id TEXT NOT NULL PRIMARY KEY, session_id TEXT NOT NULL REFERENCES sessions(id),
          kind TEXT NOT NULL, occurred_at INTEGER NOT NULL
        );
        INSERT INTO players VALUES ('legacy', 'Legacy player', NULL, 3);
        INSERT INTO player_profile_commands VALUES ('player-command'), ('shared-command');
        INSERT INTO sessions VALUES
          ('legacy', 'Legacy session', 'ended', 0, 100, NULL, 100, 15, 2, NULL);
        INSERT INTO player_sessions VALUES
          ('member', 'legacy', 'legacy', 'departed', NULL, NULL, 0, 100, NULL, 1, NULL);
        INSERT INTO session_events VALUES
          ('session-command', 'legacy', 'createSession', 0),
          ('shared-command', 'legacy', 'addPlayer', 1);
        PRAGMA user_version = 3;
      ''');
          },
        ),
      );
      addTearDown(legacy.close);
      final legacySessions = SessionRepository(legacy);
      final legacyPlayers = PlayerRepository(legacy);
      final original = (await legacySessions.watchSession('legacy').first)!;
      expect(original.actualStartAt, isNull);
      expect(original.actualEndAt, 100);
      expect(
        (await legacySessions.watchRoster('legacy').first).single.everPresent,
        isTrue,
      );

      await legacyPlayers.deletePlayer(
        cmdId: 'session-command',
        playerId: 'legacy',
      );
      await legacySessions.deleteSession(
        cmdId: 'player-command',
        sessionId: 'legacy',
        now: end,
      );
      await legacySessions.deleteSession(
        cmdId: 'shared-command',
        sessionId: 'legacy',
        now: end,
      );
      expect(await legacyPlayers.watchPlayer('legacy').first, isNotNull);
      expect(await legacySessions.watchSession('legacy').first, original);
      expect(await legacy.select(legacy.sessionEvents).get(), hasLength(2));
      expect(
        await legacy.select(legacy.playerProfileCommands).get(),
        hasLength(2),
      );

      final invalid = details(actualEndAt: end);
      await expectLater(
        legacySessions.createSession(
          cmdId: 'new',
          sessionId: 'new',
          details: invalid,
          now: end,
        ),
        throwsException,
      );
      Future<void> update(SessionDetails values) =>
          legacySessions.updateSession(
            cmdId: 'fix',
            sessionId: 'legacy',
            details: values,
            now: end,
          );
      await expectLater(update(invalid), throwsException);
      expect(await legacySessions.watchSession('legacy').first, original);
      await update(details(actualStartAt: start, actualEndAt: end));
      expect((await legacySessions.watchSession('legacy').first)?.version, 3);
    },
  );

  for (final version in [1, 2]) {
    test('migrates schema v$version with existing player data', () async {
      final directory = await Directory.systemTemp.createTemp('courtqueue-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/legacy.sqlite');
      final legacy = CourtQueueDatabase(
        NativeDatabase(
          file,
          setup: (sqlite) {
            sqlite.execute('''
          CREATE TABLE players (
            id TEXT NOT NULL PRIMARY KEY,
            name TEXT NOT NULL,
            avatar_path TEXT,
            skill_level INTEGER NOT NULL,
            CHECK (skill_level BETWEEN 1 AND 4)
          );
          INSERT INTO players VALUES ('legacy', 'Legacy player', 'local.png', 3);
          PRAGMA user_version = $version;
        ''');
            if (version == 2) {
              sqlite.execute('''
            CREATE TABLE player_profile_commands (cmd_id TEXT NOT NULL PRIMARY KEY);
            INSERT INTO player_profile_commands VALUES ('legacy-command');
          ''');
            }
          },
        ),
      );
      var legacyClosed = false;
      addTearDown(() async {
        if (!legacyClosed) await legacy.close();
      });
      final legacyPlayers = PlayerRepository(legacy);
      expect(
        await legacyPlayers.watchPlayer('legacy').first,
        const Player(
          id: 'legacy',
          name: 'Legacy player',
          avatarPath: 'local.png',
          skillLevel: 3,
        ),
      );
      if (version == 2) {
        await legacyPlayers.deletePlayer(
          cmdId: 'legacy-command',
          playerId: 'legacy',
        );
        expect(await legacyPlayers.watchPlayer('legacy').first, isNotNull);
      }
      final legacySessions = SessionRepository(legacy);
      if (version == 2) {
        await legacySessions.createSession(
          cmdId: 'legacy-command',
          sessionId: 'replayed',
          details: details(),
          now: start,
        );
        expect(await legacySessions.watchSessions().first, isEmpty);
      }
      await legacySessions.createSession(
        cmdId: 'create',
        sessionId: 'new',
        details: details(),
        now: start,
      );
      await legacySessions.addPlayer(
        cmdId: 'add',
        sessionId: 'new',
        membershipId: 'member',
        playerId: 'legacy',
        now: start,
      );
      expect(
        (await legacySessions.watchRoster('new').first).single.playerId,
        'legacy',
      );
      await legacy.close();
      legacyClosed = true;

      final reopened = CourtQueueDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final reopenedSessions = SessionRepository(reopened);
      await reopenedSessions.deleteSession(
        cmdId: 'add',
        sessionId: 'new',
        now: end,
      );
      expect((await reopenedSessions.watchSession('new').first)?.version, 2);
      expect(
        (await reopenedSessions.watchRoster('new').first).single.playerId,
        'legacy',
      );
    });
  }
}
