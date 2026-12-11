import 'dart:async';

import 'package:badminton_queue/badminton_queue.dart' as engine;
import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/data/database_provider.dart';
import 'package:court_queue/features/dashboard/presentation/session_dashboard_screen.dart';
import 'package:court_queue/features/matches/domain/live_matches_provider.dart';
import 'package:court_queue/features/matches/presentation/live_matches_screen.dart';
import 'package:court_queue/features/sessions/domain/session_providers.dart';
import 'package:court_queue/main.dart';
import 'package:drift/native.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/dashboard_fixture.dart';

void main() {
  testWidgets('court details handle an initially missing court ID', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionStateProvider('session').overrideWith(
            (ref) => Stream.value(
              const SessionState(
                players: [],
                courts: [engine.Court(id: 'another-court', number: 1)],
              ),
            ),
          ),
        ],
        child: const MaterialApp(
          home: LiveMatchesScreen(sessionId: 'session', courtId: 'missing'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Court not found.'), findsOneWidget);
    expect(find.text('Court 1'), findsNothing);
  });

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
    expect(find.byType(PageView), findsNothing);

    states.addError(StateError('session stream failed'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load dashboard. Retry'), findsOneWidget);
  });

  testWidgets(
    'upcoming matches sheet shows loading, empty, missing and error states',
    (tester) async {
      final states = StreamController<SessionState?>();
      addTearDown(states.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionStateProvider('session')
                .overrideWith((ref) => states.stream),
          ],
          child: const MaterialApp(
            home: SessionDashboardScreen(sessionId: 'session'),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Show upcoming matches'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final sheet = find.byType(BottomSheet);
      expect(
        find.descendant(
          of: sheet,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );

      states.add(
        const SessionState(
          players: [],
          courts: [engine.Court(id: 'first', number: 1)],
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: sheet, matching: find.text('No upcoming matches.')),
        findsOneWidget,
      );

      states.add(null);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: sheet, matching: find.text('Session not found.')),
        findsOneWidget,
      );

      states.addError(StateError('session stream failed'));
      await tester.pumpAndSettle();
      expect(find.text('Could not load upcoming matches.'), findsOneWidget);
    },
  );

  testWidgets(
    'pages by button and swipe and retains court ID on list changes',
    (tester) async {
      final states = StreamController<SessionState?>();
      addTearDown(states.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionStateProvider('session')
                .overrideWith((ref) => states.stream),
          ],
          child: const MaterialApp(
            home: SessionDashboardScreen(sessionId: 'session'),
          ),
        ),
      );

      final previous = find.byTooltip('Previous court');
      final next = find.byTooltip('Next court');
      const first = engine.Court(id: 'first', number: 1);
      const second = engine.Court(id: 'second', number: 2);
      const third = engine.Court(id: 'third', number: 3);
      Future<void> showCourts(List<engine.Court> courts) async {
        states.add(SessionState(players: [], courts: courts));
        await tester.pumpAndSettle();
      }

      await showCourts([first, second, third]);
      expect(find.text('Court 1'), findsOneWidget);
      expect(find.text('1 of 3'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(
              find.ancestor(of: previous, matching: find.byType(IconButton)),
            )
            .onPressed,
        isNull,
      );

      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Court 2'), findsOneWidget);
      expect(find.text('2 of 3'), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(-650, 0));
      await tester.pumpAndSettle();
      expect(find.text('Court 3'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(
              find.ancestor(of: next, matching: find.byType(IconButton)),
            )
            .onPressed,
        isNull,
      );

      await tester.tap(previous);
      await tester.pumpAndSettle();
      expect(find.text('Court 2'), findsOneWidget);

      const renumberedSecond = engine.Court(id: 'second', number: 4);
      await showCourts([first, third, renumberedSecond]);
      expect(find.text('Court 4'), findsOneWidget);
      expect(find.text('3 of 3'), findsOneWidget);

      await showCourts([first, third]);
      expect(find.text('Court 3'), findsOneWidget);
      expect(find.text('2 of 2'), findsOneWidget);

      await tester.tap(find.text('Court details'));
      await tester.pumpAndSettle();
      expect(find.text('Court 3'), findsOneWidget);
      const renumberedThird = engine.Court(id: 'third', number: 5);
      const replacement = engine.Court(id: 'replacement', number: 3);
      await showCourts([first, replacement, renumberedThird]);
      expect(find.widgetWithText(AppBar, 'Court 5'), findsOneWidget);
      await showCourts([first, replacement]);
      expect(find.text('Court not found.'), findsOneWidget);
      await showCourts([first]);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Court 1'), findsOneWidget);
      expect(previous, findsNothing);
      expect(next, findsNothing);
      await tester.drag(find.byType(PageView), const Offset(-650, 0));
      await tester.pumpAndSettle();
      expect(find.text('Court 1'), findsOneWidget);
    },
  );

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
      expect(find.text('Available'), findsOneWidget);
      expect(find.text('Upcoming matches'), findsOneWidget);
      expect(find.text(teams), findsOneWidget);
      expect(find.text('Player 3'), findsOneWidget);
      expect(clockReads, 0);

      await tester.tap(find.byTooltip('Show upcoming matches'));
      await tester.pumpAndSettle();
      final sheet = find.byType(BottomSheet);
      Finder inSheet(Finder matching) =>
          find.descendant(of: sheet, matching: matching);
      final rows = inSheet(find.byType(ListTile));
      expect(
        tester
            .widgetList<ListTile>(rows)
            .map(
              (tile) => switch (tile.key) {
                ValueKey<String>(:final value) => value,
                _ => (tile.title! as Text).data,
              },
            ),
        ['Upcoming matches', 'Court 1', 'start', 'a', 'z', 'Court 2', 'other'],
      );
      final upcoming = inSheet(find.byKey(const ValueKey('start')));
      expect(
        find.descendant(of: upcoming, matching: find.text(teams)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: upcoming, matching: find.text('Confirmed')),
        findsOneWidget,
      );
      expect(inSheet(find.text('Ready')), findsNWidgets(2));

      await repository.cancelMatch(
        cmdId: 'cancel-z',
        sessionId: 'session',
        matchId: 'z',
        now: start,
      );
      await tester.pumpAndSettle();
      expect(inSheet(find.byKey(const ValueKey('z'))), findsNothing);
      expect(upcoming, findsOneWidget);
      expect(inSheet(find.byKey(const ValueKey('other'))), findsOneWidget);
      await tester.tap(find.byTooltip('Close upcoming matches'));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(find.text('Session dashboard'), findsOneWidget);

      await tester.tap(find.byTooltip('Next court'));
      await tester.pumpAndSettle();
      expect(find.text('Court 2'), findsOneWidget);

      await tester.tap(find.text('Court details'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Court 2'), findsOneWidget);
      expect(find.byKey(const ValueKey('other')), findsOneWidget);
      expect(find.byKey(const ValueKey('start')), findsNothing);
      expect(find.text(teams), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Previous court'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Court details'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Court 1'), findsOneWidget);
      expect(find.byKey(const ValueKey('other')), findsNothing);
      final match = find.byKey(const ValueKey('start'));
      expect(
        find.descendant(of: match, matching: find.text(teams)),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(of: match, matching: find.text('Start match')),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: match, matching: find.text('Pause match')),
        findsOneWidget,
      );
      expect(find.text('Occupied'), findsOneWidget);
      final persisted = await (database.select(
        database.matches,
      )..where((row) => row.id.equals('start'))).getSingle();
      expect(persisted.status, MatchStatus.inProgress);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Next court'));
      now = start.add(const Duration(minutes: 2));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Court 2'), findsOneWidget);
      expect(find.text('2 of 3'), findsOneWidget);
      expect(find.text('No players waiting.'), findsOneWidget);
      await tester.tap(find.byTooltip('Previous court'));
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
      expect(find.text('Available'), findsOneWidget);
      expect(find.text(teams), findsNothing);
      expect(find.text('03:00 elapsed'), findsNothing);
      expect(find.text('Player 3'), findsOneWidget);
      final readsAfterCompletion = clockReads;
      await tester.pump(const Duration(seconds: 2));
      expect(clockReads, readsAfterCompletion);
    },
  );
}
