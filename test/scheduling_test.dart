import 'package:badminton_queue/badminton_queue.dart';
import 'package:test/test.dart';

final now = DateTime(2026, 11, 28, 18, 0);
const mgr = DynamicScheduleManager();
final cfg = SchedulingConfig.seed();
final cfg1 = SchedulingConfig(matrix: CompatibilityMatrix.seed(), lookahead: 1);
const courts1 = [Court(id: 'c1', number: 1)];
const courts2 = [Court(id: 'c1', number: 1), Court(id: 'c2', number: 2)];

PlayerInfo p(String id,
        {int skill = 2,
        PlayerStatus status = PlayerStatus.waiting,
        int games = 0,
        int waitMin = 0,
        DateTime? dep}) =>
    PlayerInfo(
      id: id,
      name: id,
      skill: SkillLevel.fromScore(skill),
      status: status,
      completedGames: games,
      waitingSince: now.subtract(Duration(minutes: waitMin)),
      expectedDeparture: dep,
    );

List<PlayerInfo> range(int a, int b,
        {PlayerStatus status = PlayerStatus.waiting,
        int games = 0,
        int waitMin = 0}) =>
    [for (var i = a; i <= b; i++) p('p$i', status: status, games: games, waitMin: waitMin)];

Set<String> ids(MatchProposal m) => {...m.teamA, ...m.teamB};
Set<String> pset(int a, int b) => {for (var i = a; i <= b; i++) 'p$i'};

Match locked(String id, List<String> a, List<String> b,
        {String court = 'c1', int pos = 0}) =>
    Match(
        id: id,
        teamA: a,
        teamB: b,
        status: MatchStatus.confirmed,
        origin: MatchOrigin.confirmed,
        courtId: court,
        queuePosition: pos);

