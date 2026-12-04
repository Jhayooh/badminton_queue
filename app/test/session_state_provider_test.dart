import 'dart:async';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/data/database_provider.dart';
import 'package:court_queue/features/queue/domain/waiting_queue_provider.dart';
import 'package:court_queue/features/sessions/domain/session_providers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('session state watches the shared database by session ID', () async {
    final database = CourtQueueDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer.test(
      overrides: [databaseProvider.overrideWith((ref) => database)],
    );
    final provider = sessionStateProvider('session');
    final created = Completer<SessionState>();
    final deleted = Completer<void>();
    final subscription = container.listen(provider, (_, next) {
      final state = next.value;
      if (state != null && !created.isCompleted) created.complete(state);
      if (next is AsyncData<SessionState?> &&
          state == null &&
          created.isCompleted &&
          !deleted.isCompleted) {
        deleted.complete();
      }
    });
    addTearDown(subscription.close);
    expect(await container.read(provider.future), isNull);

    final repository = await container.read(sessionRepositoryProvider.future);
    final start = DateTime.utc(2026, 12, 3);
    await repository.createSession(
      cmdId: 'create',
      sessionId: 'session',
      now: start,
      details: SessionDetails(
        name: 'Doubles',
        status: SessionStatus.active,
        plannedStartAt: start,
        plannedEndAt: start.add(const Duration(hours: 2)),
        defaultMatchDurationMinutes: 18,
      ),
    );
    expect(
      (await created.future).defaultMatchDuration,
      const Duration(minutes: 18),
    );
    final unknown = sessionStateProvider('unknown');
    final unknownSubscription = container.listen(unknown, (_, _) {});
    addTearDown(unknownSubscription.close);
    expect(await container.read(unknown.future), isNull);

    final queue = waitingQueueProvider('session');
    final queueSubscription = container.listen(queue, (_, _) {});
    addTearDown(queueSubscription.close);
    final waiting = List.generate(4, (i) => 'member-$i');
    Future<void> expectQueueAfter(
      Future<void> Function() write,
      List<String> expected,
    ) async {
      final observed = Completer<List<String>>();
      final listener = container.listen(queue, (_, next) {
        final ids = next.asData?.value?.map((player) => player.id).toList();
        if (ids != null && !observed.isCompleted) observed.complete(ids);
      });
      try {
        await write();
        expect(await observed.future, expected);
      } finally {
        listener.close();
      }
    }

    await expectQueueAfter(
      () => database.transaction(() async {
        await database
            .into(database.courts)
            .insert(
              CourtsCompanion.insert(
                id: 'court',
                sessionId: 'session',
                number: 1,
              ),
            );
        await database
            .into(database.matches)
            .insert(
              MatchesCompanion.insert(
                id: 'live',
                sessionId: 'session',
                courtId: const Value('court'),
                status: MatchStatus.confirmed,
                origin: MatchOrigin.confirmed,
                expectedDurationSec: 900,
              ),
            );
        for (final (index, id) in waiting.indexed) {
          await database
              .into(database.players)
              .insert(
                PlayersCompanion.insert(
                  id: 'player-$index',
                  name: id,
                  skillLevel: 2,
                ),
              );
          await database
              .into(database.playerSessions)
              .insert(
                PlayerSessionsCompanion.insert(
                  id: id,
                  sessionId: 'session',
                  playerId: 'player-$index',
                  status: AttendanceStatus.waiting,
                ),
              );
          await database
              .into(database.matchPlayers)
              .insert(
                MatchPlayersCompanion.insert(
                  matchId: 'live',
                  playerSessionId: id,
                  team: index < 2 ? MatchTeam.a : MatchTeam.b,
                ),
              );
        }
      }),
      waiting,
    );

    await expectQueueAfter(
      () => repository.startMatch(
        cmdId: 'start-live',
        sessionId: 'session',
        matchId: 'live',
        now: start,
      ),
      [],
    );
    expect(
      container.read(provider).requireValue!.matches.single.actualStart,
      start,
    );

    await expectQueueAfter(
      () => repository.completeMatch(
        cmdId: 'complete-live',
        sessionId: 'session',
        matchId: 'live',
        now: start.add(const Duration(minutes: 10)),
      ),
      waiting,
    );

    await repository.deleteSession(
      cmdId: 'delete',
      sessionId: 'session',
      now: start,
    );
    await deleted.future;
    expect(await container.read(provider.future), isNull);
    expect(container.read(queue).requireValue, isNull);
  });
}
