import 'dart:convert';

import 'package:badminton_queue/badminton_queue.dart'
    show CourtFreed, DynamicScheduleManager, SchedulePlan;
import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:test/test.dart';

class _ConcurrentWriteRepository extends SessionRepository {
  _ConcurrentWriteRepository(this.db, this.writes) : super(db);

  final CourtQueueDatabase db;
  int writes;
  int attempts = 0;

  @override
  Future<void> applySuggestions({
    required String cmdId,
    required String sessionId,
    required String courtId,
    required int sessionVersion,
    required SchedulePlan plan,
    required DateTime now,
  }) async {
    attempts++;
    if (writes > 0) {
      writes--;
      await db
          .update(db.sessions)
          .write(SessionsCompanion(version: Value(sessionVersion + 1)));
    }
    await super.applySuggestions(
      cmdId: cmdId,
      sessionId: sessionId,
      courtId: courtId,
      sessionVersion: sessionVersion,
      plan: plan,
      now: now,
    );
  }
}

void main() {
  final start = DateTime.utc(2026, 12, 6);
  final now = start.add(const Duration(minutes: 15));
  late CourtQueueDatabase db;
  late SessionRepository repository;

  setUp(() async {
    db = CourtQueueDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    repository = SessionRepository(db);
    await repository.createSession(
      cmdId: 'create',
      sessionId: 'session',
      now: start,
      details: SessionDetails(
        name: 'Doubles',
        status: SessionStatus.active,
        plannedStartAt: start,
        plannedEndAt: start.add(const Duration(hours: 1)),
        defaultMatchDurationMinutes: 15,
      ),
    );
    for (final number in [1, 2]) {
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
  });

  Future<void> roster(
    String prefix, {
    String? court,
    MatchStatus status = MatchStatus.inProgress,
    List<int> skills = const [2, 2, 2, 2],
    int slot = 0,
  }) async {
    final active = court != null && status == MatchStatus.inProgress;
    final locked = active || status == MatchStatus.confirmed;
    if (court != null) {
      await db
          .into(db.matches)
          .insert(
            MatchesCompanion.insert(
              id: prefix,
              sessionId: 'session',
              courtId: Value(court),
              status: status,
              origin: locked ? MatchOrigin.manual : MatchOrigin.auto,
              queuePosition: Value(slot),
              expectedDurationSec: 900,
              actualStartAt: Value(
                active ? start.millisecondsSinceEpoch : null,
              ),
            ),
          );
    }
    for (final (index, skill) in skills.indexed) {
      final id = '$prefix-$index';
      await db
          .into(db.players)
          .insert(PlayersCompanion.insert(id: id, name: id, skillLevel: skill));
      await db
          .into(db.playerSessions)
          .insert(
            PlayerSessionsCompanion.insert(
              id: id,
              sessionId: 'session',
              playerId: id,
              status: active
                  ? AttendanceStatus.playing
                  : AttendanceStatus.waiting,
            ),
          );
      if (court != null) {
        await db
            .into(db.matchPlayers)
            .insert(
              MatchPlayersCompanion.insert(
                matchId: prefix,
                playerSessionId: id,
                team: index < 2 ? MatchTeam.a : MatchTeam.b,
                isLocked: Value(locked),
              ),
            );
      }
    }
  }

  Future<void> complete(String id) => repository.completeMatch(
    cmdId: 'complete-$id',
    sessionId: 'session',
    matchId: id,
    now: now,
  );

  Future<String?> refill(String id) => repository.refillFreedCourt(
    sessionId: 'session',
    completionCmdId: 'complete-$id',
    now: now,
  );

  Future<SessionState> state() async =>
      (await repository.watchSessionState('session').first)!;

  test(
    'mixed-court engine output still refills only the target court',
    () async {
      await roster('live', court: 'court-2');
      await roster('waiting');
      await roster(
        'protected',
        court: 'court-2',
        status: MatchStatus.confirmed,
        slot: 3,
      );
      await roster(
        'other-suggestion',
        court: 'court-1',
        status: MatchStatus.suggested,
        slot: 3,
      );
      await complete('live');

      final rawPlan = const DynamicScheduleManager().reschedule(
        await state(),
        const CourtFreed('court-2'),
        (await repository.getSchedulingConfig('session'))!,
        now,
      );
      expect(
        rawPlan.upserts.map((proposal) => proposal.courtId),
        containsAll(['court-1', 'court-2']),
      );
      final preserved = await db.select(db.matches).get();
      final assignments = await db.select(db.matchPlayers).get();

      await refill('live');
      final after = await state();
      final proposals = after.matches.where(
        (match) => match.isAutoSuggestion && match.id != 'other-suggestion',
      );
      expect(proposals, hasLength(2));
      expect(proposals.map((match) => match.courtId), everyElement('court-2'));
      expect(
        proposals.expand((match) => match.playerIds),
        everyElement(anyOf(startsWith('live-'), startsWith('waiting-'))),
      );
      final rows = await db.select(db.matches).get();
      expect(rows, containsAll(preserved));
      expect(await db.select(db.matchPlayers).get(), containsAll(assignments));
      final version = (await repository.watchSession('session').first)!.version;

      await complete('live');
      await refill('live');
      expect(await db.select(db.matches).get(), unorderedEquals(rows));
      expect(
        (await repository.watchSession('session').first)!.version,
        version,
      );
    },
  );

  test('refill requires a committed completion and allows retry', () async {
    await roster('live', court: 'court-2');
    await roster('waiting');
    await db.customStatement("""
      CREATE TRIGGER reject_completion BEFORE INSERT ON session_events
      WHEN NEW.kind = 'completeMatch'
      BEGIN
        SELECT RAISE(ABORT, 'Completion failed');
      END
    """);

    await expectLater(complete('live'), throwsA(isException));
    await expectLater(
      refill('live'),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          'Refill requires a committed match completion',
        ),
      ),
    );
    expect((await state()).matches.single.status, MatchStatus.inProgress);
    expect(await db.select(db.playerGameHistory).get(), isEmpty);

    await db.customStatement('DROP TRIGGER reject_completion');
    await complete('live');
    await refill('live');
    expect(
      (await state()).matches.where((match) => match.isAutoSuggestion),
      isNotEmpty,
    );
  });

  test('concurrent replay applies the refill only once', () async {
    await roster('live', court: 'court-2');
    await complete('live');
    final before = (await repository.watchSession('session').first)!.version;

    await Future.wait([refill('live'), refill('live')]);

    final suggestion = (await state()).matches.singleWhere(
      (match) => match.isAutoSuggestion,
    );
    expect(suggestion.courtId, 'court-2');
    final events = await db.select(db.sessionEvents).get();
    expect(
      events.where(
        (event) => event.kind == SessionCommandKind.applySuggestions,
      ),
      hasLength(1),
    );
    expect(
      (await repository.watchSession('session').first)!.version,
      before + 1,
    );
    expect(await db.select(db.playerGameHistory).get(), hasLength(4));
  });

  test('the freed court gets the only eligible group', () async {
    await roster('live', court: 'court-2');
    await complete('live');
    final rawPlan = const DynamicScheduleManager().reschedule(
      await state(),
      const CourtFreed('court-2'),
      (await repository.getSchedulingConfig('session'))!,
      now,
    );
    expect(rawPlan.upserts.single.courtId, 'court-1');

    await refill('live');
    final suggestion = (await state()).matches.singleWhere(
      (match) => match.isAutoSuggestion,
    );
    expect(suggestion.courtId, 'court-2');
  });

  for (final insufficient in [true, false]) {
    test(
      'leaves the court empty with ${insufficient ? 'too few' : 'incompatible'} players',
      () async {
        await roster(
          'live',
          court: 'court-2',
          skills: insufficient ? [2, 2, 2, 2] : [1, 1, 1, 4],
        );
        if (insufficient) {
          await (db.update(
            db.playerSessions,
          )..where((row) => row.id.equals('live-0'))).write(
            const PlayerSessionsCompanion(
              status: Value(AttendanceStatus.departed),
            ),
          );
        }
        await complete('live');
        final explanation = await refill('live');
        expect(explanation, startsWith('Court 2: '));
        expect(
          explanation,
          contains(insufficient ? 'Only 3 available' : 'No skill-compatible'),
        );
        expect((await state()).matches.single.status, MatchStatus.completed);
      },
    );
  }

  for (final writes in [1, 2]) {
    test('bounds stale retries with $writes conflicting writes', () async {
      await roster('live', court: 'court-2');
      await complete('live');
      final concurrent = _ConcurrentWriteRepository(db, writes);
      repository = concurrent;
      if (writes == 1) {
        await refill('live');
        expect(
          (await state()).matches.where((match) => match.isAutoSuggestion),
          hasLength(1),
        );
      } else {
        await expectLater(refill('live'), throwsA(isA<StaleSuggestionPlan>()));
        expect((await state()).matches.single.status, MatchStatus.completed);
      }
      expect(concurrent.attempts, 2);
      expect(await db.select(db.playerGameHistory).get(), hasLength(4));
    });
  }

  test('independent completions can refill two courts concurrently', () async {
    // Both completions may commit before either refill reads. Configure one
    // slot per court so each refill leaves enough players for the other.
    final config = await db.select(db.schedulingConfigs).getSingle();
    final settings = jsonDecode(config.configJson) as Map<String, dynamic>;
    settings['lookahead'] = 1;
    await db
        .update(db.schedulingConfigs)
        .write(
          SchedulingConfigsCompanion(configJson: Value(jsonEncode(settings))),
        );
    await roster('first', court: 'court-1');
    await roster('second', court: 'court-2');
    await Future.wait(
      ['first', 'second'].map((id) async {
        await complete(id);
        await refill(id);
      }),
    );
    final matches = (await state()).matches;
    expect(
      matches.where((match) => match.status == MatchStatus.completed),
      hasLength(2),
    );
    expect(
      matches
          .where((match) => match.isAutoSuggestion)
          .map((match) => match.courtId),
      unorderedEquals(['court-1', 'court-2']),
    );
    expect(
      matches
          .where((match) => match.isAutoSuggestion)
          .expand((match) => match.playerIds)
          .toSet(),
      hasLength(8),
    );
  });
}
