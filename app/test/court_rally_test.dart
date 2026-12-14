import 'package:badminton_queue_db/badminton_queue_db.dart' show MatchStatus;
import 'package:court_queue/features/dashboard/domain/session_dashboard_provider.dart';
import 'package:court_queue/features/dashboard/presentation/court_rally.dart';
import 'package:court_queue/features/dashboard/presentation/isometric_court.dart';
import 'package:court_queue/features/dashboard/presentation/session_dashboard_screen.dart';
import 'package:court_queue/features/matches/domain/live_matches_provider.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('four flights meet at the racket heads, including the loop wrap', () {
    const contacts = [
      (0, RallyPlayer.a1, RallyPlayer.b2),
      (1950, RallyPlayer.b2, RallyPlayer.a2),
      (2670, RallyPlayer.a2, RallyPlayer.b1),
      (3890, RallyPlayer.b1, RallyPlayer.a1),
      (5210, RallyPlayer.a1, RallyPlayer.b2),
    ];
    for (final (millis, hitter, receiver) in contacts) {
      final phase = millis / CourtRally.duration.inMilliseconds;
      final at = CourtRally.shuttle(phase);
      expect(at.from, hitter);
      expect(at.to, receiver);
      expect(at.ground, hitter.contact);
      expect(at.height, hitter.contactHeight);
      expect(
        CourtRally.racketHead(hitter, phase, hitter.feet, hitter.contact),
        at.ground,
      );
      for (final nearby in [phase - .00001, phase + .00001]) {
        final shuttle = CourtRally.shuttle(nearby);
        expect((shuttle.ground - at.ground).distance, lessThan(.001));
        expect(shuttle.height, closeTo(at.height, .001));
      }
    }
    expect(RallyPlayer.b2.feet.dx, greaterThan(12.64));
    expect(CourtRally.shuttle(.18).height, greaterThan(3.8));
    expect(
      CourtRally.shuttle(.40).height,
      greaterThan(CourtRally.shuttle(.48).height),
    );
  });

  testWidgets('scrolling the dashboard court out of view stops rally frames', (
    tester,
  ) async {
    final binding = tester.binding;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionDashboardProvider('rally').overrideWith(
            (ref) => AsyncData(
              SessionDashboard(
                courts: [
                  CourtDashboard(
                    id: _court.id,
                    number: _court.number,
                    isOperational: _court.isOperational,
                    activeMatch: _court.activeMatch,
                    teamAPlayers: _court.teamAPlayers,
                    teamBPlayers: _court.teamBPlayers,
                    upcomingMatches: List.generate(
                      12,
                      (index) => UpcomingCourtMatch(
                        id: 'next-$index',
                        teamA: 'Eva & Fay',
                        teamB: 'Gil & Hal',
                        status: MatchStatus.confirmed,
                      ),
                    ),
                  ),
                ],
                waitingPlayers: const [],
              ),
            ),
          ),
        ],
        child: const MaterialApp(
          home: SessionDashboardScreen(sessionId: 'rally'),
        ),
      ),
    );
    await tester.pump();
    expect(binding.hasScheduledFrame, isTrue);

    final art = find.byType(IsometricCourt);
    final scroll = find.ancestor(
      of: art,
      matching: find.byType(SingleChildScrollView),
    );
    final position = Scrollable.of(
      tester.element(art),
      axis: Axis.vertical,
    ).position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
    await tester.pump();
    expect(
      tester.getBottomLeft(art).dy,
      lessThanOrEqualTo(tester.getTopLeft(scroll).dy),
    );
    expect(binding.hasScheduledFrame, isFalse);

    position.jumpTo(position.minScrollExtent);
    await tester.pump();
    await tester.pump();
    expect(tester.getRect(art).overlaps(tester.getRect(scroll)), isTrue);
    expect(binding.hasScheduledFrame, isTrue);
    expect(find.text('16:00 elapsed'), findsOneWidget);
  });

  testWidgets(
    'A1 badge leaves the racket and shuttle visible at loop contact',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      const boundaryKey = ValueKey('rally capture');
      await tester.pumpWidget(
        const MaterialApp(
          home: Center(
            child: SizedBox(
              width: 506,
              child: RepaintBoundary(
                key: boundaryKey,
                child: IsometricCourt(court: _court),
              ),
            ),
          ),
        ),
      );

      final art = find.byKey(boundaryKey);
      final badge = find
          .ancestor(
            of: find.text('Ana & Jo'),
            matching: find.byType(DecoratedBox),
          )
          .first;
      // A1's projected contact in the 800-wide scene.
      const scale = 506 / 800;
      const contact = Offset(180.56 * scale, 148.315 * scale);
      final globalContact = tester.getTopLeft(art) + contact;
      expect(
        tester
            .getRect(badge)
            .overlaps(
              Rect.fromCircle(center: globalContact, radius: 12 * scale),
            ),
        isFalse,
      );
      expect(tester.widget<Text>(find.text('Ana & Jo')).style!.fontSize, 14);

      final boundary = tester.renderObject<RenderRepaintBoundary>(art);
      for (final elapsed in [Duration.zero, CourtRally.duration]) {
        await tester.pump(elapsed);
        final centerColor = await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          try {
            final pixels = (await image.toByteData())!;
            final index =
                (contact.dy * 2).floor() * image.width +
                (contact.dx * 2).floor();
            return pixels.getUint32(index * 4);
          } finally {
            image.dispose();
          }
        });
        expect(
          centerColor,
          0xffe5a0ff,
          reason: 'Shuttle at ${elapsed.inMilliseconds} ms',
        );
      }
    },
  );

  testWidgets('rally stops in background, hidden court and reduced motion', (
    tester,
  ) async {
    final binding = tester.binding;
    final visibility = ValueNotifier(true);
    addTearDown(visibility.dispose);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              child: ValueListenableBuilder(
                valueListenable: visibility,
                builder: (context, visible, child) =>
                    TickerMode(enabled: visible, child: child!),
                child: const DashboardCourt(court: _court),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(binding.hasScheduledFrame, isTrue);
    for (final name in ['Ana & Jo', 'Bea', 'Cal', 'Dan']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('16:00 elapsed'), findsOneWidget);

    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpAndSettle();
    expect(binding.hasScheduledFrame, isFalse);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(binding.hasScheduledFrame, isTrue);

    visibility.value = false;
    await tester.pumpAndSettle();
    expect(binding.hasScheduledFrame, isFalse);
    visibility.value = true;
    await tester.pump();
    expect(binding.hasScheduledFrame, isTrue);

    final navigator = Navigator.of(tester.element(find.byType(DashboardCourt)));
    navigator.push<void>(
      MaterialPageRoute(builder: (_) => const Scaffold(body: Text('Details'))),
    );
    await tester.pumpAndSettle();
    expect(binding.hasScheduledFrame, isFalse);
    navigator.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(binding.hasScheduledFrame, isTrue);

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await tester.pumpAndSettle();
    expect(binding.hasScheduledFrame, isFalse);
    expect(find.text('Ana & Jo'), findsOneWidget);
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pump();
    expect(binding.hasScheduledFrame, isTrue);

    final semantics = tester.ensureSemantics();
    await tester.tap(find.text('Show 2D view'));
    await tester.pumpAndSettle();
    expect(find.byType(IsometricCourt), findsNothing);
    expect(find.bySemanticsLabel('2D court view'), findsOneWidget);
    expect(find.text('Ana & Jo & Bea vs Cal & Dan'), findsOneWidget);
    expect(find.text('16:00 elapsed'), findsOneWidget);
    semantics.dispose();
  });
}

const _court = CourtDashboard(
  id: 'court',
  number: 1,
  isOperational: true,
  activeMatch: LiveMatchRow(
    id: 'match',
    courtNumber: 1,
    teamA: 'Ana & Jo & Bea',
    teamB: 'Cal & Dan',
    elapsed: Duration(minutes: 16),
    isPaused: false,
    expectedDuration: Duration(minutes: 20),
  ),
  teamAPlayers: [(id: 'a1', name: 'Ana & Jo'), (id: 'a2', name: 'Bea')],
  teamBPlayers: [(id: 'b1', name: 'Cal'), (id: 'b2', name: 'Dan')],
  upcomingMatches: [],
);
