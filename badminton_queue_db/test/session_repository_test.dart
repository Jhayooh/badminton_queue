import 'dart:async';
import 'dart:io';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  final start = DateTime.utc(2026, 12, 2, 10);
  final end = start.add(const Duration(hours: 2));
  SessionDetails details({int minutes = 15, String name = 'Doubles'}) =>
      SessionDetails(
        name: name,
        plannedStartAt: start,
        plannedEndAt: end,
        defaultMatchDurationMinutes: minutes,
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
