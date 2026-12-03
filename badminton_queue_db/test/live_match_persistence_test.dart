import 'dart:io';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:test/test.dart';

// The six unchanged v4 tables, without any v5 tables or indexes.
class _Version4Database extends CourtQueueDatabase {
  _Version4Database(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createTable(players);
      await migrator.createTable(playerProfileCommands);
      await migrator.createTable(appliedCommands);
      await migrator.createTable(sessions);
      await migrator.createTable(playerSessions);
      await migrator.createTable(sessionEvents);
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

  for (final migrate in [false, true]) {
    test('live match storage survives reopening (migrate: $migrate)', () async {
      final directory = await Directory.systemTemp.createTemp('live_matches_');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/courtqueue.sqlite');

      if (migrate) {
        final legacy = _Version4Database(NativeDatabase(file));
        try {
          await seedSession(legacy);
        } finally {
          await legacy.close();
        }
      }

      final db = CourtQueueDatabase(NativeDatabase(file));
      try {
        if (migrate) {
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
      } finally {
        await db.close();
      }

      final reopened = CourtQueueDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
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
        String courtId,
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
    });
  }
}

Matcher containsSqlError(String message) => isA<Exception>().having(
  (error) => error.toString(),
  'message',
  contains(message),
);
