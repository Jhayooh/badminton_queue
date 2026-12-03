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
  test('queue follows committed attendance and persisted timestamps', () async {
    final database = CourtQueueDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer.test(
      overrides: [databaseProvider.overrideWith((ref) => database)],
    );
    final repository = await container.read(sessionRepositoryProvider.future);
    final profiles = PlayerRepository(database);
    final start = DateTime.utc(2026, 12, 3);
    final later = start.add(const Duration(minutes: 10));
    final end = start.add(const Duration(hours: 2));
    await repository.createSession(
      cmdId: 'create',
      sessionId: 'session',
      now: start,
      details: SessionDetails(
        name: 'Doubles',
        plannedStartAt: start,
        plannedEndAt: end,
        defaultMatchDurationMinutes: 15,
      ),
    );
    for (final id in ['b', 'a', 'c', 'expected']) {
      await profiles.createPlayer(
        cmdId: 'profile-$id',
        player: Player(id: id, name: 'Player $id', skillLevel: 2),
      );
      await repository.addPlayer(
        cmdId: 'add-$id',
        sessionId: 'session',
        membershipId: id,
        playerId: id,
        now: start,
      );
    }
    final updates = StreamController<List<WaitingPlayer>>();
    addTearDown(updates.close);
    final iterator = StreamIterator(updates.stream);
    addTearDown(iterator.cancel);
    final subscription = container.listen(waitingQueueProvider('session'), (
      _,
      next,
    ) {
      if (next case AsyncData(value: final rows?)) updates.add(rows);
    }, fireImmediately: true);
    addTearDown(subscription.close);

    Future<List<WaitingPlayer>> expectIds(List<String> ids) async {
      expect(await iterator.moveNext(), isTrue);
      final rows = iterator.current;
      expect(rows.map((row) => row.id), ids);
      return rows;
    }

    Future<void> setStatus(
      String command,
      String id,
      AttendanceStatus status,
      DateTime time,
    ) => repository.setPlayerStatus(
      cmdId: command,
      sessionId: 'session',
      membershipId: id,
      status: status,
      now: time,
    );

    await expectIds([]);
    await setStatus('arrive-c', 'c', AttendanceStatus.present, start);
    await expectIds(['c']);
    await setStatus('arrive-b', 'b', AttendanceStatus.present, later);
    await expectIds(['c', 'b']);
    await setStatus('arrive-a', 'a', AttendanceStatus.waiting, later);
    await expectIds(['c', 'a', 'b']);
    await repository.updateExpectedDeparture(
      cmdId: 'departure-time',
      sessionId: 'session',
      membershipId: 'c',
      expectedDepartureAt: end,
      now: later,
    );
    final rows = await expectIds(['c', 'a', 'b']);
    expect(rows.first.waitingSince, start);
    expect(rows.first.expectedDeparture, end);
    expect(rows.first.elapsedWait(later), const Duration(minutes: 10));
    expect(rows[1].attendance, 'waiting');

    await setStatus('break', 'c', AttendanceStatus.onBreak, later);
    await expectIds(['a', 'b']);
    final returned = later.add(const Duration(minutes: 15));
    await setStatus('return', 'c', AttendanceStatus.present, returned);
    final afterReturn = await expectIds(['a', 'b', 'c']);
    expect(afterReturn.last.waitingSince, returned);
    expect(afterReturn.last.elapsedWait(returned), Duration.zero);
    await setStatus('leave', 'c', AttendanceStatus.departed, returned);
    await expectIds(['a', 'b']);

    await setStatus('playing', 'a', AttendanceStatus.playing, returned);
    await expectIds(['b']);
    await setStatus('rejoin', 'c', AttendanceStatus.present, returned);
    final withFutureStart = await expectIds(['b', 'c']);
    expect(withFutureStart.last.elapsedWait(later), Duration.zero);

    // Exercise stored memberships whose wait start is missing.
    await (database.update(database.playerSessions)
          ..where((member) => member.id.equals('b')))
        .write(const PlayerSessionsCompanion(waitingSince: Value(null)));
    final withMissingStart = await expectIds(['c', 'b']);
    expect(withMissingStart.last.elapsedWait(returned), isNull);

    await (database.update(database.playerSessions)
          ..where((member) => member.id.equals('c')))
        .write(const PlayerSessionsCompanion(waitingSince: Value(null)));
    await expectIds(['b', 'c']);
  });
}