void main() {
  test('initial: only present players are used; each at most once', () {
    final s = SessionState(players: [
      ...range(1, 8),
      ...range(9, 16, status: PlayerStatus.expected),
    ], courts: courts2);
    final plan = mgr.reschedule(s, const InitialSchedule(), cfg, now);
    expect(plan.upserts.length, 2);
    final all = plan.upserts.expand((m) => [...m.teamA, ...m.teamB]).toList();
    expect(all.toSet(), pset(1, 8));
    expect(all.length, 8);
    expect(plan.upserts.every((m) => m.queuePosition == 0), isTrue);
  });

  test('late arrivals join; locked match untouched', () {
    final s = SessionState(
      players: [
        ...range(1, 4, status: PlayerStatus.scheduled, games: 2),
        ...range(5, 8, games: 2, waitMin: 5),
        ...range(9, 11),
      ],
      courts: courts2,
      matches: [
        locked('L1', ['p1', 'p2'], ['p3', 'p4']),
        const Match(
            id: 'a1', teamA: ['p5', 'p6'], teamB: ['p7', 'p8'], courtId: 'c2'),
      ],
    );
    final plan = mgr.reschedule(s, const PlayerArrived('p11'), cfg, now);
    expect(plan.removals, contains('a1'));
    expect(plan.removals, isNot(contains('L1')));
    expect(plan.upserts.length, 1);
    expect(ids(plan.upserts.first), containsAll(['p9', 'p10', 'p11']));
    expect(ids(plan.upserts.first).intersection(pset(1, 4)), isEmpty);
  });

  test('hysteresis: still-optimal suggestion is not churned', () {
    final s = SessionState(
      players: range(1, 4),
      courts: courts1,
      matches: const [
        Match(id: 'a1', teamA: ['p1', 'p2'], teamB: ['p3', 'p4'], courtId: 'c1'),
      ],
    );
    final plan = mgr.reschedule(s, const PlayerArrived('p4'), cfg1, now);
    expect(plan.upserts, isEmpty);
    expect(plan.removals, isEmpty);
  });

  test('idle departure: suggestion regenerated without the player', () {
    final s = SessionState(
      players: [
        ...range(1, 2),
        p('p3', status: PlayerStatus.departed),
        p('p4'),
        ...range(5, 8, status: PlayerStatus.scheduled),
        ...range(9, 12),
      ],
      courts: courts2,
      matches: [
        const Match(
            id: 'a1', teamA: ['p1', 'p2'], teamB: ['p3', 'p4'], courtId: 'c1'),
        locked('L1', ['p5', 'p6'], ['p7', 'p8'], court: 'c2'),
      ],
    );
    final plan = mgr.reschedule(s, const PlayerUnavailable('p3'), cfg, now);
    expect(plan.removals, ['a1']);
    expect(plan.upserts.length, 1);
    expect(ids(plan.upserts.first), isNot(contains('p3')));
    expect(plan.flags, isEmpty);
  });

  test('departure from locked match: flagged with replacement, not edited', () {
    final s = SessionState(
      players: [
        ...range(1, 4),
        ...range(5, 7, status: PlayerStatus.scheduled),
        p('p8', status: PlayerStatus.departed),
        ...range(9, 12),
      ],
      courts: courts2,
      matches: [
        const Match(
            id: 'a1', teamA: ['p1', 'p2'], teamB: ['p3', 'p4'], courtId: 'c1'),
        locked('L1', ['p5', 'p6'], ['p7', 'p8'], court: 'c2'),
      ],
    );
    final plan = mgr.reschedule(s, const PlayerUnavailable('p8'), cfg, now);
    expect(plan.flags.length, 1);
    expect(plan.flags.first.matchId, 'L1');
    expect(pset(9, 12), contains(plan.flags.first.replacementPlayerId));
    expect(plan.removals, isNot(contains('L1')));
  });

  test('break excludes player; returning player restarts wait clock', () {
    final onBreak = SessionState(
      players: [...range(1, 4), p('p5', status: PlayerStatus.temporarilyUnavailable)],
      courts: courts1,
    );
    final a = mgr.reschedule(onBreak, const PlayerUnavailable('p5'), cfg1, now);
    expect(ids(a.upserts.first), pset(1, 4));

    final returned = SessionState(
      players: [...range(1, 4, waitMin: 30), p('p5', waitMin: 0)],
      courts: courts1,
    );
    final b = mgr.reschedule(returned, const PlayerReturned('p5'), cfg1, now);
    expect(ids(b.upserts.first), isNot(contains('p5')));
  });

  test('court freed fills only that court; other courts untouched', () {
    final s = SessionState(
      players: [
        ...range(1, 4, status: PlayerStatus.playing),
        ...range(5, 8, status: PlayerStatus.scheduled),
        ...range(9, 12),
      ],
      courts: courts2,
      matches: [
        Match(
            id: 'IP',
            teamA: const ['p1', 'p2'],
            teamB: const ['p3', 'p4'],
            status: MatchStatus.inProgress,
            origin: MatchOrigin.confirmed,
            courtId: 'c2',
            actualStart: now.subtract(const Duration(minutes: 10))),
        const Match(
            id: 'a2', teamA: ['p5', 'p6'], teamB: ['p7', 'p8'], courtId: 'c2'),
      ],
    );
    final plan = mgr.reschedule(s, const CourtFreed('c1'), cfg, now);
    expect(plan.removals, isEmpty);
    expect(plan.upserts.length, 1);
    expect(plan.upserts.first.courtId, 'c1');
    expect(plan.upserts.first.queuePosition, 0);
    expect(ids(plan.upserts.first), pset(9, 12));
  });

  test('in-progress players are never reassigned', () {
    final s = SessionState(
      players: [...range(1, 4, status: PlayerStatus.playing), ...range(5, 8)],
      courts: courts2,
      matches: [
        Match(
            id: 'IP',
            teamA: const ['p1', 'p2'],
            teamB: const ['p3', 'p4'],
            status: MatchStatus.inProgress,
            origin: MatchOrigin.confirmed,
            courtId: 'c1',
            actualStart: now.subtract(const Duration(minutes: 20))), // overtime
      ],
    );
    final plan = mgr.reschedule(s, const ManualChange(), cfg, now);
    for (final m in plan.upserts) {
      expect(ids(m).intersection(pset(1, 4)), isEmpty);
    }
    expect(plan.removals, isEmpty);
  });

  test('fewer than 4 available: no suggestions, reason given', () {
    final s = SessionState(players: range(1, 3), courts: courts1);
    final plan = mgr.reschedule(s, const InitialSchedule(), cfg1, now);
    expect(plan.upserts, isEmpty);
    expect(plan.explanations, isNotEmpty);
  });

  test('hard skill rule is never violated, even if fairness wants it', () {
    final s = SessionState(
      players: [p('p1', skill: 1), p('p2', skill: 1), p('p3', skill: 1), p('p4', skill: 4)],
      courts: courts1,
    );
    final plan = mgr.reschedule(s, const InitialSchedule(), cfg1, now);
    expect(plan.upserts, isEmpty);
    expect(plan.explanations, isNotEmpty);
  });

  test('fairness: players with fewer games are chosen', () {
    final s = SessionState(
      players: [...range(1, 4, games: 3), ...range(5, 6, games: 0)],
      courts: courts1,
    );
    final plan = mgr.reschedule(s, const InitialSchedule(), cfg1, now);
    expect(ids(plan.upserts.first), containsAll(['p5', 'p6']));
  });

  test('expected departure produces a warning, not a block', () {
    final s = SessionState(
      players: [
        p('p1', dep: now.add(const Duration(minutes: 10))),
        ...range(2, 4),
      ],
      courts: courts1,
    );
    final plan = mgr.reschedule(s, const InitialSchedule(), cfg1, now);
    expect(plan.upserts.length, 1);
    expect(plan.upserts.first.warnings.any((w) => w.contains('p1')), isTrue);
  });

  test('deterministic: same input, same plan', () {
    final s = SessionState(players: range(1, 16), courts: courts2);
    final a = mgr.reschedule(s, const InitialSchedule(), cfg, now);
    final b = mgr.reschedule(s, const InitialSchedule(), cfg, now);
    expect(a.upserts.map((m) => '${m.courtId}${m.queuePosition}${m.key}'),
        b.upserts.map((m) => '${m.courtId}${m.queuePosition}${m.key}'));
  });
}
