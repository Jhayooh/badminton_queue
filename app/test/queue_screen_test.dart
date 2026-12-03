import 'package:badminton_queue_db/badminton_queue_db.dart' show SessionState;
import 'package:court_queue/features/queue/domain/waiting_queue_provider.dart';
import 'package:court_queue/features/queue/presentation/queue_screen.dart';
import 'package:court_queue/features/sessions/domain/session_providers.dart';
import 'package:court_queue/main.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('retry reloads the upstream session state after a read error', (
    tester,
  ) async {
    var reads = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionStateProvider('session').overrideWith((ref) {
            reads++;
            if (reads == 1) {
              return Stream<SessionState?>.error(StateError('read failed'));
            }
            return Stream.value(const SessionState(players: [], courts: []));
          }),
        ],
        child: const MaterialApp(home: QueueScreen(sessionId: 'session')),
      ),
    );
    await tester.pumpAndSettle();
    expect(reads, 1);
    await tester.tap(find.text('Could not load queue. Retry'));
    await tester.pumpAndSettle();
    expect(reads, 2);
    expect(find.text('No players waiting.'), findsOneWidget);
  });

  testWidgets('session queue route renders state and rows in provider order', (
    tester,
  ) async {
    final queueState = ValueNotifier<AsyncValue<List<WaitingPlayer>?>>(
      const AsyncLoading(),
    );
    addTearDown(queueState.dispose);
    final container = ProviderContainer.test(
      overrides: [
        sessionsProvider.overrideWith((ref) => Stream.value([])),
        sessionProvider('session').overrideWith((ref) => Stream.value(null)),
        waitingQueueProvider('session').overrideWith((ref) {
          void refresh() => ref.invalidateSelf();
          queueState.addListener(refresh);
          ref.onDispose(() => queueState.removeListener(refresh));
          return queueState.value;
        }),
      ],
    );
    final router = container.read(routerProvider);
    router.go(
      router.namedLocation('sessionQueue', pathParameters: {'id': 'session'}),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const CourtQueueApp(),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsWidgets);

    queueState.value = const AsyncData([]);
    await tester.pumpAndSettle();
    expect(find.text('No players waiting.'), findsOneWidget);

    final now = DateTime.now().toUtc();
    queueState.value = AsyncData([
      WaitingPlayer(
        id: 'z',
        name: 'Zoe',
        skill: 3,
        attendance: 'waiting',
        waitingSince: now.subtract(const Duration(minutes: 12)),
        expectedDeparture: now.add(const Duration(hours: 1)),
      ),
      const WaitingPlayer(
        id: 'a',
        name: 'Ana',
        skill: 1,
        attendance: 'present',
        waitingSince: null,
        expectedDeparture: null,
      ),
    ]);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Zoe')).dy,
      lessThan(tester.getTopLeft(find.text('Ana')).dy),
    );
    expect(
      find.textContaining(
        'Skill 3 · Waiting\nWaiting 12 min\nExpected departure',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('Skill 1 · Present\nWait time unavailable'),
      findsOneWidget,
    );

    queueState.value = AsyncError(StateError('read failed'), StackTrace.empty);
    await tester.pumpAndSettle();
    expect(find.text('Could not load queue. Retry'), findsOneWidget);

    queueState.value = const AsyncData(null);
    await tester.pumpAndSettle();
    expect(find.text('Session not found.'), findsOneWidget);
  });
}
