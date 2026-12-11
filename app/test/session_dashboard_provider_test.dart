import 'dart:async';

import 'package:badminton_queue/badminton_queue.dart' as engine;
import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/data/database_provider.dart';
import 'package:court_queue/features/dashboard/domain/session_dashboard_provider.dart';
import 'package:court_queue/features/matches/domain/live_matches_provider.dart';
import 'package:court_queue/features/sessions/domain/session_providers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('dashboard exposes loading, missing, empty and error states', () async {
    final states = StreamController<SessionState?>();
    addTearDown(states.close);
    final container = ProviderContainer.test(
      overrides: [
        sessionStateProvider('session').overrideWith((ref) => states.stream),
      ],
    );
    final provider = sessionDashboardProvider('session');
    final subscription = container.listen(provider, (_, _) {});
    addTearDown(subscription.close);

    expect(subscription.read(), isA<AsyncLoading<SessionDashboard?>>());
    states.add(null);
    await container.pump();
    expect(subscription.read(), const AsyncData<SessionDashboard?>(null));

    states.add(const SessionState(players: [], courts: []));
    await container.pump();
    expect(subscription.read().requireValue!.courts, isEmpty);
    expect(subscription.read().requireValue!.waitingPlayers, isEmpty);

    final error = StateError('session stream failed');
    states.addError(error);
    await container.pump();
    expect(subscription.read().asError?.error, same(error));
  });

  test(
    'dashboard orders unsorted session data and breaks ties by ID',
    () async {
      final container = ProviderContainer.test(
        overrides: [
          sessionStateProvider('session').overrideWith(
            (ref) => Stream.value(
              const SessionState(
                players: [],
                courts: [
                  engine.Court(id: 'z', number: 2),
                  engine.Court(id: 'a', number: 2),
                  engine.Court(id: 'first', number: 1),
                ],
                matches: [
                  engine.Match(
                    id: 'later-z',
                    teamA: [],
                    teamB: [],
                    status: MatchStatus.ready,
                    courtId: 'z',
                    queuePosition: 2,
                  ),
                  engine.Match(
                    id: 'later-a',
                    teamA: [],
                    teamB: [],
                    status: MatchStatus.ready,
                    courtId: 'z',
                    queuePosition: 2,
                  ),
                  engine.Match(
                    id: 'next',
                    teamA: [],
                    teamB: [],
                    status: MatchStatus.ready,
                    courtId: 'z',
                  ),
                ],
              ),
            ),
          ),
        ],
      );
      final subscription = container.listen(
        sessionDashboardProvider('session'),
        (_, _) {},
      );
      addTearDown(subscription.close);
      await container.read(sessionStateProvider('session').future);

      final courts = subscription.read().requireValue!.courts;
      expect(courts.map((court) => court.id), ['first', 'a', 'z']);
      expect(courts.take(2).expand(_upcoming), isEmpty);
      expect(_upcoming(courts.last), ['next', 'later-a', 'later-z']);
    },
  );

  test(
    'dashboard projects ordered court queues and tracks committed matches',
    () async {
      final database = CourtQueueDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = SessionRepository(database);
      final start = DateTime.utc(2026, 12, 4);
      final container = ProviderContainer.test(
        overrides: [
          databaseProvider.overrideWith((ref) => database),
          liveMatchClockProvider.overrideWithValue(
            () => start.add(const Duration(minutes: 2)),
          ),
        ],
      );
      final provider = sessionDashboardProvider('session');
      Future<SessionDashboard> observe(
        bool Function(SessionDashboard) matches,
        Future<void> Function() write,
      ) async {
        final observed = Completer<SessionDashboard>();
        final subscription = container.listen(provider, (_, next) {
          if (next.asData?.value case final dashboard?) {
            if (matches(dashboard) && !observed.isCompleted) {
              observed.complete(dashboard);
            }
          }
        }, fireImmediately: true);
        try {
          await write();
          return await observed.future.timeout(const Duration(seconds: 5));
        } finally {
          subscription.close();
        }
      }

      await repository.createSession(
        cmdId: 'create',
        sessionId: 'session',
        now: start,
        details: SessionDetails(
          name: 'Doubles',
          status: SessionStatus.active,
          plannedStartAt: start,
          plannedEndAt: start.add(const Duration(hours: 2)),
          defaultMatchDurationMinutes: 15,
        ),
      );
      final initial = await observe(
        (dashboard) => dashboard.courts.length == 3,
        () => _seedCourtsAndMatches(database),
      );
      expect(initial.courts.map((court) => court.number), [1, 2, 3]);
      expect(initial.courts.map((court) => court.isAvailable), [
        true,
        true,
        false,
      ]);
      expect(_upcoming(initial.courts[0]), ['start', 'a', 'z']);
      expect(_upcoming(initial.courts[1]), ['other']);
      expect(_upcoming(initial.courts[2]), isEmpty);
      expect(initial.waitingPlayers.map((player) => player.id), [
        'member-0',
        'member-1',
        'member-2',
        'member-3',
      ]);
      expect(
        initial.courts[0].upcomingMatches.first.teamA,
        'Player 0 & Player 1',
      );

      final playing = await observe(
        (dashboard) => dashboard.courts.first.activeMatch?.id == 'start',
        () => repository.startMatch(
          cmdId: 'start-match',
          sessionId: 'session',
          matchId: 'start',
          now: start,
        ),
      );
      final active = playing.courts.first.activeMatch!;
      expect(active.teamA, 'Player 0 & Player 1');
      expect(active.teamB, 'Player 2 & Player 3');
      expect(active.elapsed, const Duration(minutes: 2));
      expect(playing.courts.first.isAvailable, isFalse);
      expect(_upcoming(playing.courts.first), ['a', 'z']);
      expect(playing.courts[1].activeMatch, isNull);
      expect(_upcoming(playing.courts[1]), ['other']);
      expect(playing.waitingPlayers, isEmpty);

      final completed = await observe(
        (dashboard) =>
            dashboard.courts.first.isAvailable &&
            _upcoming(dashboard.courts.first).length == 2,
        () => repository.completeMatch(
          cmdId: 'complete-match',
          sessionId: 'session',
          matchId: 'start',
          now: start.add(const Duration(minutes: 10)),
        ),
      );
      expect(completed.courts.first.activeMatch, isNull);
      expect(_upcoming(completed.courts.first), ['a', 'z']);
      expect(_upcoming(completed.courts[1]), ['other']);
      expect(completed.waitingPlayers.length, 4);
    },
  );
}

