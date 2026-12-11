import 'dart:convert';

import 'package:badminton_queue/badminton_queue.dart'
    show MatchProposal, SchedulePlan, Verdict;
import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 6);
  late CourtQueueDatabase db;
  late SessionRepository repository;

  Future<void> seedSession(String id) => repository.createSession(
    cmdId: 'create-$id',
    sessionId: id,
    details: SessionDetails(
      name: id,
      status: SessionStatus.active,
      plannedStartAt: now,
      plannedEndAt: now.add(const Duration(hours: 1)),
      defaultMatchDurationMinutes: 15,
    ),
    now: now,
  );

  setUp(() async {
    db = CourtQueueDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    repository = SessionRepository(db);
    await seedSession('session');
    await seedSession('other');
    for (final (id, session, number) in [
      ('court', 'session', 1),
      ('second', 'session', 2),
      ('foreign', 'other', 1),
    ]) {
      await db
          .into(db.courts)
          .insert(
            CourtsCompanion.insert(id: id, sessionId: session, number: number),
          );
    }
    for (var i = 0; i < 9; i++) {
      await db
          .into(db.players)
          .insert(
            PlayersCompanion.insert(
              id: 'p$i',
              name: 'Player $i',
              skillLevel: 2,
            ),
          );
      await db
          .into(db.playerSessions)
          .insert(
            PlayerSessionsCompanion.insert(
              id: 'm$i',
              sessionId: i == 8 ? 'other' : 'session',
              playerId: 'p$i',
              status: AttendanceStatus.waiting,
            ),
          );
    }
  });

  Future<void> seedMatch(
    String id, {
    String court = 'court',
    int slot = 0,
    int firstPlayer = 0,
    MatchStatus status = MatchStatus.suggested,
    MatchOrigin origin = MatchOrigin.auto,
    bool locked = false,
  }) async {
    await db
        .into(db.matches)
        .insert(
          MatchesCompanion.insert(
            id: id,
            sessionId: court == 'foreign' ? 'other' : 'session',
            courtId: Value(court),
            status: status,
            origin: origin,
            queuePosition: Value(slot),
            actualStartAt: Value.absentIfNull(
              status == MatchStatus.inProgress
                  ? now.millisecondsSinceEpoch
                  : null,
            ),
            expectedDurationSec: 900,
          ),
        );
    await db
        .into(db.matchPlayers)
        .insert(
          MatchPlayersCompanion.insert(
            matchId: id,
            playerSessionId: 'm$firstPlayer',
            team: MatchTeam.a,
            isLocked: Value(locked),
          ),
        );
  }

  Future<int> version() async =>
      (await repository.watchSession('session').first)!.version;

  group('reorder court suggestions', () {
    Future<void> reorder(
      List<String> ids, {
      String court = 'court',
      int version = 1,
    }) => repository.reorderCourtSuggestions(
      cmdId: 'reorder',
      sessionId: 'session',
      courtId: court,
      sessionVersion: version,
      orderedMatchIds: ids,
      now: now,
    );

    setUp(() async {
      await seedMatch('first', slot: 1);
      await seedMatch('last', slot: 8, firstPlayer: 1);
      await seedMatch('locked', slot: 2, firstPlayer: 2, locked: true);
      await seedMatch('manual', slot: 3, origin: MatchOrigin.manual);
      await seedMatch('confirmed', slot: 4, status: MatchStatus.confirmed);
      await seedMatch('active', slot: 5, status: MatchStatus.inProgress);
      await seedMatch('completed', slot: 6, status: MatchStatus.completed);
      await seedMatch('elsewhere', court: 'second');
      await seedMatch('foreign-match', court: 'foreign', firstPlayer: 8);
    });

    test('commits existing positions and ignores replay', () async {
      final matches = await db.select(db.matches).get();
      final assignments = await db.select(db.matchPlayers).get();
      final players = await db.select(db.players).get();
      await reorder(['last', 'first']);
      final expected = [
        for (final row in matches)
          switch (row.id) {
            'first' => row.copyWith(queuePosition: 8),
            'last' => row.copyWith(queuePosition: 1),
            _ => row,
          },
      ];
      expect(await db.select(db.matches).get(), unorderedEquals(expected));
      expect(await db.select(db.matchPlayers).get(), assignments);
      expect(await db.select(db.players).get(), players);
      expect(await version(), 2);
      final events = await db.select(db.sessionEvents).get();
      final event = events.singleWhere((row) => row.cmdId == 'reorder');
      expect(event.kind, SessionCommandKind.reorderCourtSuggestions);
      expect(event.sessionId, 'session');
      expect(event.occurredAt, now.millisecondsSinceEpoch);

      await reorder(['first', 'last']);
      expect(await db.select(db.matches).get(), unorderedEquals(expected));
      expect(await db.select(db.sessionEvents).get(), events);
      expect(await version(), 2);
    });

    test(
      'rejects incomplete, duplicate, protected, foreign and stale input',
      () async {
        final matches = await db.select(db.matches).get();
        final events = await db.select(db.sessionEvents).get();
        for (final ids in [
          <String>[],
          ['first'],
          ['first', 'first'],
          ['first', 'last', 'elsewhere'],
          for (final id in [
            'locked',
            'manual',
            'confirmed',
            'active',
            'completed',
            'elsewhere',
            'foreign-match',
            'missing',
          ])
            ['first', id],
        ]) {
          await expectLater(reorder(ids), throwsStateError);
        }
        await expectLater(
          reorder(['foreign-match'], court: 'foreign'),
          throwsStateError,
        );
        await expectLater(
          reorder(['last', 'first'], version: 0),
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              contains('stale'),
            ),
          ),
        );
        expect(await db.select(db.matches).get(), matches);
        expect(await db.select(db.sessionEvents).get(), events);
        expect(await version(), 1);
        await reorder(['last', 'first']);
        expect(await version(), 2);
      },
    );

    test(
      'audit failure rolls back positions, version and command claim',
      () async {
        final matches = await db.select(db.matches).get();
        final events = await db.select(db.sessionEvents).get();
        await db.customStatement("""
        CREATE TRIGGER reject_reorder_event BEFORE INSERT ON session_events
        WHEN NEW.cmd_id = 'reorder'
        BEGIN SELECT RAISE(ABORT, 'test audit failure'); END
      """);
        await expectLater(
          reorder(['last', 'first']),
          throwsA(
            isA<SqliteException>().having(
              (error) => error.message,
              'message',
              contains('test audit failure'),
            ),
          ),
        );
        expect(await db.select(db.matches).get(), matches);
        expect(await db.select(db.sessionEvents).get(), events);
        expect(await version(), 1);

        await db.customStatement('DROP TRIGGER reject_reorder_event');
        await reorder(['last', 'first']);
        expect(await version(), 2);
      },
    );
  });

  MatchProposal proposal({
    String court = 'court',
    int slot = 0,
    List<String> teamA = const ['m0', 'm1'],
    List<String> teamB = const ['m2', 'm3'],
  }) => MatchProposal(
    courtId: court,
    queuePosition: slot,
    teamA: teamA,
    teamB: teamB,
    verdict: Verdict.allowed,
    cost: 0,
  );

  Future<void> apply(
    SchedulePlan plan, {
    int version = 1,
    String court = 'court',
  }) => repository.applySuggestions(
    cmdId: 'apply',
    sessionId: 'session',
    courtId: court,
    sessionVersion: version,
    plan: plan,
    now: now,
  );

  ManualMatchApproval review({
    int revision = 0,
    bool changedTeams = false,
    SkillLevel firstSkill = SkillLevel.lowIntermediate,
  }) {
    ManualMatchPlayer player(int index) => (
      membershipId: 'm$index',
      skill: index == 0 ? firstSkill : SkillLevel.lowIntermediate,
    );
    return (
      teamA: (player(0), player(changedTeams ? 2 : 1)),
      teamB: (player(changedTeams ? 1 : 2), player(3)),
      compatibilityRevision: revision,
    );
  }

  Future<void> confirm(
    String id, {
    String court = 'court',
    ManualMatchApproval? lineup,
    bool approved = false,
  }) => repository.confirmSuggestion(
    cmdId: 'confirm-$id',
    sessionId: 'session',
    matchId: id,
    courtId: court,
    reviewedLineup: lineup ?? review(),
    approved: approved,
    now: now,
  );

  test(
    'confirmation rejects stale teams and rules and requires approval',
    () async {
      await apply(SchedulePlan(upserts: [proposal()]));
      final original = await db.select(db.matches).getSingle();
      final assignments = await db.select(db.matchPlayers).get();
      final config = await (db.select(
        db.schedulingConfigs,
      )..where((row) => row.sessionId.equals('session'))).getSingle();
      final json = jsonDecode(config.configJson) as Map<String, dynamic>;
      final matrix = json['matrix'] as Map<String, dynamic>;
      final rule = (matrix['rules'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .singleWhere(
            (rule) => rule['teamA'] == '2-2' && rule['teamB'] == '2-2',
          );
      rule['verdict'] = 'needsApproval';
      await (db.update(
        db.schedulingConfigs,
      )..where((row) => row.sessionId.equals('session'))).write(
        SchedulingConfigsCompanion(configJson: Value(jsonEncode(json))),
      );
      final stale = throwsA(isA<StaleManualMatchApproval>());
      await expectLater(confirm(original.id, approved: true), stale);
      await expectLater(
        confirm(
          original.id,
          approved: true,
          lineup: review(revision: 1, changedTeams: true),
        ),
        stale,
      );
      await expectLater(
        confirm(original.id, lineup: review(revision: 1)),
        throwsStateError,
      );
      expect(await db.select(db.matches).getSingle(), original);
      expect(await db.select(db.matchPlayers).get(), assignments);
      expect(await version(), 2);

      await confirm(original.id, approved: true, lineup: review(revision: 1));
      await confirm(original.id);
      final confirmed = await db.select(db.matches).getSingle();
      expect(confirmed.id, original.id);
      expect(confirmed.status, MatchStatus.confirmed);
      expect(confirmed.origin, MatchOrigin.confirmed);
      expect(confirmed.actualStartAt, isNull);
      expect(
        (await db.select(db.matchPlayers).get()).map((row) => row.isLocked),
        everyElement(isTrue),
      );
      expect(await version(), 3);
    },
  );

  test(
    'confirmation rechecks the current court, attendance, and skill',
    () async {
      await apply(SchedulePlan(upserts: [proposal()]));
      final original = await db.select(db.matches).getSingle();
      final assignments = await db.select(db.matchPlayers).get();
      final events = await db.select(db.sessionEvents).get();
      final initialVersion = await version();
      final court = db.update(db.courts)
        ..where((row) => row.id.equals('court'));
      final member = db.update(db.playerSessions)
        ..where((row) => row.id.equals('m0'));
      final player = db.update(db.players)..where((row) => row.id.equals('p0'));

      await expectLater(
        confirm(original.id, court: 'second'),
        throwsStateError,
      );
      await court.write(const CourtsCompanion(isOperational: Value(false)));
      await expectLater(confirm(original.id), throwsStateError);
      await court.write(const CourtsCompanion(isOperational: Value(true)));
      await member.write(
        const PlayerSessionsCompanion(status: Value(AttendanceStatus.onBreak)),
      );
      await expectLater(confirm(original.id), throwsStateError);
      await member.write(
        const PlayerSessionsCompanion(status: Value(AttendanceStatus.present)),
      );
      await player.write(const PlayersCompanion(skillLevel: Value(4)));
      await expectLater(
        confirm(original.id, approved: true),
        throwsA(isA<StaleManualMatchApproval>()),
      );
      await expectLater(
        confirm(
          original.id,
          lineup: review(firstSkill: SkillLevel.advanced),
          approved: true,
        ),
        throwsStateError,
      );
      expect(await db.select(db.matches).getSingle(), original);
      expect(await db.select(db.matchPlayers).get(), assignments);
      expect(await db.select(db.sessionEvents).get(), events);
      expect(await version(), initialVersion);

      await player.write(const PlayersCompanion(skillLevel: Value(2)));
      await confirm(original.id);
      expect(await version(), initialVersion + 1);
    },
  );

  test(
    'a reviewed suggestion cannot confirm its persisted replacement',
    () async {
      await apply(SchedulePlan(upserts: [proposal()]));
      final original = await db.select(db.matches).getSingle();
      await repository.applySuggestions(
        cmdId: 'replace',
        sessionId: 'session',
        courtId: 'court',
        sessionVersion: await version(),
        plan: SchedulePlan(
          removals: [original.id],
          upserts: [
            proposal(teamA: ['m4', 'm5'], teamB: ['m6', 'm7']),
          ],
        ),
        now: now,
      );
      final replacement = await db.select(db.matches).getSingle();
      expect(replacement.id, isNot(original.id));
      final assignments = await db.select(db.matchPlayers).get();
      final currentVersion = await version();

      await expectLater(confirm(original.id, approved: true), throwsStateError);
      await expectLater(
        confirm(replacement.id, approved: true),
        throwsA(isA<StaleManualMatchApproval>()),
      );
      expect(await db.select(db.matches).getSingle(), replacement);
      expect(await db.select(db.matchPlayers).get(), assignments);
      expect(await version(), currentVersion);
    },
  );

  test(
    'concurrent confirmations cannot both lock an overlapping lineup',
    () async {
      await apply(SchedulePlan(upserts: [proposal()]));
      final first = await db.select(db.matches).getSingle();
      // Simulate independently persisted overlapping suggestions.
      await db
          .into(db.matches)
          .insert(
            MatchesCompanion.insert(
              id: 'rival',
              sessionId: 'session',
              courtId: const Value('second'),
              status: MatchStatus.suggested,
              origin: MatchOrigin.auto,
              expectedDurationSec: 900,
            ),
          );
      for (final row in await db.select(db.matchPlayers).get()) {
        await db
            .into(db.matchPlayers)
            .insert(
              MatchPlayersCompanion.insert(
                matchId: 'rival',
                playerSessionId: row.playerSessionId,
                team: row.team,
              ),
            );
      }
      final outcomes = await Future.wait([
        for (final command in [
          confirm(first.id),
          confirm('rival', court: 'second'),
        ])
          command.then<Object?>((_) => null, onError: (Object error) => error),
      ]);
      expect(outcomes.whereType<SqliteException>(), hasLength(1));
      final matches = await db.select(db.matches).get();
      final winner = matches.singleWhere(
        (match) => match.status == MatchStatus.confirmed,
      );
      final loser = matches.singleWhere(
        (match) => match.status == MatchStatus.suggested,
      );
      final locks = await db.select(db.matchPlayers).get();
      expect(
        locks.where((row) => row.isLocked).map((row) => row.matchId),
        everyElement(winner.id),
      );
      expect(locks.where((row) => row.isLocked), hasLength(4));
      expect(
        (await db.select(db.sessionEvents).get()).map((row) => row.cmdId),
        isNot(contains('confirm-${loser.id}')),
      );
      expect(await version(), 3);
    },
  );

  Future<void> expectRejected(
    SchedulePlan plan, {
    String court = 'court',
  }) async {
    await expectLater(apply(plan, court: court), throwsStateError);
    expect(await version(), 1);
    expect(
      (await db.select(db.sessionEvents).get()).map((event) => event.cmdId),
      isNot(contains('apply')),
    );
  }

  test('replaces only listed suggestions and replay is a no-op', () async {
    await seedMatch('replace');
    await seedMatch('retain', slot: 1, firstPlayer: 4);
    await seedMatch('elsewhere', court: 'second', firstPlayer: 5);
    final before = await db.select(db.matches).get();
    final plan = SchedulePlan(removals: ['replace'], upserts: [proposal()]);
    await apply(plan);
    final rows = await db.select(db.matches).get();
    expect(rows, containsAll(before.where((row) => row.id != 'replace')));
    expect(rows.map((row) => row.id), isNot(contains('replace')));
    final inserted = rows.singleWhere((row) => !before.contains(row));
    expect(inserted.courtId, 'court');
    expect(inserted.status, MatchStatus.suggested);
    expect(inserted.origin, MatchOrigin.auto);
    final assignments = await db.select(db.matchPlayers).get();
    expect(assignments.map((row) => row.matchId), isNot(contains('replace')));
    expect(
      {
        for (final row in assignments.where(
          (row) => row.matchId == inserted.id,
        ))
          row.playerSessionId: (row.team, row.isLocked),
      },
      {
        'm0': (MatchTeam.a, false),
        'm1': (MatchTeam.a, false),
        'm2': (MatchTeam.b, false),
        'm3': (MatchTeam.b, false),
      },
    );

    await apply(plan);
    expect(await version(), 2);
    expect(await db.select(db.matches).get(), rows);
    expect(await db.select(db.matchPlayers).get(), assignments);
    final events = await db.select(db.sessionEvents).get();
    expect(
      events.where(
        (event) => event.kind == SessionCommandKind.applySuggestions,
      ),
      hasLength(1),
    );
  });

  test('stale version is rejected and the command can be retried', () async {
    final plan = SchedulePlan(upserts: [proposal()]);
    await expectLater(apply(plan, version: 0), throwsStateError);
    expect(await db.select(db.matches).get(), isEmpty);
    expect(await version(), 1);
    await apply(plan);
    expect(await version(), 2);
  });

  test('rejects cross-court and cross-session changes', () async {
    await seedMatch('elsewhere', court: 'second');
    await seedMatch('other-session', court: 'foreign', firstPlayer: 8);
    await expectRejected(const SchedulePlan(removals: ['elsewhere']));
    await expectRejected(const SchedulePlan(removals: ['other-session']));
    await expectRejected(const SchedulePlan(), court: 'foreign');
    await expectRejected(SchedulePlan(upserts: [proposal(court: 'second')]));
    await expectRejected(
      SchedulePlan(
        upserts: [
          proposal(teamA: ['m0', 'm8']),
        ],
      ),
    );
  });

  test('rejects changes to protected suggestions and occupied slots', () async {
    await seedMatch('locked', locked: true);
    await seedMatch('manual', origin: MatchOrigin.manual, slot: 1);
    await seedMatch('confirmed', status: MatchStatus.confirmed, slot: 2);
    await seedMatch('completed', status: MatchStatus.completed, slot: 3);
    final rows = await db.select(db.matches).get();
    final assignments = await db.select(db.matchPlayers).get();
    for (final row in rows) {
      await expectRejected(SchedulePlan(removals: [row.id]));
    }
    await expectRejected(
      SchedulePlan(
        upserts: [
          proposal(slot: 2, teamA: ['m4', 'm5'], teamB: ['m6', 'm7']),
        ],
      ),
    );
    expect(await db.select(db.matches).get(), rows);
    expect(await db.select(db.matchPlayers).get(), assignments);
  });

  test('rejects overlap with surviving matches and across proposals', () async {
    await seedMatch('elsewhere', court: 'second');
    await expectRejected(SchedulePlan(upserts: [proposal()]));
    await expectRejected(
      SchedulePlan(
        upserts: [
          proposal(teamA: ['m1', 'm2'], teamB: ['m3', 'm4']),
          proposal(slot: 1, teamA: ['m4', 'm5'], teamB: ['m6', 'm7']),
        ],
      ),
    );
    await expectRejected(
      SchedulePlan(
        upserts: [
          proposal(teamA: ['m1', 'm2'], teamB: ['m3', 'm4']),
          proposal(teamA: ['m4', 'm5'], teamB: ['m6', 'm7']),
        ],
      ),
    );
  });

  test(
    'rejects a previously valid plan after a profile skill change',
    () async {
      final plan = SchedulePlan(upserts: [proposal()]);
      final players = PlayerRepository(db);
      final original = (await players.watchPlayer('p0').first)!;
      await players.updatePlayer(
        cmdId: 'raise-skill',
        player: original.copyWith(skillLevel: 4),
      );

      await expectRejected(plan);
      expect(await db.select(db.matches).get(), isEmpty);
      expect(await db.select(db.matchPlayers).get(), isEmpty);

      await players.updatePlayer(cmdId: 'restore-skill', player: original);
      await apply(plan);
      expect(await version(), 2);
    },
  );

  test(
    'revalidates current attendance, team shape, and persisted rules',
    () async {
      await expectRejected(
        SchedulePlan(
          upserts: [
            proposal(teamA: ['m0']),
          ],
        ),
      );
      await expectRejected(
        SchedulePlan(
          upserts: [
            proposal(teamA: ['m0', 'm0']),
          ],
        ),
      );
      await db.customStatement(
        "UPDATE player_sessions SET status = 'onBreak' WHERE id = 'm0'",
      );
      await expectRejected(SchedulePlan(upserts: [proposal()]));
      await db.customStatement(
        "UPDATE player_sessions SET status = 'waiting' WHERE id = 'm0'",
      );
      final config = await db.select(db.schedulingConfigs).get();
      final row = config.singleWhere((row) => row.sessionId == 'session');
      final json = jsonDecode(row.configJson) as Map<String, dynamic>;
      final matrix = json['matrix'] as Map<String, dynamic>;
      final rule = (matrix['rules'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .singleWhere(
            (rule) => rule['teamA'] == '2-2' && rule['teamB'] == '2-2',
          );
      Future<void> persistRules() async {
        await (db.update(
          db.schedulingConfigs,
        )..where((table) => table.sessionId.equals('session'))).write(
          SchedulingConfigsCompanion(configJson: Value(jsonEncode(json))),
        );
      }

      rule['verdict'] = 'forbidden';
      await persistRules();
      await expectRejected(SchedulePlan(upserts: [proposal()]));

      rule['verdict'] = 'needsApproval';
      json['allowNeedsApproval'] = false;
      await persistRules();
      await expectRejected(SchedulePlan(upserts: [proposal()]));

      json['allowNeedsApproval'] = true;
      await persistRules();
      await apply(SchedulePlan(upserts: [proposal()]));
      expect(await version(), 2);
    },
  );

  test(
    'audit failure rolls back suggestion changes and the version bump',
    () async {
      await seedMatch('replace');
      final matches = await db.select(db.matches).get();
      final assignments = await db.select(db.matchPlayers).get();
      final events = await db.select(db.sessionEvents).get();
      final plan = SchedulePlan(removals: ['replace'], upserts: [proposal()]);
      await db.customStatement("""
        CREATE TRIGGER reject_apply_event BEFORE INSERT ON session_events
        WHEN NEW.cmd_id = 'apply'
        BEGIN SELECT RAISE(ABORT, 'test audit failure'); END
      """);

      await expectLater(
        apply(plan),
        throwsA(
          predicate(
            (Object error) => error.toString().contains('test audit failure'),
          ),
        ),
      );
      expect(await db.select(db.matches).get(), matches);
      expect(await db.select(db.matchPlayers).get(), assignments);
      expect(await db.select(db.sessionEvents).get(), events);
      expect(await version(), 1);

      await db.customStatement('DROP TRIGGER reject_apply_event');
      await apply(plan);
      expect(await version(), 2);
    },
  );

  test(
    'write failure rolls back deletions, assignments and command claim',
    () async {
      await seedMatch('replace');
      final before = await db.select(db.matches).get();
      final assignments = await db.select(db.matchPlayers).get();
      await db.customStatement("""
      CREATE TRIGGER reject_new_assignment BEFORE INSERT ON match_players
      WHEN NEW.player_session_id = 'm3'
      BEGIN SELECT RAISE(ABORT, 'test write failure'); END
    """);
      final plan = SchedulePlan(removals: ['replace'], upserts: [proposal()]);
      await expectLater(
        apply(plan),
        throwsA(
          predicate(
            (Object error) => error.toString().contains('test write failure'),
          ),
        ),
      );
      expect(await db.select(db.matches).get(), before);
      expect(await db.select(db.matchPlayers).get(), assignments);
      expect(await version(), 1);
      await db.customStatement('DROP TRIGGER reject_new_assignment');
      await apply(plan);
      expect(await version(), 2);
    },
  );
}
