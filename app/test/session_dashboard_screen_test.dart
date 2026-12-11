import 'dart:async';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/data/database_provider.dart';
import 'package:court_queue/features/dashboard/presentation/session_dashboard_screen.dart';
import 'package:court_queue/features/matches/domain/live_matches_provider.dart';
import 'package:court_queue/features/sessions/domain/session_providers.dart';
import 'package:court_queue/main.dart';
import 'package:drift/native.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/dashboard_fixture.dart';

void main() {
  testWidgets('dashboard shows loading, missing, empty and error states', (
    tester,
  ) async {
    final states = StreamController<SessionState?>();
    addTearDown(states.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionStateProvider('session').overrideWith((ref) => states.stream),
        ],
        child: const MaterialApp(
          home: SessionDashboardScreen(sessionId: 'session'),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    states.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Session not found.'), findsOneWidget);

    states.add(const SessionState(players: [], courts: []));
    await tester.pumpAndSettle();
    expect(find.text('No courts configured.'), findsOneWidget);
    expect(find.text('No players waiting.'), findsOneWidget);

    states.addError(StateError('session stream failed'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load dashboard. Retry'), findsOneWidget);
  });

  testWidgets(
    'opens from session detail and reflects committed match changes',
    (tester) async {
      final database = CourtQueueDatabase(NativeDatabase.memory());
      final repository = SessionRepository(database);
      final start = DateTime.utc(2026, 12, 4);
      var now = start;
      var clockReads = 0;
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.runAsync(database.close);
        await tester.binding.setSurfaceSize(null);
      });

      await tester.runAsync(() async {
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
        await seedDashboardCourtsAndMatches(database);
      });
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWith((ref) => database),
            liveMatchClockProvider.overrideWithValue(() {
              clockReads++;
              return now;
            }),
          ],
          child: const CourtQueueApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Doubles'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dashboard'));
      await tester.pumpAndSettle();

      const teams = 'Player 0 & Player 1 vs Player 2 & Player 3';
      expect(find.text('Session dashboard'), findsOneWidget);
      expect(find.text('Available'), findsNWidgets(2));
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Upcoming matches'), findsNWidgets(3));
      expect(find.text('No upcoming matches.'), findsOneWidget);
      expect(find.text(teams), findsOneWidget);
      expect(find.text('Player 3'), findsOneWidget);
      expect(clockReads, 0);

      now = start.add(const Duration(minutes: 2));
      await repository.startMatch(
        cmdId: 'start',
        sessionId: 'session',
        matchId: 'start',
        now: start,
      );
      await tester.pumpAndSettle();
      expect(find.text('Occupied'), findsOneWidget);
      expect(find.text(teams), findsOneWidget);
      expect(find.text('02:00 elapsed'), findsOneWidget);
      expect(find.text('No players waiting.'), findsOneWidget);

      now = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.text('02:01 elapsed'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Dashboard'), findsOneWidget);
      final readsAfterPop = clockReads;
      now = start.add(const Duration(minutes: 3));
      await tester.pump(const Duration(seconds: 2));
      expect(clockReads, readsAfterPop);

      await tester.tap(find.text('Dashboard'));
      await tester.pumpAndSettle();
      expect(find.text('03:00 elapsed'), findsOneWidget);

      await repository.completeMatch(
        cmdId: 'complete',
        sessionId: 'session',
        matchId: 'start',
        now: now,
      );
      await tester.pumpAndSettle();
      expect(find.text('Available'), findsNWidgets(2));
      expect(find.text(teams), findsNothing);
      expect(find.text('03:00 elapsed'), findsNothing);
      expect(find.text('Player 3'), findsOneWidget);
      final readsAfterCompletion = clockReads;
      await tester.pump(const Duration(seconds: 2));
      expect(clockReads, readsAfterCompletion);
    },
  );
}
