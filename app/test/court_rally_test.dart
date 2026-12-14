import 'package:court_queue/features/dashboard/domain/session_dashboard_provider.dart';
import 'package:court_queue/features/dashboard/presentation/court_rally.dart';
import 'package:court_queue/features/dashboard/presentation/isometric_court.dart';
import 'package:court_queue/features/matches/domain/live_matches_provider.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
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
