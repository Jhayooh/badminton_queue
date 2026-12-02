import 'dart:async';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/data/database_provider.dart';
import 'package:court_queue/features/sessions/domain/session_providers.dart';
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

    await repository.deleteSession(
      cmdId: 'delete',
      sessionId: 'session',
      now: start,
    );
    await deleted.future;
    expect(await container.read(provider.future), isNull);
  });
}
