import 'dart:io';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:test/test.dart' hide matches;

// The live schema before completion columns and history were added.
class _LegacyDatabase extends CourtQueueDatabase {
  _LegacyDatabase(super.executor, this.schemaVersion);

  @override
  final int schemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createTable(players);
      await migrator.createTable(playerProfileCommands);
      await migrator.createTable(appliedCommands);
      await migrator.createTable(sessions);
      await migrator.createTable(playerSessions);
      await customStatement('''
        CREATE TABLE session_events (
          cmd_id TEXT NOT NULL PRIMARY KEY,
          session_id TEXT NOT NULL REFERENCES sessions (id),
          kind TEXT NOT NULL,
          occurred_at INTEGER NOT NULL
        )
      ''');
      if (schemaVersion >= 5) {
        await migrator.createTable(courts);
        await migrator.createTable(matches);
        await customStatement(
          'ALTER TABLE matches DROP COLUMN played_duration_ms',
        );
        await migrator.createTable(matchPlayers);
        await migrator.createIndex(oneInProgressMatchPerCourt);
        await migrator.createIndex(oneLockedAssignmentPerPlayerSession);
      }
      if (schemaVersion >= 6) {
        await migrator.createTrigger(matchPlayersSameSessionInsert);
        await migrator.createTrigger(matchPlayersSameSessionUpdate);
        await migrator.createTrigger(matchesSameSessionInsert);
        await migrator.createTrigger(matchesSameSessionUpdate);
        await migrator.createTrigger(playerSessionsSameSessionInsert);
        await migrator.createTrigger(playerSessionsSameSessionUpdate);
      }
    },
    beforeOpen: super.migration.beforeOpen,
  );
}

