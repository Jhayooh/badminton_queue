import 'dart:async';
import 'dart:io';

import 'package:badminton_queue/badminton_queue.dart'
    show MatchupRule, PlayerStatus, Verdict;
import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:badminton_queue_db/src/scheduling_config_json.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:test/test.dart';

import 'live_match_persistence_test.dart' show containsSqlError;

void main() {
  final now = DateTime.utc(2026, 12, 3, 10, 15);
  late CourtQueueDatabase db;
  late SessionRepository repository;

  Future<void> seedSession(CourtQueueDatabase database) async {
    db = database;
    repository = SessionRepository(db);
    await repository.createSession(
      cmdId: 'session',
      sessionId: 'session',
      details: SessionDetails(
        name: 'Club night',
        status: SessionStatus.active,
        plannedStartAt: now,
        plannedEndAt: now.add(const Duration(hours: 2)),
        defaultMatchDurationMinutes: 15,
      ),
      now: now,
    );
    for (final number in [2, 1]) {
      await db
          .into(db.courts)
          .insert(
            CourtsCompanion.insert(
              id: 'court-$number',
              sessionId: 'session',
              number: number,
            ),
          );
    }
    for (var i = 0; i < 8; i++) {
      await db
          .into(db.players)
          .insert(
            PlayersCompanion.insert(
              id: 'player-$i',
              name: 'Player $i',
              skillLevel: 2,
            ),
          );
      await db
          .into(db.playerSessions)
          .insert(
            PlayerSessionsCompanion.insert(
              id: 'member-$i',
              sessionId: 'session',
              playerId: 'player-$i',
              status: i.isEven
                  ? AttendanceStatus.present
                  : AttendanceStatus.waiting,
              waitingSince: Value(now.millisecondsSinceEpoch - 1000),
              everPresent: const Value(true),
            ),
          );
    }
  }

  setUp(() async {
    final database = CourtQueueDatabase(NativeDatabase.memory());
    addTearDown(() async {
      if (identical(db, database)) await database.close();
    });
    await seedSession(database);
  });

  Future<void> seedMatch(
    String id, {
    String? court = 'court-1',
    MatchStatus status = MatchStatus.confirmed,
    List<int> players = const [0, 1, 2, 3],
    int teamASize = 2,
    bool locked = false,
    int queuePosition = 0,
  }) async {
    await db
        .into(db.matches)
        .insert(
          MatchesCompanion.insert(
            id: id,
            sessionId: 'session',
            courtId: Value(court),
            status: status,
            origin: MatchOrigin.confirmed,
            expectedDurationSec: 840,
            queuePosition: Value(queuePosition),
          ),
        );
    for (final (index, player) in players.indexed) {
      await db
          .into(db.matchPlayers)
          .insert(
            MatchPlayersCompanion.insert(
              matchId: id,
              playerSessionId: 'member-$player',
              team: index < teamASize ? MatchTeam.a : MatchTeam.b,
              isLocked: Value(locked),
            ),
          );
    }
  }

  Future<void> start(String matchId, {String? cmdId, DateTime? at}) =>
      repository.startMatch(
        cmdId: cmdId ?? 'start-$matchId',
        sessionId: 'session',
        matchId: matchId,
        now: at ?? now,
      );

  Future<List<Object>> snapshot() async => [
    await db.select(db.matches).get(),
    await db.select(db.matchPlayers).get(),
    await db.select(db.playerGameHistory).get(),
    await db.select(db.playerSessions).get(),
    await db.select(db.sessions).get(),
    await db.select(db.sessionEvents).get(),
    await db.select(db.appliedCommands).get(),
  ];

  ManualMatchApproval approvalFor(int first, int second, {int revision = 0}) =>
      (
        compatibilityRevision: revision,
        teamA: (
          (membershipId: 'member-0', skill: SkillLevel.fromScore(first)),
          (membershipId: 'member-1', skill: SkillLevel.fromScore(second)),
        ),
        teamB: (
          (membershipId: 'member-2', skill: SkillLevel.fromScore(2)),
          (membershipId: 'member-3', skill: SkillLevel.fromScore(2)),
        ),
      );

  Future<void> confirm({
    String cmdId = 'confirm',
    String matchId = 'manual',
    String sessionId = 'session',
    String courtId = 'court-1',
    List<String> teamA = const ['member-0', 'member-1'],
    List<String> teamB = const ['member-2', 'member-3'],
    ManualMatchApproval? approval,
  }) => repository.confirmManualMatch(
    cmdId: cmdId,
    sessionId: sessionId,
    matchId: matchId,
    courtId: courtId,
    teamA: teamA,
    teamB: teamB,
    approval: approval,
    now: now,
  );

  group('manual confirmation', () {
    test(
      'persists a startable match and preserves attendance until start',
      () async {
        final roster = await db.select(db.playerSessions).get();
        await confirm();

        final match = await db.select(db.matches).getSingle();
        expect(match.id, 'manual');
        expect(match.sessionId, 'session');
        expect(match.courtId, 'court-1');
        expect(match.status, MatchStatus.confirmed);
        expect(match.origin, MatchOrigin.manual);
        expect(match.actualStartAt, isNull);
        expect(match.expectedDurationSec, 900);
        final assignments = await db.select(db.matchPlayers).get();
        expect(
          {for (final row in assignments) row.playerSessionId: row.team},
          {
            'member-0': MatchTeam.a,
            'member-1': MatchTeam.a,
            'member-2': MatchTeam.b,
            'member-3': MatchTeam.b,
          },
        );
        expect(assignments.map((row) => row.isLocked), everyElement(true));
        expect(await db.select(db.playerSessions).get(), roster);
        expect((await db.select(db.sessions).getSingle()).version, 2);
        final event = await (db.select(
          db.sessionEvents,
        )..where((row) => row.cmdId.equals('confirm'))).getSingle();
        expect(event.kind, SessionCommandKind.confirmManualMatch);
        expect(event.matchId, match.id);
        expect(event.occurredAt, now.millisecondsSinceEpoch);

        final beforeReplay = await snapshot();
        await confirm(matchId: 'different', courtId: 'missing');
        await confirm(cmdId: 'session', matchId: 'different');
        expect(await snapshot(), beforeReplay);
        await start(match.id);
        expect(
          (await db.select(db.matches).getSingle()).status,
          MatchStatus.inProgress,
        );
      },
    );

    test(
      'revalidates persisted skill on retry even with organizer approval',
      () async {
        final player = db.update(db.players)
          ..where((row) => row.id.equals('player-0'));
        await player.write(const PlayersCompanion(skillLevel: Value(3)));
        final needsApproval = await snapshot();
        await expectLater(confirm(), throwsStateError);
        expect(await snapshot(), needsApproval);

        await (db.update(db.players)..where((row) => row.id.equals('player-1')))
            .write(const PlayersCompanion(skillLevel: Value(1)));
        await player.write(const PlayersCompanion(skillLevel: Value(4)));
        final forbidden = await snapshot();
        await expectLater(
          confirm(approval: approvalFor(4, 1)),
          throwsStateError,
        );
        expect(await snapshot(), forbidden);

        await player.write(const PlayersCompanion(skillLevel: Value(2)));
        await confirm(approval: approvalFor(2, 1));
        expect(
          (await db.select(db.matches).getSingle()).status,
          MatchStatus.confirmed,
        );
      },
    );

    test('honors the persisted compatibility matrix', () async {
      const matrix = CompatibilityMatrix(
        allowedTeamTypes: {'2-2'},
        rules: [MatchupRule('2-2', '2-2', Verdict.needsApproval)],
      );
      final config = SchedulingConfig(matrix: matrix);
      await (db.update(
        db.schedulingConfigs,
      )..where((row) => row.sessionId.equals('session'))).write(
        SchedulingConfigsCompanion(
          configJson: Value(encodeSchedulingConfig(config)),
        ),
      );
      final before = await snapshot();
      await expectLater(confirm(), throwsStateError);
      expect(await snapshot(), before);
      final revision = (await repository.getSchedulingConfigSnapshot(
        'session',
      ))!.compatibilityRevision;
      await confirm(approval: approvalFor(2, 2, revision: revision));
    });

    test('rejects an approved lineup when persisted rules forbid it', () async {
      final config = db.update(db.schedulingConfigs)
        ..where((row) => row.sessionId.equals('session'));
      Future<void> setVerdict(Verdict verdict) => config.write(
        SchedulingConfigsCompanion(
          configJson: Value(
            encodeSchedulingConfig(
              SchedulingConfig(
                matrix: CompatibilityMatrix(
                  allowedTeamTypes: const {'2-2'},
                  rules: [MatchupRule('2-2', '2-2', verdict)],
                ),
              ),
            ),
          ),
        ),
      );

      await setVerdict(Verdict.needsApproval);
      final reviewed = (await repository.getSchedulingConfigSnapshot(
        'session',
      ))!;
      final approval = approvalFor(
        2,
        2,
        revision: reviewed.compatibilityRevision,
      );
      await setVerdict(Verdict.forbidden);
      final before = await snapshot();
      await expectLater(confirm(approval: approval), throwsStateError);
      expect(await snapshot(), before);

      await config.write(
        const SchedulingConfigsCompanion(configJson: Value('{')),
      );
      await expectLater(confirm(approval: approval), throwsFormatException);
      expect(await snapshot(), before);

      await setVerdict(Verdict.needsApproval);
      await expectLater(
        confirm(approval: approval),
        throwsA(isA<StaleManualMatchApproval>()),
      );
      expect(await snapshot(), before);
      final restored = (await repository.getSchedulingConfigSnapshot(
        'session',
      ))!;
      await confirm(
        approval: approvalFor(2, 2, revision: restored.compatibilityRevision),
      );
      expect(
        (await db.select(db.matches).getSingle()).status,
        MatchStatus.confirmed,
      );
    });

    test(
      'rejects stale approval when the new skills also require approval',
      () async {
        final player = db.update(db.players)
          ..where((row) => row.id.equals('player-0'));
        await player.write(const PlayersCompanion(skillLevel: Value(1)));
        final approved = approvalFor(1, 2);
        await player.write(const PlayersCompanion(skillLevel: Value(3)));
        final before = await snapshot();
        await expectLater(
          confirm(approval: approved),
          throwsA(isA<StaleManualMatchApproval>()),
        );
        expect(await snapshot(), before);
        await expectLater(confirm(), throwsStateError);
        expect(await snapshot(), before);
        await confirm(approval: approvalFor(3, 2));
        expect(
          (await db.select(db.matches).getSingle()).status,
          MatchStatus.confirmed,
        );
      },
    );

    test('rejects same-skill substitutions and team changes', () async {
      await (db.update(db.players)..where((row) => row.id.equals('player-0')))
          .write(const PlayersCompanion(skillLevel: Value(1)));
      final approved = approvalFor(1, 2);
      final before = await snapshot();

      await expectLater(
        confirm(teamB: ['member-2', 'member-4'], approval: approved),
        throwsA(isA<StaleManualMatchApproval>()),
      );
      expect(await snapshot(), before);

      const teamA = ['member-0', 'member-2'];
      const teamB = ['member-1', 'member-3'];
      await expectLater(
        confirm(teamA: teamA, teamB: teamB, approval: approved),
        throwsA(isA<StaleManualMatchApproval>()),
      );
      expect(await snapshot(), before);

      await confirm(
        teamA: teamA,
        teamB: teamB,
        approval: (
          compatibilityRevision: approved.compatibilityRevision,
          teamA: (approved.teamA.$1, approved.teamB.$1),
          teamB: (approved.teamA.$2, approved.teamB.$2),
        ),
      );
      expect(
        {
          for (final assignment in await db.select(db.matchPlayers).get())
            assignment.playerSessionId: assignment.team,
        },
        {
          for (final id in teamA) id: MatchTeam.a,
          for (final id in teamB) id: MatchTeam.b,
        },
      );
    });

    test('rejects invalid teams and unavailable or removed members', () async {
      final before = await snapshot();
      await expectLater(confirm(teamA: ['member-0']), throwsArgumentError);
      await expectLater(
        confirm(teamB: ['member-0', 'member-3']),
        throwsArgumentError,
      );
      await expectLater(
        confirm(teamB: ['missing', 'member-3']),
        throwsStateError,
      );
      expect(await snapshot(), before);

      final member = db.update(db.playerSessions)
        ..where((row) => row.id.equals('member-0'));
      for (final status in AttendanceStatus.values.where((s) => !s.isWaiting)) {
        await member.write(PlayerSessionsCompanion(status: Value(status)));
        final afterChange = await snapshot();
        await expectLater(confirm(), throwsStateError);
        expect(await snapshot(), afterChange);
      }
      await member.write(
        PlayerSessionsCompanion(
          status: const Value(AttendanceStatus.present),
          removedAt: Value(now.millisecondsSinceEpoch),
        ),
      );
      final afterRemoval = await snapshot();
      await expectLater(confirm(), throwsStateError);
      expect(await snapshot(), afterRemoval);
    });

    test('rejects invalid court and session state atomically', () async {
      final before = await snapshot();
      await expectLater(confirm(courtId: 'missing'), throwsStateError);
      await expectLater(confirm(sessionId: 'missing'), throwsStateError);
      expect(await snapshot(), before);

      final source = (await db.select(db.sessions).getSingle()).toCompanion(
        true,
      );
      await db
          .into(db.sessions)
          .insert(source.copyWith(id: const Value('other')));
      await db
          .into(db.courts)
          .insert(
            CourtsCompanion.insert(
              id: 'other-court',
              sessionId: 'other',
              number: 1,
            ),
          );
      final otherSession = await snapshot();
      await expectLater(confirm(courtId: 'other-court'), throwsStateError);
      await expectLater(
        confirm(sessionId: 'other', courtId: 'other-court'),
        throwsStateError,
      );
      expect(await snapshot(), otherSession);

      final session = db.update(db.sessions)
        ..where((row) => row.id.equals('session'));
      for (final status in [SessionStatus.planned, SessionStatus.ended]) {
        await session.write(SessionsCompanion(status: Value(status)));
        final inactive = await snapshot();
        await expectLater(confirm(), throwsStateError);
        expect(await snapshot(), inactive);
      }
      await session.write(
        SessionsCompanion(
          status: const Value(SessionStatus.active),
          deletedAt: Value(now.millisecondsSinceEpoch),
        ),
      );
      final deleted = await snapshot();
      await expectLater(confirm(), throwsStateError);
      expect(await snapshot(), deleted);
      await session.write(const SessionsCompanion(deletedAt: Value(null)));
      await (db.update(db.courts)..where((row) => row.id.equals('court-1')))
          .write(const CourtsCompanion(isOperational: Value(false)));
      final closed = await snapshot();
      await expectLater(confirm(), throwsStateError);
      expect(await snapshot(), closed);
    });

    test(
      'rolls back a late event failure and retries with the same ID',
      () async {
        await db.customStatement("""
        CREATE TRIGGER reject_manual_event BEFORE INSERT ON session_events
        WHEN NEW.kind = 'confirmManualMatch'
        BEGIN SELECT RAISE(ABORT, 'manual event rejected'); END
      """);
        final before = await snapshot();
        await expectLater(
          confirm(),
          throwsA(containsSqlError('manual event rejected')),
        );
        expect(await snapshot(), before);
        await db.customStatement('DROP TRIGGER reject_manual_event');
        await confirm();
        expect(await db.select(db.matchPlayers).get(), hasLength(4));
      },
    );

    test(
      'queues on a busy court and starts after the court is freed',
      () async {
        await seedMatch('live', players: [4, 5, 6, 7]);
        await start('live');
        final roster = await db.select(db.playerSessions).get();
        await confirm();
        expect(await db.select(db.playerSessions).get(), roster);

        final beforeFailedStart = await snapshot();
        await expectLater(
          start('manual'),
          throwsA(
            containsSqlError('UNIQUE constraint failed: matches.court_id'),
          ),
        );
        expect(await snapshot(), beforeFailedStart);

        final handover = now.add(const Duration(minutes: 10));
        await repository.completeMatch(
          cmdId: 'complete-live',
          sessionId: 'session',
          matchId: 'live',
          now: handover,
        );
        await start('manual', at: handover);
        final match = await (db.select(
          db.matches,
        )..where((row) => row.id.equals('manual'))).getSingle();
        expect(match.status, MatchStatus.inProgress);
        expect(match.actualStartAt, handover.millisecondsSinceEpoch);
        final members =
            await (db.select(db.playerSessions)..where(
                  (row) => row.id.isIn([
                    'member-0',
                    'member-1',
                    'member-2',
                    'member-3',
                  ]),
                ))
                .get();
        expect(
          members.map((row) => row.status),
          everyElement(AttendanceStatus.playing),
        );
        expect(members.map((row) => row.waitingSince), everyElement(isNull));
        expect(members.map((row) => row.everPresent), everyElement(isTrue));
      },
    );

    test('concurrent replay of one command applies it once', () async {
      await Future.wait([confirm(), confirm()]);

      expect((await db.select(db.matches).getSingle()).id, 'manual');
      expect(await db.select(db.matchPlayers).get(), hasLength(4));
      expect((await db.select(db.sessions).getSingle()).version, 2);
      expect(await db.select(db.sessionEvents).get(), hasLength(2));
      expect(await db.select(db.appliedCommands).get(), hasLength(2));
    });

    test('only one competing confirmation locks a shared member', () async {
      final results = await Future.wait([
        confirm().then<Object?>((_) => null, onError: (Object error) => error),
        confirm(
          cmdId: 'competing',
          matchId: 'second',
          courtId: 'court-2',
          teamA: ['member-4', 'member-5'],
          teamB: ['member-6', 'member-3'],
        ).then<Object?>((_) => null, onError: (Object error) => error),
      ]);
      expect(results.whereType<Object>(), [
        containsSqlError(
          'UNIQUE constraint failed: match_players.player_session_id',
        ),
      ]);
      expect(await db.select(db.matches).get(), hasLength(1));
      expect(await db.select(db.matchPlayers).get(), hasLength(4));
      expect((await db.select(db.sessions).getSingle()).version, 2);
      expect(await db.select(db.sessionEvents).get(), hasLength(2));
      expect(await db.select(db.appliedCommands).get(), hasLength(2));
    });
  });

  test(
    'session snapshot follows courts, assignments and live match commits',
    () async {
      await repository.createSession(
        cmdId: 'other-session',
        sessionId: 'other',
        now: now,
        details: SessionDetails(
          name: 'Other',
          plannedStartAt: now,
          plannedEndAt: now.add(const Duration(hours: 1)),
          defaultMatchDurationMinutes: 15,
        ),
      );
      await db
          .into(db.courts)
          .insert(
            CourtsCompanion.insert(
              id: 'other-court',
              sessionId: 'other',
              number: 1,
            ),
          );
      await db
          .into(db.matches)
          .insert(
            MatchesCompanion.insert(
              id: 'other-match',
              sessionId: 'other',
              courtId: const Value('other-court'),
              status: MatchStatus.suggested,
              origin: MatchOrigin.auto,
              expectedDurationSec: 900,
            ),
          );
      await repository.addPlayer(
        cmdId: 'other-member',
        sessionId: 'other',
        membershipId: 'other-member',
        playerId: 'player-0',
        now: now,
      );
      await db
          .into(db.matchPlayers)
          .insert(
            MatchPlayersCompanion.insert(
              matchId: 'other-match',
              playerSessionId: 'other-member',
              team: MatchTeam.a,
            ),
          );
      await seedMatch('a-second-court', court: 'court-2', players: []);
      await db
          .into(db.courts)
          .insert(
            CourtsCompanion.insert(
              id: 'a-court',
              sessionId: 'session',
              number: 2,
            ),
          );
      await seedMatch('later', players: [], queuePosition: 1);
      await seedMatch('tie', players: []);
      await seedMatch('first', players: [1, 0, 3, 2]);
      await seedMatch('unassigned', court: null, players: []);

      final changes = StreamIterator(repository.watchSessionState('session'));
      addTearDown(changes.cancel);
      Future<SessionState> next() async {
        expect(await changes.moveNext(), isTrue);
        return changes.current!;
      }

      final initial = await next();
      expect(initial.courts.map((court) => (court.id, court.number)), [
        ('court-1', 1),
        ('a-court', 2),
        ('court-2', 2),
      ]);
      expect(initial.matches.map((match) => match.id), [
        'unassigned',
        'first',
        'tie',
        'later',
        'a-second-court',
      ]);
      expect(initial.players.map((player) => player.id), [
        for (var i = 0; i < 8; i++) 'member-$i',
      ]);
      expect(initial.matches.first.playerIds, isEmpty);
      final confirmed = initial.matches[1];
      expect(confirmed.status, MatchStatus.confirmed);
      expect(confirmed.origin, MatchOrigin.confirmed);
      expect(confirmed.actualStart, isNull);
      expect(confirmed.pausedAt, isNull);
      expect(confirmed.pausedTotalMs, 0);
      expect(confirmed.expectedDurationSec, 840);
      expect(confirmed.courtId, 'court-1');
      expect(initial.matches[3].queuePosition, 1);
      expect(confirmed.teamA, ['member-0', 'member-1']);
      expect(confirmed.teamB, ['member-2', 'member-3']);

      await (db.update(db.courts)..where((row) => row.id.equals('court-2')))
          .write(const CourtsCompanion(isOperational: Value(false)));
      expect((await next()).courts.last.isOperational, isFalse);
      await db
          .into(db.matchPlayers)
          .insert(
            MatchPlayersCompanion.insert(
              matchId: 'tie',
              playerSessionId: 'member-5',
              team: MatchTeam.b,
            ),
          );
      expect((await next()).matches[2].teamB, ['member-5']);

      await start('first');
      final started = await next();
      expect(started.matches[1].status, MatchStatus.inProgress);
      expect(started.matches[1].actualStart, now);
      expect(started.matches[1].actualStart!.isUtc, isTrue);
      final other = (await repository.watchSessionState('other').first)!;
      expect(other.players.single.id, 'other-member');
      expect(other.players.single.status, PlayerStatus.expected);
      expect(other.courts.single.id, 'other-court');
      expect(other.matches.single.id, 'other-match');
      expect(other.matches.single.teamA, ['other-member']);
      expect(
        started.players.take(4).map((player) => player.status),
        everyElement(PlayerStatus.playing),
      );
      final pause = now.add(const Duration(minutes: 2, milliseconds: 456));
      await (db.update(
        db.matches,
      )..where((row) => row.id.equals('first'))).write(
        MatchesCompanion(
          pausedAt: Value(pause.millisecondsSinceEpoch),
          pausedTotalMs: const Value(1234),
        ),
      );
      final paused = (await next()).matches[1];
      expect(paused.pausedAt, pause);
      expect(paused.pausedAt!.isUtc, isTrue);
      expect(paused.pausedTotalMs, 1234);

      await repository.completeMatch(
        cmdId: 'complete',
        sessionId: 'session',
        matchId: 'first',
        now: pause.add(const Duration(seconds: 5)),
      );
      final finished = await next();
      expect(finished.matches[1].status, MatchStatus.completed);
      expect(finished.matches[1].pausedAt, isNull);
      expect(finished.matches[1].pausedTotalMs, 6234);
      expect(finished.matches[1].playerIds, confirmed.playerIds);
      final player = finished.players.first;
      expect(player.completedGames, 1);
      expect(player.playMinutes, 1);
      expect(player.consecutiveGames, 1);
      expect(player.teammateCounts, {'member-1': 1});
      expect(player.opponentCounts, {'member-2': 1, 'member-3': 1});
      expect(player.waitingSince, pause.add(const Duration(seconds: 5)));
      final sharedProfile =
          (await repository.watchSessionState('other').first)!.players.single;
      expect(sharedProfile.completedGames, 0);
      expect(sharedProfile.teammateCounts, isEmpty);
      expect(sharedProfile.opponentCounts, isEmpty);
      expect(
        finished.players.take(4).map((player) => player.status),
        everyElement(PlayerStatus.waiting),
      );

      // Both memberships now have history. The foreign keys also allow
      // inconsistent rows that reference a match in a different session.
      await db.transaction(() async {
        await (db.update(
          db.matches,
        )..where((row) => row.id.equals('other-match'))).write(
          MatchesCompanion(
            status: const Value(MatchStatus.completed),
                actualStartAt: Value(now.millisecondsSinceEpoch),
                actualEndAt: Value(
                  now.add(const Duration(minutes: 3)).millisecondsSinceEpoch,
                ),
            playedDurationMs: const Value(180000),
          ),
        );
        await db.batch((batch) {
          batch.insertAll(db.playerGameHistory, [
            for (final (match, member) in [
              ('other-match', 'other-member'),
              ('other-match', 'member-0'),
              ('first', 'other-member'),
              ('tie', 'member-0'),
            ])
              PlayerGameHistoryCompanion.insert(
                matchId: match,
                playerSessionId: member,
                team: MatchTeam.a,
              ),
          ]);
        });
      });
      final localHistory = (await next()).players.first;
      expect(localHistory.completedGames, 1);
      expect(localHistory.playMinutes, 1);
      expect(localHistory.consecutiveGames, 1);
      expect(localHistory.teammateCounts, {'member-1': 1});
      expect(localHistory.opponentCounts, {'member-2': 1, 'member-3': 1});

      final otherHistory =
          (await repository.watchSessionState('other').first)!.players.single;
      expect(otherHistory.completedGames, 1);
      expect(otherHistory.playMinutes, 3);
      expect(otherHistory.consecutiveGames, 1);
      expect(otherHistory.teammateCounts, isEmpty);
      expect(otherHistory.opponentCounts, isEmpty);

      await repository.deleteSession(
        cmdId: 'delete',
        sessionId: 'session',
        now: pause.add(const Duration(minutes: 1)),
      );
      expect(await changes.moveNext(), isTrue);
      expect(changes.current, isNull);
    },
  );

  test(
    'snapshot orders recorded completions by end time and match ID',
    () async {
      Future<void> seedCompleted(String id, int endSecond) async {
        await seedMatch(id, status: MatchStatus.completed);
        await (db.update(db.matches)..where((row) => row.id.equals(id))).write(
          MatchesCompanion(
            actualStartAt: Value(now.millisecondsSinceEpoch),
            actualEndAt: Value(
              now.add(Duration(seconds: endSecond)).millisecondsSinceEpoch,
            ),
            playedDurationMs: const Value(35000),
          ),
        );
      }

      await seedCompleted('a-latest', 180);
      await seedCompleted('b-latest', 180);
      await seedCompleted('z-earliest', 60);
      await seedCompleted('legacy', 240);

      final changes = StreamIterator(repository.watchSessionState('session'));
      addTearDown(changes.cancel);
      expect(await changes.moveNext(), isTrue);
      for (final player in changes.current!.players) {
        expect(player.completedGames, 0);
        expect(player.playMinutes, 0);
        expect(player.consecutiveGames, 0);
        expect(player.teammateCounts, isEmpty);
        expect(player.opponentCounts, isEmpty);
      }

      await db.batch((batch) {
        batch.insertAll(db.playerGameHistory, [
          for (final (match, players) in [
            ('b-latest', [0, 4, 2, 3]),
            ('z-earliest', [1, 4, 2, 3]),
            ('a-latest', [0, 1, 2, 3]),
          ])
            for (final (index, player) in players.indexed)
              PlayerGameHistoryCompanion.insert(
                matchId: match,
                playerSessionId: 'member-$player',
                team: index < 2 ? MatchTeam.a : MatchTeam.b,
              ),
        ]);
      });
      expect(await changes.moveNext(), isTrue);
      final players = changes.current!.players;
      expect(players[0].completedGames, 2);
      expect(players[0].playMinutes, 1);
      expect(players[0].consecutiveGames, 2);
      expect(players[0].teammateCounts, {'member-1': 1, 'member-4': 1});
      expect(players[0].opponentCounts, {'member-2': 2, 'member-3': 2});
      expect(players[1].consecutiveGames, 0);
      expect(players[2].consecutiveGames, 3);
      expect(players[4].consecutiveGames, 1);
    },
  );

  test('snapshot skips rolled-back match and team changes', () async {
    await seedMatch('match', players: [0, 1]);
    final changes = StreamIterator(repository.watchSessionState('session'));
    addTearDown(changes.cancel);
    expect(await changes.moveNext(), isTrue);
    expect(changes.current!.matches.single.teamA, ['member-0', 'member-1']);

    final next = changes.moveNext();
    final rollback = StateError('roll back match edit');
    final match = db.update(db.matches)..where((row) => row.id.equals('match'));
    final assignment = db.delete(db.matchPlayers)
      ..where(
        (row) =>
            row.matchId.equals('match') &
            row.playerSessionId.equals('member-1'),
      );
    await expectLater(
      db.transaction(() async {
        await match.write(const MatchesCompanion(queuePosition: Value(9)));
        await assignment.go();
        throw rollback;
      }),
      throwsA(same(rollback)),
    );

    await db.transaction(() async {
      await match.write(const MatchesCompanion(queuePosition: Value(2)));
      await assignment.go();
    });
    expect(await next, isTrue);
    final committed = changes.current!.matches.single;
    expect(committed.queuePosition, 2);
    expect(committed.teamA, ['member-0']);
  });

  Future<void> pause(String cmdId, DateTime at, {String id = 'live'}) =>
      repository.pauseMatch(
        cmdId: cmdId,
        sessionId: 'session',
        matchId: id,
        now: at,
      );

  Future<void> resume(String cmdId, DateTime at) => repository.resumeMatch(
    cmdId: cmdId,
    sessionId: 'session',
    matchId: 'live',
    now: at,
  );

  test('pause and resume preserve live match timing across reopen', () async {
    final directory = await Directory.systemTemp.createTemp(
      'courtqueue_snapshot_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/courtqueue.sqlite');
    await db.close();
    final original = CourtQueueDatabase(NativeDatabase(file));
    final pause = now.add(const Duration(minutes: 2, milliseconds: 456));
    try {
      await seedSession(original);
      await seedMatch('live');
      await start('live');
      await repository.pauseMatch(
        cmdId: 'pause-live',
        sessionId: 'session',
        matchId: 'live',
        now: pause,
      );
    } finally {
      await original.close();
    }
    final reopened = CourtQueueDatabase(NativeDatabase(file));
    addTearDown(() async {
      if (identical(db, reopened)) await reopened.close();
    });
    db = reopened;
    repository = SessionRepository(reopened);
    final state = (await repository.watchSessionState('session').first)!;
    final match = state.matches.single;
    expect(match.id, 'live');
    expect(match.courtId, 'court-1');
    expect(match.status, MatchStatus.inProgress);
    expect(match.teamA, ['member-0', 'member-1']);
    expect(match.teamB, ['member-2', 'member-3']);
    expect(match.actualStart, now);
    expect(match.pausedAt, pause);
    expect(match.pausedTotalMs, 0);
    expect(match.expectedDurationSec, 840);
    final resumedAt = pause.add(const Duration(milliseconds: 2345));
    await resume('resume-live', resumedAt);

    final running =
        (await repository.watchSessionState('session').first)!.matches.single;
    expect(running.pausedAt, isNull);
    expect(running.pausedTotalMs, 2345);
    final frozenElapsed =
        match.pausedAt!.difference(match.actualStart!).inMilliseconds -
        match.pausedTotalMs;
    final resumedElapsed =
        resumedAt.difference(running.actualStart!).inMilliseconds -
        running.pausedTotalMs;
    expect(frozenElapsed, 120456);
    expect(resumedElapsed, frozenElapsed);

    await reopened.close();
    final afterResume = CourtQueueDatabase(NativeDatabase(file));
    addTearDown(afterResume.close);
    db = afterResume;
    repository = SessionRepository(afterResume);

    Future<void> completeAt(DateTime at) => repository.completeMatch(
      cmdId: 'complete-live',
      sessionId: 'session',
      matchId: 'live',
      now: at,
    );
    final before = await snapshot();
    await expectLater(
      completeAt(resumedAt.subtract(const Duration(milliseconds: 1))),
      throwsStateError,
    );
    expect(await snapshot(), before);

    await completeAt(resumedAt);
    final completed = await db.select(db.matches).getSingle();
    expect(completed.status, MatchStatus.completed);
    expect(completed.actualEndAt, resumedAt.millisecondsSinceEpoch);
    expect(completed.pausedTotalMs, 2345);
    expect(completed.playedDurationMs, frozenElapsed);
  });

  test(
    'pause cycles preserve locks and attendance and log once per ID',
    () async {
      await seedMatch('live');
      await start('live');
      await repository.setPlayerStatus(
        cmdId: 'depart',
        sessionId: 'session',
        membershipId: 'member-0',
        status: AttendanceStatus.departed,
        now: now,
      );
      final before = await snapshot();
      final firstPause = now.add(const Duration(seconds: 10));
      final secondPause = now.add(const Duration(seconds: 20));
      await pause('pause-1', firstPause);
      await resume('resume-1', firstPause.add(const Duration(seconds: 2)));
      await pause('pause-2', secondPause);
      final paused = await snapshot();
      await pause('pause-1', now.toLocal(), id: 'missing');
      await resume('resume-1', now.toLocal());
      expect(await snapshot(), paused);
      final match = await db.select(db.matches).getSingle();
      expect(match.status, MatchStatus.inProgress);
      expect(match.courtId, 'court-1');
      expect(match.pausedTotalMs, 2000);
      expect(paused.sublist(1, 4), before.sublist(1, 4));
      expect(
        (await db.select(db.matchPlayers).get()).map((row) => row.isLocked),
        everyElement(isTrue),
      );
      await resume('resume-2', secondPause.add(const Duration(seconds: 3)));
      final running = await db.select(db.matches).getSingle();
      expect(running.pausedAt, isNull);
      expect(running.pausedTotalMs, 5000);
      final after = await snapshot();
      expect(after.sublist(1, 4), before.sublist(1, 4));
      final sessionsBefore = (before[4] as List<Session>).single;
      expect(
        (await db.select(db.sessions).getSingle()).version,
        sessionsBefore.version + 4,
      );
      final events =
          await (db.select(db.sessionEvents)
                ..where(
                  (row) => row.kind.isInValues([
                    SessionCommandKind.pauseMatch,
                    SessionCommandKind.resumeMatch,
                  ]),
                )
                ..orderBy([(row) => OrderingTerm.asc(row.occurredAt)]))
              .get();
      expect(events.map((row) => row.cmdId), [
        'pause-1',
        'resume-1',
        'pause-2',
        'resume-2',
      ]);
      expect(events.map((row) => row.matchId), everyElement('live'));
      expect(events.first.occurredAt, firstPause.millisecondsSinceEpoch);

      await pause('pause-3', now.add(const Duration(seconds: 30)));
      await repository.completeMatch(
        cmdId: 'complete-live',
        sessionId: 'session',
        matchId: 'live',
        now: now.add(const Duration(seconds: 40)),
      );
      final completed = await db.select(db.matches).getSingle();
      expect(completed.status, MatchStatus.completed);
      expect(completed.pausedAt, isNull);
      expect(completed.pausedTotalMs, 15000);
      expect(completed.playedDurationMs, 25000);
    },
  );

  test(
    'invalid pause transitions and timestamps leave the ID retryable',
    () async {
      final at = now.add(const Duration(seconds: 10));
      final later = now.add(const Duration(seconds: 15));
      Future<void> reject(
        Future<void> Function() command,
        Matcher matcher,
      ) async {
        final before = await snapshot();
        await expectLater(command(), matcher);
        expect(await snapshot(), before);
      }

      await seedMatch('live');
      await reject(() => pause('pause', at), throwsStateError);
      await start('live');
      await reject(() => resume('resume', at), throwsStateError);
      await reject(() => pause('pause', at.toLocal()), throwsArgumentError);
      await reject(
        () => pause('pause', now.subtract(const Duration(milliseconds: 1))),
        throwsStateError,
      );
      await pause('pause', at);
      await reject(() => pause('next-pause', later), throwsStateError);
      await reject(
        () => resume('resume', later.toLocal()),
        throwsArgumentError,
      );
      await reject(() => resume('resume', now), throwsStateError);
      await resume('resume', later);
      await reject(() => pause('next-pause', at), throwsStateError);
      await pause('next-pause', later);
    },
  );

  test('event insertion failures roll back both pause and resume', () async {
    await seedMatch('live');
    await start('live');
    final at = now.add(const Duration(seconds: 10));
    for (final (kind, command) in [
      ('pauseMatch', () => pause('pause', now)),
      ('resumeMatch', () => resume('resume', at)),
    ]) {
      await db.customStatement("""
        CREATE TRIGGER reject_pause_event BEFORE INSERT ON session_events
        WHEN NEW.kind = '$kind'
        BEGIN SELECT RAISE(ABORT, 'pause event rejected'); END
      """);
      final before = await snapshot();
      await expectLater(
        command(),
        throwsA(containsSqlError('pause event rejected')),
      );
      expect(await snapshot(), before);
      await db.customStatement('DROP TRIGGER reject_pause_event');
      await command();
    }
    final match = await db.select(db.matches).getSingle();
    expect(match.pausedAt, isNull);
    expect(match.pausedTotalMs, 10000);
  });

  test('same-millisecond pause and resume accrue no paused time', () async {
    await seedMatch('live');
    await start('live');
    final version = (await db.select(db.sessions).getSingle()).version;

    await pause('same-pause', now);
    final paused = await db.select(db.matches).getSingle();
    expect(paused.pausedAt, now.millisecondsSinceEpoch);
    expect(paused.pausedTotalMs, 0);

    await resume('same-resume', now.add(const Duration(microseconds: 999)));
    final running = await db.select(db.matches).getSingle();
    expect(running.pausedAt, isNull);
    expect(running.pausedTotalMs, 0);
    expect(running.actualStartAt, paused.actualStartAt);
    expect((await db.select(db.sessions).getSingle()).version, version + 2);
    final events = await (db.select(
      db.sessionEvents,
    )..where((row) => row.cmdId.isIn(['same-pause', 'same-resume']))).get();
    expect(events, hasLength(2));
    expect(
      events.map((event) => event.occurredAt),
      everyElement(now.millisecondsSinceEpoch),
    );
  });

  for (final resumeFirst in [true, false]) {
    test(
      'competing resume and completion (resume first: $resumeFirst)',
      () async {
        await seedMatch('live');
        await start('live');
        await pause('pause', now.add(const Duration(seconds: 10)));
        final version = (await db.select(db.sessions).getSingle()).version;
        final resumedAt = now.add(const Duration(seconds: 15));
        final endedAt = now.add(const Duration(seconds: 20));
        Future<void> finish() => repository.completeMatch(
          cmdId: 'complete',
          sessionId: 'session',
          matchId: 'live',
          now: endedAt,
        );
        Future<void> unpause() => resume('resume', resumedAt);
        Future<Object?> outcome(Future<void> Function() command) => command()
            .then<Object?>((_) => null, onError: (Object error) => error);

        final results = await Future.wait([
          outcome(resumeFirst ? unpause : finish),
          outcome(resumeFirst ? finish : unpause),
        ]);
        expect(results, [null, resumeFirst ? null : isA<StateError>()]);

        final match = await db.select(db.matches).getSingle();
        expect(match.status, MatchStatus.completed);
        expect(match.actualEndAt, endedAt.millisecondsSinceEpoch);
        expect(match.pausedAt, isNull);
        expect(match.pausedTotalMs, resumeFirst ? 5000 : 10000);
        expect(match.playedDurationMs, resumeFirst ? 15000 : 10000);
        expect(await db.select(db.playerGameHistory).get(), hasLength(4));
        expect(
          (await db.select(db.matchPlayers).get()).map((row) => row.isLocked),
          everyElement(isFalse),
        );
        expect(
          (await db.select(db.sessions).getSingle()).version,
          version + (resumeFirst ? 2 : 1),
        );
        final after = await snapshot();
        await finish();
        if (resumeFirst) {
          await unpause();
        } else {
          await expectLater(unpause(), throwsStateError);
        }
        expect(await snapshot(), after);
      },
    );
  }

  group('cancelMatch', () {
    final end = now.add(const Duration(minutes: 10));

    Future<void> cancel({
      String cmdId = 'cancel',
      String matchId = 'first',
      String sessionId = 'session',
      DateTime? at,
    }) => repository.cancelMatch(
      cmdId: cmdId,
      sessionId: sessionId,
      matchId: matchId,
      now: at ?? end,
    );

    for (final status in [MatchStatus.confirmed, MatchStatus.ready]) {
      test('cancels a $status match and preserves queue timestamps', () async {
        await seedMatch('first', status: status, locked: true);
        final members = await db.select(db.playerSessions).get();
        final teams = await db.select(db.matchPlayers).get();
        final before = await snapshot();
        await cancel(cmdId: 'session');
        expect(await snapshot(), before);

        await cancel();
        final match = await db.select(db.matches).getSingle();
        expect(match.status, MatchStatus.cancelled);
        expect(match.courtId, 'court-1');
        expect(match.actualStartAt, isNull);
        expect(match.actualEndAt, isNull);
        expect(await db.select(db.playerSessions).get(), members);
        expect(await db.select(db.matchPlayers).get(), [
          for (final row in teams) row.copyWith(isLocked: false),
        ]);
        expect(await db.select(db.playerGameHistory).get(), isEmpty);

        final event = await (db.select(
          db.sessionEvents,
        )..where((row) => row.cmdId.equals('cancel'))).getSingle();
        expect(event.kind, SessionCommandKind.cancelMatch);
        expect(event.sessionId, 'session');
        expect(event.matchId, 'first');
        expect(event.occurredAt, end.millisecondsSinceEpoch);
        expect((await db.select(db.sessions).getSingle()).version, 2);
        final after = await snapshot();
        await cancel(at: end.toLocal());
        await expectLater(cancel(cmdId: 'another'), throwsStateError);
        await expectLater(start('first'), throwsStateError);
        expect(await snapshot(), after);
      });
    }

    for (final paused in [false, true]) {
      test('releases a ${paused ? 'paused' : 'running'} match', () async {
        await seedMatch('first');
        await start('first');
        await seedMatch('second', court: 'court-2', players: [4, 5, 6, 7]);
        await start('second');
        await seedMatch('overlap', players: [0, 4, 5, 6]);
        await cancel(cmdId: 'cancel-overlap', matchId: 'overlap');
        final changeAt = now.add(const Duration(minutes: 3));
        if (paused) await pause('pause-first', changeAt, id: 'first');
        await repository.setPlayerStatus(
          cmdId: 'break',
          sessionId: 'session',
          membershipId: 'member-0',
          status: AttendanceStatus.onBreak,
          now: changeAt,
        );
        final members = await db.select(db.playerSessions).get();
        final teams = await db.select(db.matchPlayers).get();

        await cancel();
        final match = await (db.select(
          db.matches,
        )..where((row) => row.id.equals('first'))).getSingle();
        expect(match.status, MatchStatus.cancelled);
        expect(match.actualStartAt, now.millisecondsSinceEpoch);
        expect(match.actualEndAt, end.millisecondsSinceEpoch);
        expect(match.pausedAt, isNull);
        expect(match.pausedTotalMs, paused ? 420000 : 0);
        expect(match.playedDurationMs, isNull);
        expect(await db.select(db.playerGameHistory).get(), isEmpty);
        expect(await db.select(db.matchPlayers).get(), [
          for (final row in teams)
            row.matchId == 'first' ? row.copyWith(isLocked: false) : row,
        ]);
        expect(await db.select(db.playerSessions).get(), [
          for (final member in members)
            if (['member-1', 'member-2', 'member-3'].contains(member.id))
              member.copyWith(
                status: AttendanceStatus.waiting,
                waitingSince: Value(end.millisecondsSinceEpoch),
              )
            else
              member,
        ]);
        await seedMatch('next', players: [0, 1, 2, 3], locked: true);
        await repository.setPlayerStatus(
          cmdId: 'return',
          sessionId: 'session',
          membershipId: 'member-0',
          status: AttendanceStatus.waiting,
          now: end,
        );
        await start('next', at: end);
      });
    }

    test(
      'rejects invalid states, ownership, and timing without writes',
      () async {
        await seedMatch('first');
        await seedMatch('suggested', status: MatchStatus.suggested);
        await seedMatch('completed', status: MatchStatus.completed);
        await start('first');
        final pauseAt = now.add(const Duration(minutes: 2));
        await pause('pause-first', pauseAt, id: 'first');
        final before = await snapshot();
        await expectLater(cancel(matchId: 'suggested'), throwsStateError);
        await expectLater(cancel(matchId: 'completed'), throwsStateError);
        await expectLater(cancel(matchId: 'missing'), throwsStateError);
        await expectLater(cancel(sessionId: 'missing'), throwsStateError);
        await expectLater(cancel(at: now), throwsStateError);
        await expectLater(cancel(at: end.toLocal()), throwsArgumentError);
        expect(await snapshot(), before);
        await cancel();
      },
    );

    test(
      'rolls back after an audit insert failure and retries the same ID',
      () async {
        await seedMatch('first');
        await start('first');
        await db.customStatement("""
        CREATE TRIGGER reject_cancellation_event BEFORE INSERT ON session_events
        WHEN NEW.kind = 'cancelMatch'
        BEGIN SELECT RAISE(ABORT, 'cancellation event rejected'); END
      """);
        final before = await snapshot();
        await expectLater(
          cancel(),
          throwsA(containsSqlError('cancellation event rejected')),
        );
        expect(await snapshot(), before);
        await db.customStatement('DROP TRIGGER reject_cancellation_event');
        await cancel();
        expect(await db.select(db.playerGameHistory).get(), isEmpty);
        expect((await db.select(db.sessions).getSingle()).version, 3);
      },
    );
  });

  group('competing cancellation and completion', () {
    for (final cancelFirst in [true, false]) {
      test(
        'only the first command commits (cancel first: $cancelFirst)',
        () async {
          await seedMatch('first');
          await start('first');
          final end = now.add(const Duration(minutes: 10));
          Future<void> cancel() => repository.cancelMatch(
            cmdId: 'cancel',
            sessionId: 'session',
            matchId: 'first',
            now: end,
          );
          Future<void> complete() => repository.completeMatch(
            cmdId: 'complete',
            sessionId: 'session',
            matchId: 'first',
            now: end,
          );
          final winner = cancelFirst ? cancel : complete;
          final loser = cancelFirst ? complete : cancel;
          await Future.wait([
            winner(),
            expectLater(loser(), throwsStateError),
            winner(),
          ]);

          final match = await db.select(db.matches).getSingle();
          expect(
            match.status,
            cancelFirst ? MatchStatus.cancelled : MatchStatus.completed,
          );
          expect(
            await db.select(db.playerGameHistory).get(),
            hasLength(cancelFirst ? 0 : 4),
          );
          expect(await db.select(db.appliedCommands).get(), hasLength(3));
          final events = await db.select(db.sessionEvents).get();
          expect(events, hasLength(3));
          expect(
            events
                .where((event) => event.matchId == 'first')
                .map((event) => event.kind),
            [
              cancelFirst
                  ? SessionCommandKind.cancelMatch
                  : SessionCommandKind.completeMatch,
            ],
          );
          expect((await db.select(db.sessions).getSingle()).version, 3);
        },
      );
    }
  });

  group('completeMatch', () {
    final end = now.add(const Duration(minutes: 10, milliseconds: 123));

    Future<void> complete({
      String id = 'first',
      String cmdId = 'complete-first',
      DateTime? at,
    }) => repository.completeMatch(
      cmdId: cmdId,
      sessionId: 'session',
      matchId: id,
      now: at ?? end,
    );

    setUp(() async {
      await seedMatch('first');
    });

    test(
      'rejects completion before the latest resume and allows retry',
      () async {
        await seedMatch('live', court: 'court-2', players: [4, 5, 6, 7]);
        await start('live');
        DateTime at(int seconds) => now.add(Duration(seconds: seconds));
        await pause('pause-1', at(2));
        await resume('resume-1', at(4));
        await pause('pause-2', at(10));
        await resume('resume-2', at(20));

        final before = await snapshot();
        await expectLater(complete(id: 'live', at: at(15)), throwsStateError);
        expect(await snapshot(), before);

        await complete(id: 'live', at: at(20));
        final completed = await (db.select(
          db.matches,
        )..where((row) => row.id.equals('live'))).getSingle();
        expect(completed.status, MatchStatus.completed);
        expect(completed.actualEndAt, at(20).millisecondsSinceEpoch);
        expect(completed.pausedTotalMs, 12000);
        expect(completed.playedDurationMs, 8000);
      },
    );

    test(
      'records teams and played time, and frees the court and players',
      () async {
        await start('first');
        await db
            .update(db.matches)
            .write(const MatchesCompanion(pausedTotalMs: Value(5000)));
        final before = await snapshot();
        await complete(cmdId: 'start-first');
        expect(await snapshot(), before);
        await complete();

        final match = await db.select(db.matches).getSingle();
        expect(match.status, MatchStatus.completed);
        expect(match.courtId, 'court-1');
        expect(match.actualStartAt, now.millisecondsSinceEpoch);
        expect(match.actualEndAt, end.millisecondsSinceEpoch);
        expect(match.playedDurationMs, 595123);
        expect(match.pausedTotalMs, 5000);
        final assignments = await db.select(db.matchPlayers).get();
        final history = await db.select(db.playerGameHistory).get();
        const teams = {
          'member-0': MatchTeam.a,
          'member-1': MatchTeam.a,
          'member-2': MatchTeam.b,
          'member-3': MatchTeam.b,
        };
        expect({
          for (final row in assignments) row.playerSessionId: row.team,
        }, teams);
        expect({
          for (final row in history) row.playerSessionId: row.team,
        }, teams);
        expect(assignments.map((row) => row.isLocked), everyElement(false));
        expect(history.map((row) => row.matchId), everyElement('first'));
        final roster = await db.select(db.playerSessions).get();
        for (final member in roster.where((row) => teams.containsKey(row.id))) {
          expect(member.status, AttendanceStatus.waiting);
          expect(member.waitingSince, end.millisecondsSinceEpoch);
          expect(member.everPresent, isTrue);
        }
        final event = await (db.select(
          db.sessionEvents,
        )..where((row) => row.cmdId.equals('complete-first'))).getSingle();
        expect(event.kind, SessionCommandKind.completeMatch);
        expect(event.sessionId, 'session');
        expect(event.matchId, 'first');
        expect(event.occurredAt, end.millisecondsSinceEpoch);
        expect((await db.select(db.sessions).getSingle()).version, 3);

        final after = await snapshot();
        await complete(at: end.toLocal());
        expect(await snapshot(), after);
        await seedMatch('next');
        await start('next', at: end);
      },
    );

    test(
      'includes a still-open pause and preserves changed attendance',
      () async {
        await start('first');
        final pausedAt = end.subtract(const Duration(minutes: 2));
        await db
            .update(db.matches)
            .write(
              MatchesCompanion(
                pausedAt: Value(pausedAt.millisecondsSinceEpoch),
                pausedTotalMs: const Value(5000),
              ),
            );
        await repository.setPlayerStatus(
          cmdId: 'depart',
          sessionId: 'session',
          membershipId: 'member-0',
          status: AttendanceStatus.departed,
          now: pausedAt,
        );
        final member = db.select(db.playerSessions)
          ..where((row) => row.id.equals('member-0'));
        final departed = await member.getSingle();
        await complete();
        final match = await db.select(db.matches).getSingle();
        expect(match.pausedAt, isNull);
        expect(match.pausedTotalMs, 125000);
        expect(match.playedDurationMs, 475123);
        expect(await member.getSingle(), departed);
        expect(await db.select(db.playerGameHistory).get(), hasLength(4));
      },
    );

    test('allows zero played time when paused from the start', () async {
      await start('first');
      await db
          .update(db.matches)
          .write(MatchesCompanion(pausedAt: Value(now.millisecondsSinceEpoch)));

      await complete();

      final match = await db.select(db.matches).getSingle();
      expect(match.playedDurationMs, 0);
      expect(match.pausedTotalMs, end.difference(now).inMilliseconds);
      expect(await db.select(db.playerGameHistory).get(), hasLength(4));
    });

    test('rejects invalid state, timing and assignments atomically', () async {
      Future<void> rejects(
        Future<void> Function() command,
        Matcher error,
      ) async {
        final before = await snapshot();
        await expectLater(command(), error);
        expect(await snapshot(), before);
      }

      await rejects(() => complete(), throwsStateError);
      await start('first');
      await rejects(() => complete(at: end.toLocal()), throwsArgumentError);
      await rejects(
        () => complete(at: now.subtract(const Duration(milliseconds: 1))),
        throwsStateError,
      );
      final match = db.update(db.matches);
      await match.write(const MatchesCompanion(pausedTotalMs: Value(600124)));
      await rejects(() => complete(), throwsStateError);
      await match.write(
        MatchesCompanion(
          pausedTotalMs: const Value(0),
          pausedAt: Value(end.millisecondsSinceEpoch + 1),
        ),
      );
      await rejects(() => complete(), throwsStateError);
      await match.write(const MatchesCompanion(pausedAt: Value(null)));

      final assignment = db.update(db.matchPlayers)
        ..where((row) => row.playerSessionId.equals('member-0'));
      await assignment.write(
        const MatchPlayersCompanion(isLocked: Value(false)),
      );
      await rejects(() => complete(), throwsStateError);
      await assignment.write(
        const MatchPlayersCompanion(
          isLocked: Value(true),
          team: Value(MatchTeam.b),
        ),
      );
      await rejects(() => complete(), throwsStateError);
      await (db.delete(
        db.matchPlayers,
      )..where((row) => row.playerSessionId.equals('member-0'))).go();
      await rejects(() => complete(), throwsStateError);
      await db
          .into(db.matchPlayers)
          .insert(
            MatchPlayersCompanion.insert(
              matchId: 'first',
              playerSessionId: 'member-0',
              team: MatchTeam.a,
              isLocked: const Value(true),
            ),
          );
      await complete();
    });

    test(
      'late event failure rolls back history and leaves the ID retryable',
      () async {
        await start('first');
        await db.customStatement("""
        CREATE TRIGGER reject_completion_event BEFORE INSERT ON session_events
        WHEN NEW.kind = 'completeMatch'
        BEGIN SELECT RAISE(ABORT, 'completion event rejected'); END
      """);
        final before = await snapshot();
        await expectLater(
          complete(),
          throwsA(containsSqlError('completion event rejected')),
        );
        expect(await snapshot(), before);
        await db.customStatement('DROP TRIGGER reject_completion_event');
        await complete();
        expect(await db.select(db.playerGameHistory).get(), hasLength(4));
      },
    );

    test('one completion wins when commands race for the same match', () async {
      await start('first');
      final results = await Future.wait([
        complete().then<Object?>((_) => null, onError: (Object error) => error),
        complete(cmdId: 'competing')
            .then<Object?>((_) => null, onError: (Object error) => error),
        complete().then<Object?>((_) => null, onError: (Object error) => error),
      ]);
      expect(results, [null, isA<StateError>(), null]);
      expect(await db.select(db.playerGameHistory).get(), hasLength(4));
      expect(await db.select(db.appliedCommands).get(), hasLength(3));
      expect(await db.select(db.sessionEvents).get(), hasLength(3));
      expect((await db.select(db.sessions).getSingle()).version, 3);
    });

    test('simultaneous completions on different courts both commit', () async {
      await seedMatch('second', court: 'court-2', players: [4, 5, 6, 7]);
      await start('first');
      await start('second');
      await Future.wait([
        complete(),
        complete(id: 'second', cmdId: 'complete-second'),
      ]);
      expect(await db.select(db.playerGameHistory).get(), hasLength(8));
      expect((await db.select(db.sessions).getSingle()).version, 5);
    });
  });

  test(
    'starts confirmed match, preserves teams and ignores shared command IDs',
    () async {
      await seedMatch('first', locked: true);
      final before = await snapshot();
      await start('first', cmdId: 'session');
      expect(await snapshot(), before);
      await start('first');
      final match = await db.select(db.matches).getSingle();
      expect(match.status, MatchStatus.inProgress);
      expect(match.actualStartAt, now.millisecondsSinceEpoch);
      final assignments = await db.select(db.matchPlayers).get();
      expect(
        {for (final row in assignments) row.playerSessionId: row.team},
        {
          'member-0': MatchTeam.a,
          'member-1': MatchTeam.a,
          'member-2': MatchTeam.b,
          'member-3': MatchTeam.b,
        },
      );
      expect(assignments.every((row) => row.isLocked), isTrue);
      final roster = await db.select(db.playerSessions).get();
      for (final member in roster.take(4)) {
        expect(member.status, AttendanceStatus.playing);
        expect(member.waitingSince, isNull);
        expect(member.everPresent, isTrue);
      }
      expect((await db.select(db.sessions).getSingle()).version, 2);
      final event = await (db.select(
        db.sessionEvents,
      )..where((row) => row.cmdId.equals('start-first'))).getSingle();
      expect(event.kind, SessionCommandKind.startMatch);
      expect(event.sessionId, 'session');
      expect(event.occurredAt, now.millisecondsSinceEpoch);
      final after = await snapshot();
      await start('first', at: now.add(const Duration(minutes: 1)));
      expect(await snapshot(), after);
    },
  );

  test('simultaneous starts on separate courts both commit', () async {
    await seedMatch('first');
    await seedMatch(
      'second',
      court: 'court-2',
      status: MatchStatus.ready,
      players: [4, 5, 6, 7],
    );
    await Future.wait([start('first'), start('second')]);
    expect(
      (await db.select(db.matches).get()).map((row) => row.status),
      everyElement(MatchStatus.inProgress),
    );
    expect(
      (await db.select(db.matchPlayers).get()).map((row) => row.isLocked),
      everyElement(true),
    );
    expect((await db.select(db.sessions).getSingle()).version, 3);
  });

  test('simultaneous starts on one court commit only once', () async {
    await seedMatch('first');
    await seedMatch('second', players: [4, 5, 6, 7]);
    final results = await Future.wait([
      for (final id in ['first', 'second'])
        start(id).then<Object?>((_) => null, onError: (Object error) => error),
    ]);
    expect(
      results.whereType<Exception>().single,
      containsSqlError('UNIQUE constraint failed: matches.court_id'),
    );
    final matches = await db.select(db.matches).get();
    final rejected = matches.singleWhere(
      (row) => row.status == MatchStatus.confirmed,
    );
    expect(rejected.actualStartAt, isNull);
    expect((await db.select(db.sessions).getSingle()).version, 2);
    expect(await db.select(db.appliedCommands).get(), hasLength(2));
    expect(await db.select(db.sessionEvents).get(), hasLength(2));
  });

  test(
    'simultaneous replay records one start and keeps the first time',
    () async {
      await seedMatch('first');
      final firstTime = now.add(const Duration(milliseconds: 731));
      await Future.wait([
        start('first', at: firstTime),
        start('first', at: firstTime.add(const Duration(seconds: 1))),
      ]);
      expect(
        (await db.select(db.matches).getSingle()).actualStartAt,
        firstTime.millisecondsSinceEpoch,
      );
      final event =
          await (db.select(db.sessionEvents)..where(
                (row) => row.kind.equalsValue(SessionCommandKind.startMatch),
              ))
              .getSingle();
      expect(event.occurredAt, firstTime.millisecondsSinceEpoch);
      expect((await db.select(db.sessions).getSingle()).version, 2);
      expect(await db.select(db.appliedCommands).get(), hasLength(2));
    },
  );

  test('simultaneous starts cannot share a player across courts', () async {
    await seedMatch('first');
    await seedMatch('second', court: 'court-2', players: [3, 4, 5, 6]);
    final results = await Future.wait([
      for (final id in ['first', 'second'])
        start(id).then<Object?>((_) => null, onError: (Object error) => error),
    ]);
    expect(results.first, isNull);
    expect(results.last, isA<StateError>());
    final rejected = await (db.select(
      db.matches,
    )..where((row) => row.id.equals('second'))).getSingle();
    expect(rejected.status, MatchStatus.confirmed);
    expect(rejected.actualStartAt, isNull);
    final assignments = await (db.select(
      db.matchPlayers,
    )..where((row) => row.matchId.equals('second'))).get();
    expect(assignments.map((row) => row.isLocked), everyElement(false));
    final members = await (db.select(
      db.playerSessions,
    )..where((row) => row.id.isIn(['member-4', 'member-5', 'member-6']))).get();
    expect(members.where((member) => member.status.isWaiting), hasLength(3));
    expect((await db.select(db.sessions).getSingle()).version, 2);
    expect(await db.select(db.appliedCommands).get(), hasLength(2));
    expect(await db.select(db.sessionEvents).get(), hasLength(2));
  });

  test('rejects local time atomically and accepts a UTC retry', () async {
    await seedMatch('first');
    final before = await snapshot();
    await expectLater(start('first', at: now.toLocal()), throwsArgumentError);
    expect(await snapshot(), before);
    await start('first');
    expect(
      (await db.select(db.matches).getSingle()).actualStartAt,
      now.millisecondsSinceEpoch,
    );
  });

  test('a competing locked assignment rolls back the match update', () async {
    await seedMatch('first');
    await seedMatch(
      'second',
      court: 'court-2',
      players: [3, 4, 5, 6],
      locked: true,
    );
    final before = await snapshot();
    await expectLater(
      start('first'),
      throwsA(
        containsSqlError(
          'UNIQUE constraint failed: match_players.player_session_id',
        ),
      ),
    );
    expect(await snapshot(), before);
  });

  test('late event failure rolls back all changes and allows retry', () async {
    await seedMatch('first');
    await db.customStatement("""
      CREATE TRIGGER reject_start_event BEFORE INSERT ON session_events
      WHEN NEW.kind = 'startMatch'
      BEGIN SELECT RAISE(ABORT, 'start event rejected'); END
    """);
    final before = await snapshot();
    await expectLater(
      start('first'),
      throwsA(containsSqlError('start event rejected')),
    );
    expect(await snapshot(), before);
    await db.customStatement('DROP TRIGGER reject_start_event');
    await start('first');
    expect(
      (await db.select(db.matches).getSingle()).status,
      MatchStatus.inProgress,
    );
  });

  for (final status in [
    MatchStatus.suggested,
    MatchStatus.completed,
    MatchStatus.cancelled,
  ]) {
    test('rejects a $status match atomically', () async {
      await seedMatch('first', status: status);
      final before = await snapshot();
      await expectLater(start('first'), throwsStateError);
      expect(await snapshot(), before);
    });
  }

  test('rejects invalid team sizes and an unassigned court', () async {
    await seedMatch('short', players: [0, 1, 2]);
    await seedMatch('uneven', teamASize: 3);
    await seedMatch('unassigned', court: null);
    final before = await snapshot();
    for (final id in ['short', 'uneven', 'unassigned']) {
      await expectLater(start(id), throwsStateError);
      expect(await snapshot(), before);
    }
  });

  test(
    'rejects nonoperational courts, unavailable members and inactive sessions',
    () async {
      await seedMatch('first');
      await (db.update(db.courts)..where((row) => row.id.equals('court-1')))
          .write(const CourtsCompanion(isOperational: Value(false)));
      final closedCourt = await snapshot();
      await expectLater(start('first'), throwsStateError);
      expect(await snapshot(), closedCourt);
      await db
          .update(db.courts)
          .write(const CourtsCompanion(isOperational: Value(true)));

      final member = db.update(db.playerSessions)
        ..where((row) => row.id.equals('member-0'));
      for (final status in [
        AttendanceStatus.expected,
        AttendanceStatus.playing,
        AttendanceStatus.onBreak,
        AttendanceStatus.departed,
      ]) {
        await member.write(PlayerSessionsCompanion(status: Value(status)));
        final before = await snapshot();
        await expectLater(start('first'), throwsStateError);
        expect(await snapshot(), before);
      }
      await member.write(
        PlayerSessionsCompanion(
          status: const Value(AttendanceStatus.present),
          removedAt: Value(now.millisecondsSinceEpoch),
        ),
      );
      final removed = await snapshot();
      await expectLater(start('first'), throwsStateError);
      expect(await snapshot(), removed);
      await member.write(const PlayerSessionsCompanion(removedAt: Value(null)));

      await db
          .update(db.sessions)
          .write(const SessionsCompanion(status: Value(SessionStatus.ended)));
      final ended = await snapshot();
      await expectLater(start('first'), throwsStateError);
      expect(await snapshot(), ended);
    },
  );
}