Iterable<String> _upcoming(CourtDashboard court) =>
    court.upcomingMatches.map((match) => match.id);

Future<void> _seedCourtsAndMatches(CourtQueueDatabase database) {
  return database.transaction(() async {
    for (final (id, number, operational) in [
      ('a-court', 2, true),
      ('z-court', 1, true),
      ('closed', 3, false),
    ]) {
      await database
          .into(database.courts)
          .insert(
            CourtsCompanion.insert(
              id: id,
              sessionId: 'session',
              number: number,
              isOperational: Value(operational),
            ),
          );
    }
    for (final (id, court, position, status, origin) in [
      ('z', 'z-court', 5, MatchStatus.confirmed, MatchOrigin.confirmed),
      ('other', 'a-court', 0, MatchStatus.ready, MatchOrigin.manual),
      ('a', 'z-court', 5, MatchStatus.ready, MatchOrigin.manual),
      ('start', 'z-court', 1, MatchStatus.confirmed, MatchOrigin.confirmed),
      ('suggested', 'z-court', 0, MatchStatus.suggested, MatchOrigin.auto),
      ('cancelled', 'z-court', 0, MatchStatus.cancelled, MatchOrigin.manual),
      ('unassigned', null, 0, MatchStatus.confirmed, MatchOrigin.manual),
    ]) {
      await database
          .into(database.matches)
          .insert(
            MatchesCompanion.insert(
              id: id,
              sessionId: 'session',
              courtId: Value(court),
              queuePosition: Value(position),
              status: status,
              origin: origin,
              expectedDurationSec: 900,
            ),
          );
    }
    for (var i = 0; i < 4; i++) {
      await database
          .into(database.players)
          .insert(
            PlayersCompanion.insert(
              id: 'player-$i',
              name: 'Player $i',
              skillLevel: 2,
            ),
          );
      await database
          .into(database.playerSessions)
          .insert(
            PlayerSessionsCompanion.insert(
              id: 'member-$i',
              sessionId: 'session',
              playerId: 'player-$i',
              status: AttendanceStatus.waiting,
            ),
          );
      await database
          .into(database.matchPlayers)
          .insert(
            MatchPlayersCompanion.insert(
              matchId: 'start',
              playerSessionId: 'member-$i',
              team: i < 2 ? MatchTeam.a : MatchTeam.b,
            ),
          );
    }
  });
}