void main() {
  const startMs = 1760000000000;
  final start = DateTime.fromMillisecondsSinceEpoch(startMs, isUtc: true);
  final details = SessionDetails(
    name: 'Club night',
    status: SessionStatus.active,
    plannedStartAt: start,
    plannedEndAt: start.add(const Duration(hours: 2)),
    actualStartAt: start,
    defaultMatchDurationMinutes: 15,
  );

  Future<void> seedSession(CourtQueueDatabase db) async {
    final players = PlayerRepository(db);
    final sessions = SessionRepository(db);
    await players.createPlayer(
      cmdId: 'create-player',
      player: const Player(id: 'player', name: 'Player', skillLevel: 3),
    );
    await sessions.createSession(
      cmdId: 'create-session',
      sessionId: 'session',
      details: details,
      now: start,
    );
    await sessions.addPlayer(
      cmdId: 'add-player',
      membershipId: 'member',
      sessionId: 'session',
      playerId: 'player',
      now: start,
    );
    await sessions.setPlayerStatus(
      cmdId: 'set-present',
      sessionId: 'session',
      membershipId: 'member',
      status: AttendanceStatus.present,
      now: start,
    );
  }

  test('a rejected v5 upgrade preserves the original assignments', () async {
    final directory = await Directory.systemTemp.createTemp('live_matches_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/courtqueue.sqlite');
    final legacy = _LegacyDatabase(NativeDatabase(file), 5);
    try {
      await seedSession(legacy);
      await SessionRepository(legacy).createSession(
        cmdId: 'create-other-session',
        sessionId: 'other-session',
        details: details,
        now: start,
      );
      await legacy
          .into(legacy.matches)
          .insert(
            MatchesCompanion.insert(
              id: 'other-session-match',
              sessionId: 'other-session',
              status: MatchStatus.suggested,
              origin: MatchOrigin.auto,
              expectedDurationSec: 900,
            ),
          );
      await legacy
          .into(legacy.matchPlayers)
          .insert(
            MatchPlayersCompanion.insert(
              matchId: 'other-session-match',
              playerSessionId: 'member',
              team: MatchTeam.a,
            ),
          );
    } finally {
      await legacy.customStatement(
        'ALTER TABLE sessions DROP COLUMN billing_count_override',
      );
      await legacy.close();
    }

    final upgraded = CourtQueueDatabase(NativeDatabase(file));
    try {
      await expectLater(
        upgraded.select(upgraded.matchPlayers).get(),
        throwsStateError,
      );
    } finally {
      await upgraded.close();
    }

    final reopened = _LegacyDatabase(NativeDatabase(file), 5);
    addTearDown(reopened.close);
    final assignment = await reopened.select(reopened.matchPlayers).getSingle();
    expect(assignment.matchId, 'other-session-match');
    expect(assignment.playerSessionId, 'member');
    final version = await reopened
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.read<int>('user_version'), 5);
    final triggers = await reopened
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'trigger'")
        .get();
    expect(triggers, isEmpty);
  });

  for (final version in [0, 4, 5, 6]) {
    final source = version == 0 ? 'fresh' : 'upgraded from v$version';
    test('live match persistence and assignment guards ($source)', () async {
      final directory = await Directory.systemTemp.createTemp('live_matches_');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/courtqueue.sqlite');

      if (version == 4) {
        final legacy = _LegacyDatabase(NativeDatabase(file), 4);
        try {
          await seedSession(legacy);
          await legacy.customStatement(
            'ALTER TABLE sessions DROP COLUMN billing_count_override',
          );
        } finally {
          await legacy.close();
        }
      }

      final db = version >= 5
          ? _LegacyDatabase(NativeDatabase(file), version)
          : CourtQueueDatabase(NativeDatabase(file));
      try {
        if (version == 4) {
          final players = PlayerRepository(db);
          final sessions = SessionRepository(db);
          await players.updatePlayer(
            cmdId: 'create-player',
            player: const Player(id: 'player', name: 'Changed', skillLevel: 1),
          );
          await sessions.deleteSession(
            cmdId: 'set-present',
            sessionId: 'session',
            now: start,
          );
          expect((await players.watchPlayer('player').first)?.name, 'Player');
          final session = (await sessions.watchSession('session').first)!;
          expect(session.name, 'Club night');
          expect(session.actualStartAt, startMs);
          expect(session.version, 3);
          final member = (await sessions.watchRoster('session').first).single;
          expect(member.status, AttendanceStatus.present);
          expect(member.everPresent, isTrue);
          expect(member.waitingSince, startMs);
          expect(await db.select(db.appliedCommands).get(), hasLength(4));
          expect(await db.select(db.sessionEvents).get(), hasLength(3));
        } else {
          await seedSession(db);
        }

        await db
            .into(db.courts)
            .insert(
              CourtsCompanion.insert(
                id: 'court',
                sessionId: 'session',
                number: 1,
              ),
            );
        await db
            .into(db.matches)
            .insert(
              MatchesCompanion.insert(
                id: 'active',
                sessionId: 'session',
                courtId: const Value('court'),
                status: MatchStatus.inProgress,
                origin: MatchOrigin.confirmed,
                expectedDurationSec: 900,
                actualStartAt: const Value(startMs),
                pausedAt: const Value(startMs + 60000),
                pausedTotalMs: const Value(5000),
              ),
            );
        await db
            .into(db.matches)
            .insert(
              MatchesCompanion.insert(
                id: 'completed',
                sessionId: 'session',
                courtId: const Value('court'),
                status: MatchStatus.completed,
                origin: MatchOrigin.manual,
                expectedDurationSec: 900,
                actualStartAt: const Value(startMs - 900000),
                actualEndAt: const Value(startMs),
              ),
            );
        await db
            .into(db.matchPlayers)
            .insert(
              MatchPlayersCompanion.insert(
                matchId: 'active',
                playerSessionId: 'member',
                team: MatchTeam.a,
                isLocked: const Value(true),
              ),
            );
        if (version >= 5) {
          await db.customStatement(
            'ALTER TABLE sessions DROP COLUMN billing_count_override',
          );
        }
      } finally {
        await db.close();
      }

      final reopened = CourtQueueDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      expect(await reopened.select(reopened.playerGameHistory).get(), isEmpty);
      await SessionRepository(
        reopened,
      ).deleteSession(cmdId: 'set-present', sessionId: 'session', now: start);
      expect((await reopened.select(reopened.sessions).getSingle()).version, 3);
      expect(
        await reopened.select(reopened.appliedCommands).get(),
        hasLength(4),
      );
      final originalEvents = await reopened
          .select(reopened.sessionEvents)
          .get();
      expect(originalEvents, hasLength(3));
      expect(originalEvents.map((row) => row.matchId), everyElement(isNull));
      final court = await reopened.select(reopened.courts).getSingle();
      expect(court.number, 1);
      expect(court.isOperational, isTrue);
      final matches = await reopened.select(reopened.matches).get();
      final active = matches.singleWhere((row) => row.id == 'active');
      expect(active.courtId, court.id);
      expect(active.status, MatchStatus.inProgress);
      expect(active.origin, MatchOrigin.confirmed);
      expect(active.expectedDurationSec, 900);
      expect(active.actualStartAt, startMs);
      expect(active.actualEndAt, isNull);
      expect(active.playedDurationMs, isNull);
      expect(active.pausedAt, startMs + 60000);
      expect(active.pausedTotalMs, 5000);
      expect(
        matches.singleWhere((row) => row.id == 'completed').actualEndAt,
        startMs,
      );
      final assignment = await reopened
          .select(reopened.matchPlayers)
          .getSingle();
      expect(assignment.matchId, active.id);
      expect(assignment.playerSessionId, 'member');
      expect(assignment.team, MatchTeam.a);
      expect(assignment.isLocked, isTrue);

      Future<int> insertMatch(
        String id,
        String? courtId,
        MatchStatus status, {
        String sessionId = 'session',
      }) => reopened
          .into(reopened.matches)
          .insert(
            MatchesCompanion.insert(
              id: id,
              sessionId: sessionId,
              courtId: Value(courtId),
              status: status,
              origin: MatchOrigin.auto,
              expectedDurationSec: 900,
              actualStartAt: const Value(startMs),
            ),
          );
      await expectLater(
        insertMatch('missing-court', 'missing', MatchStatus.inProgress),
        throwsA(containsSqlError('FOREIGN KEY constraint failed')),
      );
      await SessionRepository(reopened).createSession(
        cmdId: 'create-other-session',
        sessionId: 'other-session',
        details: details,
        now: start,
      );
      await SessionRepository(reopened).addPlayer(
        cmdId: 'add-other-member',
        sessionId: 'other-session',
        membershipId: 'other-member',
        playerId: 'player',
        now: start,
      );
      await insertMatch(
        'other-session-match',
        null,
        MatchStatus.suggested,
        sessionId: 'other-session',
      );
      await insertMatch('unassigned-court', null, MatchStatus.suggested);
      final mismatch = throwsA(
        containsSqlError('Match and player assignment must share a session'),
      );
      final assignments = reopened.into(reopened.matchPlayers);
      final sameSessionAssignment = MatchPlayersCompanion.insert(
        matchId: 'unassigned-court',
        playerSessionId: 'member',
        team: MatchTeam.a,
      );
      for (final locked in [false, true]) {
        await expectLater(
          assignments.insert(
            sameSessionAssignment.copyWith(
              playerSessionId: const Value('other-member'),
              isLocked: Value(locked),
            ),
          ),
          mismatch,
        );
      }
      await assignments.insert(sameSessionAssignment);
      for (final change in [
        const MatchPlayersCompanion(matchId: Value('other-session-match')),
        const MatchPlayersCompanion(playerSessionId: Value('other-member')),
      ]) {
        await expectLater(
          (reopened.update(reopened.matchPlayers)
                ..where((row) => row.matchId.equals('unassigned-court')))
              .write(change),
          mismatch,
        );
      }
      await expectLater(
        (reopened.update(reopened.matches)
              ..where((row) => row.id.equals('unassigned-court')))
            .write(const MatchesCompanion(sessionId: Value('other-session'))),
        mismatch,
      );
      await expectLater(
        (reopened.update(
          reopened.playerSessions,
        )..where((row) => row.id.equals('member'))).write(
          const PlayerSessionsCompanion(sessionId: Value('other-session')),
        ),
        mismatch,
      );
      final assignedMatch = await (reopened.select(
        reopened.matches,
      )..where((row) => row.id.equals('unassigned-court'))).getSingle();
      await expectLater(
        reopened
            .into(reopened.matches)
            .insert(
              assignedMatch.copyWith(sessionId: 'other-session'),
              mode: InsertMode.insertOrReplace,
            ),
        mismatch,
      );
      final member = await (reopened.select(
        reopened.playerSessions,
      )..where((row) => row.id.equals('member'))).getSingle();
      await expectLater(
        reopened
            .into(reopened.playerSessions)
            .insert(
              member.copyWith(sessionId: 'other-session'),
              mode: InsertMode.insertOrReplace,
            ),
        mismatch,
      );
      expect(
        await (reopened.select(reopened.matchPlayers)
              ..where((row) => row.matchId.equals('unassigned-court')))
            .getSingle()
            .then((row) => row.playerSessionId),
        'member',
      );
      await expectLater(
        insertMatch(
          'cross-session-court',
          'court',
          MatchStatus.suggested,
          sessionId: 'other-session',
        ),
        throwsA(containsSqlError('FOREIGN KEY constraint failed')),
      );
      for (final (matchId, memberId) in [
        ('missing-match', 'member'),
        ('active', 'missing-member'),
      ]) {
        await expectLater(
          reopened
              .into(reopened.matchPlayers)
              .insert(
                MatchPlayersCompanion.insert(
                  matchId: matchId,
                  playerSessionId: memberId,
                  team: MatchTeam.a,
                ),
              ),
          throwsA(containsSqlError('FOREIGN KEY constraint failed')),
        );
      }
      await expectLater(
        insertMatch('second-active', 'court', MatchStatus.inProgress),
        throwsA(containsSqlError('UNIQUE constraint failed: matches.court_id')),
      );
      await reopened
          .into(reopened.courts)
          .insert(
            CourtsCompanion.insert(
              id: 'court-two',
              sessionId: 'session',
              number: 2,
            ),
          );
      await insertMatch('other-active', 'court-two', MatchStatus.inProgress);
      await expectLater(
        reopened
            .into(reopened.matchPlayers)
            .insert(
              MatchPlayersCompanion.insert(
                matchId: 'other-active',
                playerSessionId: 'member',
                team: MatchTeam.b,
                isLocked: const Value(true),
              ),
            ),
        throwsA(
          containsSqlError(
            'UNIQUE constraint failed: match_players.player_session_id',
          ),
        ),
      );
      await insertMatch('suggested', 'court', MatchStatus.suggested);
      await reopened
          .into(reopened.matchPlayers)
          .insert(
            MatchPlayersCompanion.insert(
              matchId: 'suggested',
              playerSessionId: 'member',
              team: MatchTeam.b,
            ),
          );
      await expectLater(
        (reopened.update(reopened.matchPlayers)
              ..where((row) => row.matchId.equals('suggested')))
            .write(const MatchPlayersCompanion(isLocked: Value(true))),
        throwsA(
          containsSqlError(
            'UNIQUE constraint failed: match_players.player_session_id',
          ),
        ),
      );
      if (version == 6) {
        await reopened.transaction(() async {
          for (var i = 1; i <= 3; i++) {
            await reopened
                .into(reopened.players)
                .insert(
                  PlayersCompanion.insert(
                    id: 'player-$i',
                    name: 'Player $i',
                    skillLevel: 3,
                  ),
                );
            await reopened
                .into(reopened.playerSessions)
                .insert(
                  PlayerSessionsCompanion.insert(
                    id: 'member-$i',
                    sessionId: 'session',
                    playerId: 'player-$i',
                    status: AttendanceStatus.playing,
                  ),
                );
            await assignments.insert(
              MatchPlayersCompanion.insert(
                matchId: active.id,
                playerSessionId: 'member-$i',
                team: i == 1 ? MatchTeam.a : MatchTeam.b,
                isLocked: const Value(true),
              ),
            );
          }
        });
        final repository = SessionRepository(reopened);
        final end = start.add(const Duration(minutes: 2));
        await repository.completeMatch(
          cmdId: 'complete-upgraded-match',
          sessionId: 'session',
          matchId: active.id,
          now: end,
        );
        final completed = await (reopened.select(
          reopened.matches,
        )..where((row) => row.id.equals(active.id))).getSingle();
        expect(completed.status, MatchStatus.completed);
        expect(completed.playedDurationMs, 55000);
        expect(completed.pausedTotalMs, 65000);
        expect(
          await reopened.select(reopened.playerGameHistory).get(),
          hasLength(4),
        );
        final event =
            await (reopened.select(reopened.sessionEvents)
                  ..where((row) => row.cmdId.equals('complete-upgraded-match')))
                .getSingle();
        expect(event.matchId, active.id);
      }
    });
  }
}

Matcher containsSqlError(String message) => isA<Exception>().having(
  (error) => error.toString(),
  'message',
  contains(message),
);
