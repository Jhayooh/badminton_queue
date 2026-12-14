import 'dart:async';

import 'package:badminton_queue/badminton_queue.dart' as engine;
import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/data/database_provider.dart';
import 'package:court_queue/features/dashboard/domain/session_dashboard_provider.dart';
import 'package:court_queue/features/dashboard/presentation/court_fallback.dart';
import 'package:court_queue/features/dashboard/presentation/isometric_court.dart';
import 'package:court_queue/features/dashboard/presentation/session_dashboard_screen.dart';
import 'package:court_queue/features/matches/domain/live_matches_provider.dart';
import 'package:court_queue/features/matches/presentation/live_matches_screen.dart';
import 'package:court_queue/features/queue/domain/waiting_queue_provider.dart';
import 'package:court_queue/features/sessions/domain/session_providers.dart';
import 'package:court_queue/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/semantics.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/dashboard_fixture.dart';

bool isCourtPaintBoundary(Widget widget) =>
    widget is RepaintBoundary && widget.child is CustomPaint;

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    // These dashboard tests settle navigation and layout. The rally tests
    // exercise the repeating ticker independently.
    final dispatcher = binding.platformDispatcher;
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
  });

  testWidgets('standalone court fallbacks show availability and empty queues', (
    tester,
  ) async {
    for (final isOperational in [true, false]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CourtFallback(
              court: CourtDashboard(
                id: 'empty',
                number: 3,
                isOperational: isOperational,
                activeMatch: null,
                upcomingMatches: const [],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Court 3').hitTestable(), findsOneWidget);
      expect(
        find.text(isOperational ? 'Available' : 'Unavailable').hitTestable(),
        findsOneWidget,
      );
      expect(find.text('No upcoming matches.').hitTestable(), findsOneWidget);
    }
  });

  testWidgets('court views share match data in compact and wide layouts', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(400, 800));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionDashboardProvider('session').overrideWith(
            (ref) => const AsyncData(
              SessionDashboard(
                courts: [
                  CourtDashboard(
                    id: 'first',
                    number: 1,
                    isOperational: true,
                    activeMatch: LiveMatchRow(
                      id: 'active',
                      courtNumber: 1,
                      teamA: 'Ana & Jo & Bea',
                      teamB: 'Cal & Dan',
                      elapsed: Duration(minutes: 16),
                      isPaused: true,
                      expectedDuration: Duration(minutes: 15),
                    ),
                    teamAPlayers: [
                      (id: 'ana', name: 'Ana & Jo'),
                      (id: 'bea', name: 'Bea'),
                    ],
                    teamBPlayers: [
                      (id: 'cal', name: 'Cal'),
                      (id: 'dan', name: 'Dan'),
                    ],
                    upcomingMatches: [
                      UpcomingCourtMatch(
                        id: 'next',
                        teamA: 'Eva & Fay',
                        teamB: 'Gil & Hal',
                        status: MatchStatus.confirmed,
                      ),
                    ],
                  ),
                ],
                waitingPlayers: [],
              ),
            ),
          ),
        ],
        child: const MaterialApp(
          home: SessionDashboardScreen(sessionId: 'session'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    void checkSummary() {
      for (final label in [
        'Court 1',
        'Occupied',
        'Ana & Jo & Bea vs Cal & Dan',
        '16:00 elapsed · Paused · Overtime',
        'Upcoming matches',
        'Eva & Fay vs Gil & Hal',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }

    checkSummary();
    final art = find.byType(IsometricCourt);
    expect(art, findsOneWidget);
    expect(
      find.descendant(
        of: art,
        matching: find.byWidgetPredicate(isCourtPaintBoundary),
      ),
      findsOneWidget,
    );
    for (final name in ['Ana & Jo', 'Bea', 'Cal', 'Dan']) {
      expect(
        find.descendant(of: art, matching: find.text(name)),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(name), findsNothing);
    }
    expect(
      find.bySemanticsLabel(RegExp(r'Ana & Jo & Bea vs Cal & Dan')),
      findsOneWidget,
    );
    await tester.tap(find.text('Show 2D view'));
    await tester.pumpAndSettle();
    expect(art, findsNothing);
    expect(find.bySemanticsLabel('2D court view'), findsOneWidget);
    checkSummary();
    await tester.binding.setSurfaceSize(const Size(840, 800));
    await tester.pumpAndSettle();
    expect(find.byType(CourtFallback), findsOneWidget);
    checkSummary();
    await tester.tap(find.text('Show isometric view'));
    await tester.pumpAndSettle();
    expect(art, findsOneWidget);
    checkSummary();

    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(art, findsNothing);
    expect(find.byType(CourtFallback), findsOneWidget);
    checkSummary();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    await tester.binding.setSurfaceSize(const Size(300, 800));
    await tester.pumpAndSettle();
    expect(art, findsNothing);
    expect(find.byType(CourtFallback), findsOneWidget);
    checkSummary();
    semantics.dispose();
  });

  testWidgets('dashboard switches panes and retains the selected court', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(839, 640));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionStateProvider('session').overrideWith(
            (ref) => Stream.value(
              const SessionState(
                players: [],
                courts: [
                  engine.Court(id: 'first', number: 1),
                  engine.Court(id: 'second', number: 2),
                ],
              ),
            ),
          ),
        ],
        child: const MaterialApp(
          home: SessionDashboardScreen(sessionId: 'session'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final pager = find.byType(PageView);
    final waiting = find.text('Waiting players');
    final sheet = find.byType(BottomSheet);
    final compactUpcoming = find.byTooltip('Show upcoming matches');
    final wideUpcoming = find.text('Show upcoming matches');
    final courtDetails = find.text('Court details');
    final courtTwo = find.text('Court 2').hitTestable();

    Future<void> checkActions(Finder upcoming) async {
      await tester.tap(upcoming);
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      await tester.tap(find.byTooltip('Close upcoming matches'));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);

      await tester.tap(courtDetails);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Court 2'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byTooltip('Next court'));
    await tester.pumpAndSettle();
    expect(courtTwo, findsOneWidget);
    expect(
      tester.getTopLeft(waiting).dy,
      greaterThan(tester.getRect(pager).bottom),
    );
    expect(wideUpcoming, findsNothing);
    await checkActions(compactUpcoming);

    await tester.binding.setSurfaceSize(const Size(840, 640));
    await tester.pumpAndSettle();
    expect(courtTwo, findsOneWidget);
    expect(
      tester.getTopLeft(waiting).dx,
      greaterThan(tester.getRect(pager).right),
    );
    expect(
      tester.getTopLeft(wideUpcoming).dx,
      greaterThan(tester.getRect(pager).right),
    );
    expect(compactUpcoming, findsNothing);
    await checkActions(wideUpcoming);

    await tester.binding.setSurfaceSize(const Size(400, 640));
    await tester.pumpAndSettle();
    expect(courtTwo, findsOneWidget);
    expect(
      tester.getTopLeft(waiting).dy,
      greaterThan(tester.getRect(pager).bottom),
    );
    expect(compactUpcoming, findsOneWidget);
    expect(wideUpcoming, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide dashboard actions at 840 by 200 with 2x text', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(840, 200));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionDashboardProvider('session').overrideWith(
            (ref) => const AsyncData(
              SessionDashboard(
                courts: [
                  CourtDashboard(
                    id: 'one',
                    number: 1,
                    isOperational: true,
                    activeMatch: null,
                    upcomingMatches: [],
                  ),
                  CourtDashboard(
                    id: 'two',
                    number: 2,
                    isOperational: true,
                    activeMatch: null,
                    upcomingMatches: [],
                  ),
                ],
                waitingPlayers: [],
              ),
            ),
          ),
        ],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const SessionDashboardScreen(sessionId: 'session'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Court details').hitTestable(), findsOneWidget);
    expect(find.byTooltip('Next court').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Show upcoming matches'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.tap(find.byTooltip('Close upcoming matches'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact pager actions at 320 by 200 with 2x text', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(320, 200));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionStateProvider('session').overrideWith(
            (ref) => Stream.value(
              const SessionState(
                players: [],
                courts: [
                  engine.Court(id: 'first', number: 1),
                  engine.Court(id: 'second', number: 2),
                ],
              ),
            ),
          ),
        ],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const SessionDashboardScreen(sessionId: 'session'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final pager = find.byType(PageView);
    final previous = find.byTooltip('Previous court').hitTestable();
    final next = find.byTooltip('Next court').hitTestable();
    final details = find.byTooltip('Court details').hitTestable();

    void checkControl(Finder finder, String tooltip, {required bool enabled}) {
      expect(finder, findsOneWidget);
      final data = tester.getSemantics(finder).getSemanticsData();
      expect(data.tooltip, tooltip);
      expect(data.hasAction(SemanticsAction.tap), enabled);
    }

    expect(find.text('1 of 2'), findsOneWidget);
    checkControl(previous, 'Previous court', enabled: false);
    checkControl(next, 'Next court', enabled: true);
    checkControl(details, 'Court details', enabled: true);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('2 of 2'), findsOneWidget);

    final upcoming = find.descendant(
      of: pager,
      matching: find.text('Upcoming matches'),
    );
    await Scrollable.ensureVisible(tester.element(upcoming), alignment: 0.5);
    await tester.pumpAndSettle();
    expect(upcoming.hitTestable(), findsOneWidget);
    checkControl(previous, 'Previous court', enabled: true);
    checkControl(next, 'Next court', enabled: false);
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(find.text('1 of 2'), findsOneWidget);

    await tester.drag(pager, const Offset(-280, 0));
    await tester.pumpAndSettle();
    expect(find.text('2 of 2'), findsOneWidget);

    expect(details, findsOneWidget);
    await tester.tap(details);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Court 2'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('2 of 2'), findsOneWidget);

    await tester.binding.setSurfaceSize(const Size(840, 200));
    await tester.pumpAndSettle();
    expect(find.text('2 of 2'), findsOneWidget);
    expect(find.text('Court details').hitTestable(), findsOneWidget);
    await tester.binding.setSurfaceSize(const Size(320, 200));
    await tester.pumpAndSettle();
    expect(find.text('2 of 2'), findsOneWidget);
    expect(details, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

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

  testWidgets('waiting strip scrolls in provider order at large text sizes', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final semantics = tester.ensureSemantics();
    const first = 'Zoe With a Long Name That Wraps';
    const second = 'Amelia';
    const last = 'Ben';
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionDashboardProvider('session').overrideWith(
            (ref) => AsyncData(
              SessionDashboard(
                courts: const [
                  CourtDashboard(
                    id: 'court',
                    number: 1,
                    isOperational: true,
                    activeMatch: null,
                    upcomingMatches: [],
                  ),
                ],
                waitingPlayers: [
                  for (final name in [first, second, last])
                    WaitingPlayer(
                      id: name,
                      name: name,
                      skill: 2,
                      attendance: 'waiting',
                      waitingSince: null,
                      expectedDeparture: DateTime.utc(2026, 12, 4, 12),
                    ),
                ],
              ),
            ),
          ),
        ],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const SessionDashboardScreen(sessionId: 'session'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final strip = find.byWidgetPredicate(
      (widget) =>
          widget is SingleChildScrollView &&
          widget.scrollDirection == Axis.horizontal,
    );
    await tester.ensureVisible(find.text(first));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text(first)).dx,
      lessThan(tester.getTopLeft(find.text(second)).dx),
    );
    expect(
      tester.getTopLeft(find.text(second)).dx,
      lessThan(tester.getTopLeft(find.text(last)).dx),
    );
    expect(find.text(first).hitTestable(), findsOneWidget);
    expect(find.text(last).hitTestable(), findsNothing);
    expect(find.textContaining('Skill 2 · Waiting'), findsNWidgets(3));
    expect(find.textContaining('Wait time unavailable'), findsNWidgets(3));
    expect(find.textContaining('Expected departure'), findsNWidgets(3));
    SemanticsNode? node = tester.getSemantics(find.text(first));
    while (node != null &&
        !node.getSemanticsData().hasAction(SemanticsAction.scrollLeft)) {
      node = node.parent;
    }
    semantics.dispose();
    expect(node, isNotNull);

    await tester.dragFrom(
      tester.getTopLeft(strip) + const Offset(280, 20),
      const Offset(-275, 0),
    );
    await tester.pumpAndSettle();
    await tester.dragFrom(
      tester.getTopLeft(strip) + const Offset(280, 20),
      const Offset(-275, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text(last).hitTestable(), findsOneWidget);
    expect(find.text(first).hitTestable(), findsNothing);
    expect(tester.takeException(), isNull);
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
      final waitingStrip = find.byWidgetPredicate(
        (widget) =>
            widget is SingleChildScrollView &&
            widget.scrollDirection == Axis.horizontal,
      );
      Finder waitingPlayer(int index) => find.descendant(
        of: waitingStrip,
        matching: find.text('Player $index'),
      );
      expect(find.text('Session dashboard'), findsOneWidget);
      expect(find.text('Available'), findsOneWidget);
      expect(find.text('Upcoming matches'), findsOneWidget);
      expect(find.text(teams), findsOneWidget);
      expect(find.text('Player 3'), findsOneWidget);
      expect(clockReads, 0);

      await repository.setPlayerStatus(
        cmdId: 'take-break',
        sessionId: 'session',
        membershipId: 'member-3',
        status: AttendanceStatus.onBreak,
        now: start,
      );
      await tester.pumpAndSettle();
      expect(find.text('Player 3'), findsNothing);
      expect(find.text('Player 0'), findsOneWidget);

      await repository.setPlayerStatus(
        cmdId: 'return-from-break',
        sessionId: 'session',
        membershipId: 'member-3',
        status: AttendanceStatus.waiting,
        now: start,
      );
      await tester.pumpAndSettle();
      expect(find.text('Player 3'), findsOneWidget);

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
        [
          'Upcoming matches',
          'Court 1',
          'suggested',
          'start',
          'a',
          'z',
          'Court 2',
          'other',
        ],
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
      expect(waitingStrip, findsNothing);
      await tester.tap(find.byTooltip('Previous court'));
      await tester.pumpAndSettle();
      expect(find.text('Occupied'), findsOneWidget);
      expect(find.text(teams), findsOneWidget);
      expect(find.text('02:00 elapsed'), findsOneWidget);
      final art = find.byType(IsometricCourt);
      for (var index = 0; index < 4; index++) {
        expect(
          find.descendant(of: art, matching: find.text('Player $index')),
          findsOneWidget,
        );
      }
      final courtBoundary = find.descendant(
        of: art,
        matching: find.byWidgetPredicate(isCourtPaintBoundary),
      );
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        courtBoundary,
      );
      final courtPicture = boundary.debugLayer!.firstChild;
      expect(courtPicture, isNotNull);
      expect(find.text('No players waiting.'), findsOneWidget);

      now = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.text('02:01 elapsed'), findsOneWidget);
      expect(tester.renderObject(courtBoundary), same(boundary));
      expect(boundary.debugLayer!.firstChild, same(courtPicture));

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
      expect(
        find.descendant(of: art, matching: find.text('Player 0')),
        findsNothing,
      );
      expect(find.text('03:00 elapsed'), findsNothing);
      expect(find.text('No players waiting.'), findsNothing);
      for (var index = 0; index < 4; index++) {
        expect(waitingPlayer(index), findsOneWidget);
      }
      final readsAfterCompletion = clockReads;
      await tester.pump(const Duration(seconds: 2));
      expect(clockReads, readsAfterCompletion);
    },
  );
}
