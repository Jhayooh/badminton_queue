import 'dart:async';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/data/database_provider.dart';
import 'package:court_queue/features/sessions/domain/session_providers.dart';
import 'package:court_queue/features/sessions/domain/session_statistics_provider.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/dashboard_fixture.dart';

void main() {
  test(
    'statistics count completed matches from committed session state',
    () async {
      final database = CourtQueueDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final container = ProviderContainer.test(
        overrides: [databaseProvider.overrideWith((ref) => database)],
      );
      final provider = sessionStatisticsProvider('session');
      final first = Completer<SessionStatistics?>();
      final empty = Completer<SessionStatistics>();
      final seeded = Completer<SessionStatistics>();
      final completed = Completer<SessionStatistics>();
      final subscription = container.listen(provider, (_, next) {
        if (next case AsyncData(:final value)) {
          if (!first.isCompleted) first.complete(value);
          if (value == null) return;
          switch (value.completedMatches) {
            case 0:
              if (!empty.isCompleted) empty.complete(value);
            case 2:
              if (!seeded.isCompleted) seeded.complete(value);
            case 3:
              if (!completed.isCompleted) completed.complete(value);
          }
        }
      });
      addTearDown(subscription.close);
      expect(await first.future, isNull);

      final repository = await container.read(sessionRepositoryProvider.future);
      final start = DateTime.utc(2026, 12, 3);
      final details = SessionDetails(
        name: 'Doubles',
        status: SessionStatus.active,
        plannedStartAt: start,
        plannedEndAt: start.add(const Duration(hours: 2)),
        defaultMatchDurationMinutes: 18,
      );
      await repository.createSession(
        cmdId: 'create',
        sessionId: 'session',
        now: start,
        details: details,
      );
      final initial = await empty.future;
      expect(initial.playedDuration, Duration.zero);
      expect(initial.byCourt, isEmpty);

      await repository.createSession(
        cmdId: 'create-other',
        sessionId: 'other-session',
        now: start,
        details: details,
      );
      await database.transaction(() async {
        await database
            .into(database.courts)
            .insert(
              CourtsCompanion.insert(
                id: 'other-court',
                sessionId: 'other-session',
                number: 2,
              ),
            );
        await database
            .into(database.matches)
            .insert(
              MatchesCompanion.insert(
                id: 'other-completed',
                sessionId: 'other-session',
                courtId: const Value('other-court'),
                status: MatchStatus.completed,
                origin: MatchOrigin.manual,
                expectedDurationSec: 900,
                playedDurationMs: const Value(9999),
              ),
            );
      });

      await seedDashboardCourtsAndMatches(database);
      await repository.startMatch(
        cmdId: 'start-live',
        sessionId: 'session',
        matchId: 'start',
        now: start,
      );
      await database.transaction(() async {
        for (final (id, court, duration) in [
          ('played', 'a-court', 1234),
          ('legacy', 'a-court', null),
        ]) {
          await database
              .into(database.matches)
              .insert(
                MatchesCompanion.insert(
                  id: id,
                  sessionId: 'session',
                  courtId: Value(court),
                  status: MatchStatus.completed,
                  origin: MatchOrigin.manual,
                  expectedDurationSec: 900,
                  playedDurationMs: Value(duration),
                ),
              );
        }
      });
      final before = await seeded.future;
      expect(before.playedDuration.inMilliseconds, 1234);
      expect(before.byCourt, [
        (courtNumber: 1, completedMatches: 0),
        (courtNumber: 2, completedMatches: 2),
        (courtNumber: 3, completedMatches: 0),
      ]);
      await repository.completeMatch(
        cmdId: 'complete-live',
        sessionId: 'session',
        matchId: 'start',
        now: start.add(const Duration(milliseconds: 4567)),
      );
      final after = await completed.future;
      expect(after.playedDuration.inMilliseconds, 5801);
      expect(after.byCourt, [
        (courtNumber: 1, completedMatches: 1),
        (courtNumber: 2, completedMatches: 2),
        (courtNumber: 3, completedMatches: 0),
      ]);
    },
  );
}
