import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/data/database_provider.dart';
import 'package:court_queue/features/dashboard/presentation/session_dashboard_screen.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/dashboard_fixture.dart';

void main() {
  late CourtQueueDatabase database;
  late SessionRepository repository;
  final now = DateTime.utc(2026, 12, 4);

  final sheet = find.byType(BottomSheet);
  Finder inSheet(Finder matching) =>
      find.descendant(of: sheet, matching: matching);
  Finder row(String id) => inSheet(find.byKey(ValueKey(id)));
  Finder control(String id, String label) =>
      find.descendant(of: row(id), matching: find.byTooltip(label));

  Future<void> openSheet(WidgetTester tester) async {
    database = CourtQueueDatabase(NativeDatabase.memory());
    repository = SessionRepository(database);
    await tester.binding.setSurfaceSize(const Size(400, 1300));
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
        now: now,
        details: SessionDetails(
          name: 'Doubles',
          status: SessionStatus.active,
          plannedStartAt: now,
          plannedEndAt: now.add(const Duration(hours: 2)),
          defaultMatchDurationMinutes: 15,
        ),
      );
      await seedDashboardCourtsAndMatches(database);
      for (final (id, courtId, position, origin) in [
        ('manual', 'z-court', 2, MatchOrigin.manual),
        ('locked', 'z-court', 3, MatchOrigin.auto),
        ('last', 'z-court', 6, MatchOrigin.auto),
        ('other-first', 'a-court', 1, MatchOrigin.auto),
        ('other-last', 'a-court', 2, MatchOrigin.auto),
      ]) {
        await database
            .into(database.matches)
            .insert(
              MatchesCompanion.insert(
                id: id,
                sessionId: 'session',
                courtId: Value(courtId),
                queuePosition: Value(position),
                status: MatchStatus.suggested,
                origin: origin,
                expectedDurationSec: 900,
              ),
            );
      }
      await database
          .into(database.matchPlayers)
          .insert(
            MatchPlayersCompanion.insert(
              matchId: 'locked',
              playerSessionId: 'member-0',
              team: MatchTeam.a,
              isLocked: const Value(true),
            ),
          );
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWith((ref) => database)],
        child: const MaterialApp(
          home: SessionDashboardScreen(sessionId: 'session'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show upcoming matches'));
    await tester.pumpAndSettle();
  }

  Future<Map<String, int>> positions() async => {
    for (final match in await database.select(database.matches).get())
      match.id: match.queuePosition,
  };

  void expectOrder(WidgetTester tester, List<String> ids) {
    final offsets = [for (final id in ids) tester.getTopLeft(row(id)).dy];
    expect(offsets, orderedEquals(offsets.toList()..sort()));
  }

  Future<TestGesture> beginDrag(WidgetTester tester, String source) async {
    final gesture = await tester.startGesture(
      tester.getCenter(control(source, 'Drag to reorder')),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      find.byKey(const ValueKey('suggestion-drag-feedback')),
      findsOneWidget,
    );
    return gesture;
  }

  Future<void> drop(
    WidgetTester tester,
    TestGesture gesture,
    String destination,
  ) async {
    await gesture.moveTo(Offset(340, tester.getCenter(row(destination)).dy));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
  }

  testWidgets('labeled tap moves swap editable positions only', (tester) async {
    await openSheet(tester);
    final before = await positions();
    for (final id in ['start', 'manual', 'locked', 'a', 'z']) {
      expect(row(id), findsOneWidget);
      expect(control(id, 'Move up'), findsNothing);
      expect(control(id, 'Move down'), findsNothing);
      expect(control(id, 'Drag to reorder'), findsNothing);
    }
    final moveDown = control('suggested', 'Move down');
    expect(
      tester
          .widget<IconButton>(
            find.ancestor(
              of: control('suggested', 'Move up'),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(moveDown);
    await tester.pumpAndSettle();

    expect(await positions(), {...before, 'suggested': 6, 'last': 0});
    expectOrder(tester, [
      'last',
      'start',
      'manual',
      'locked',
      'a',
      'z',
      'suggested',
    ]);
    await tester.tap(control('suggested', 'Move up'));
    await tester.pumpAndSettle();
    expect(await positions(), before);
    expectOrder(tester, ['suggested', 'start', 'last']);
  });

  testWidgets('drag stays on its court and renders the committed order', (
    tester,
  ) async {
    await openSheet(tester);
    final before = await positions();
    await drop(tester, await beginDrag(tester, 'suggested'), 'other-first');
    expect(await positions(), before);
    await drop(tester, await beginDrag(tester, 'suggested'), 'locked');
    expect(await positions(), before);
    await drop(tester, await beginDrag(tester, 'suggested'), 'last');
    expect(await positions(), {...before, 'suggested': 6, 'last': 0});
    expectOrder(tester, [
      'last',
      'start',
      'locked',
      'suggested',
      'other-first',
    ]);
  });

  testWidgets('an active drag keeps its original version across updates', (
    tester,
  ) async {
    await openSheet(tester);
    final before = await positions();
    final gesture = await beginDrag(tester, 'suggested');
    await repository.reorderCourtSuggestions(
      cmdId: 'another-court-reorder',
      sessionId: 'session',
      courtId: 'a-court',
      sessionVersion:
          (await repository.watchSessionState('session').first)!.version,
      orderedMatchIds: ['other-last', 'other-first'],
      now: now,
    );
    await tester.pumpAndSettle();
    expectOrder(tester, ['other-last', 'other-first']);

    await drop(tester, gesture, 'last');
    expect(
      find.text('Could not reorder suggestions. Please try again.'),
      findsOneWidget,
    );
    expect(await positions(), {...before, 'other-first': 2, 'other-last': 1});
    expectOrder(tester, ['suggested', 'last', 'other-last', 'other-first']);
  });

  testWidgets('a failed write rolls back and refreshed rows allow retry', (
    tester,
  ) async {
    await openSheet(tester);
    final before = await positions();
    await database.customStatement("""
      CREATE TRIGGER reject_reorder BEFORE UPDATE OF queue_position ON matches
      BEGIN SELECT RAISE(ABORT, 'test write failure'); END
    """);
    await tester.tap(control('suggested', 'Move down'));
    await tester.pumpAndSettle();
    final error = find.text('Could not reorder suggestions. Please try again.');
    expect(error.hitTestable(), findsOneWidget);
    expect(await positions(), before);
    expectOrder(tester, ['suggested', 'start', 'last']);

    await database.customStatement('DROP TRIGGER reject_reorder');
    await tester.tap(control('suggested', 'Move down'));
    await tester.pumpAndSettle();
    expect(error, findsNothing);
    expect(await positions(), {...before, 'suggested': 6, 'last': 0});
    expectOrder(tester, ['last', 'start', 'suggested']);
  });
}
