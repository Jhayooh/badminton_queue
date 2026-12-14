import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/features/players/domain/player_providers.dart';
import 'package:court_queue/features/sessions/domain/session_providers.dart';
import 'package:court_queue/features/sessions/presentation/session_dialog.dart';
import 'package:court_queue/main.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<CourtQueueDatabase> _open(WidgetTester tester, {DateTime? start}) async {
  final database = (await tester.runAsync(() async {
    final database = CourtQueueDatabase(NativeDatabase.memory());
    await database.select(database.sessions).get();
    return database;
  }))!;
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(database.close);
  });

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (start != null)
          sessionDialogClockProvider.overrideWithValue(() => start),
        sessionRepositoryProvider.overrideWith(
          (ref) => SessionRepository(database),
        ),
        playerRepositoryProvider.overrideWith(
          (ref) => PlayerRepository(database),
        ),
      ],
      child: const CourtQueueApp(),
    ),
  );
  await tester.pumpAndSettle();
  return database;
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<Session> _openRoster(WidgetTester tester, CourtQueueDatabase db) async {
  final now = DateTime.now().toUtc();
  await SessionRepository(db).createSession(
    cmdId: 'seed-session',
    sessionId: 'session',
    details: SessionDetails(
      name: 'Friday doubles',
      plannedStartAt: now,
      plannedEndAt: now.add(const Duration(hours: 2)),
      defaultMatchDurationMinutes: 15,
    ),
    now: now,
  );
  await PlayerRepository(db).createPlayer(
    cmdId: 'seed-player',
    player: const Player(id: 'alex', name: 'Alex', skillLevel: 2),
  );
  await PlayerRepository(db).createPlayer(
    cmdId: 'seed-second-player',
    player: const Player(id: 'sam', name: 'Sam', skillLevel: 3),
  );
  await tester.pumpAndSettle();
  await _tap(tester, 'Friday doubles');
  return db.select(db.sessions).getSingle();
}

Future<void> _rosterAction(WidgetTester tester, String action) async {
  await tester.tap(find.byTooltip('Roster actions for Alex'));
  await tester.pumpAndSettle();
  await _tap(tester, action);
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);

Finder _endButton() => find.descendant(
  of: find.widgetWithText(InputDecorator, 'Planned end'),
  matching: find.byType(TextButton),
);

Future<void> _openEndTime(WidgetTester tester) async {
  await tester.tap(_endButton());
  await tester.pumpAndSettle();
  expect(find.byType(TimePickerDialog), findsOneWidget);
  expect(find.byType(DatePickerDialog), findsNothing);
}

Future<void> _pickEndTime(
  WidgetTester tester,
  String hour,
  String minute,
) async {
  await _openEndTime(tester);
  await tester.tap(find.byIcon(Icons.keyboard_outlined));
  await tester.pumpAndSettle();
  final fields = find.descendant(
    of: find.byType(TimePickerDialog),
    matching: find.byType(TextFormField),
  );
  await tester.enterText(fields.at(0), hour);
  await tester.enterText(fields.at(1), minute);
  await _tap(tester, 'OK');
}

Future<void> _pickEndDate(WidgetTester tester, DateTime date) async {
  await tester.tap(_endButton());
  await tester.pumpAndSettle();
  expect(find.byType(DatePickerDialog), findsOneWidget);
  expect(find.byType(TimePickerDialog), findsNothing);
  await tester.tap(find.byTooltip('Switch to input'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byType(TextFormField).last,
    '${date.month}/${date.day}/${date.year}',
  );
  await _tap(tester, 'OK');
  expect(find.byType(TimePickerDialog), findsOneWidget);
  expect(find.byType(DatePickerDialog), findsNothing);
  await _tap(tester, 'OK');
}

void main() {
  testWidgets('creates a session with a same-day planned end', (tester) async {
    final start = DateTime(2026, 1, 15, 9, 30, 45);
    final db = await _open(tester, start: start);
    await _tap(tester, 'Create session');
    expect(
      tester.getCenter(_endButton()).dy,
      greaterThan(tester.getCenter(_field('Session name')).dy),
    );
    expect(
      tester.getCenter(_endButton()).dy,
      lessThan(tester.getCenter(_field('Default match duration (minutes)')).dy),
    );
    await tester.enterText(_field('Session name'), 'Morning doubles');

    await _pickEndTime(tester, '10', '15');
    expect(find.textContaining('next day'), findsNothing);
    await _tap(tester, 'Save');

    final session = await db.select(db.sessions).getSingle();
    expect(session.plannedStartAt, start.toUtc().millisecondsSinceEpoch);
    expect(
      session.plannedEndAt,
      DateTime(2026, 1, 15, 10, 15).toUtc().millisecondsSinceEpoch,
    );
  });

  testWidgets('rolls an earlier clock time into the next day', (tester) async {
    final db = await _open(tester, start: DateTime(2026, 12, 31, 23, 30));
    await _tap(tester, 'Create session');
    await tester.enterText(_field('Session name'), 'Late doubles');
    expect(find.textContaining('next day'), findsOneWidget);

    await _pickEndTime(tester, '12', '15');
    final endLabel = find.descendant(
      of: _endButton(),
      matching: find.textContaining('next day'),
    );
    expect(endLabel, findsOneWidget);
    final selectedLabel = tester.widget<Text>(endLabel).data!;

    await _openEndTime(tester);
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(
      find
          .descendant(
            of: find.byType(TimePickerDialog),
            matching: find.byType(TextFormField),
          )
          .last,
      '45',
    );
    await _tap(tester, 'Cancel');
    expect(find.text(selectedLabel), findsOneWidget);
    await _tap(tester, 'Save');

    final session = await db.select(db.sessions).getSingle();
    expect(
      session.plannedEndAt,
      DateTime(2027, 1, 1, 0, 15).toUtc().millisecondsSinceEpoch,
    );
  });

  testWidgets('rejects a planned end matching the start minute', (
    tester,
  ) async {
    final db = await _open(tester, start: DateTime(2026, 1, 15, 9, 30, 45));
    await _tap(tester, 'Create session');
    await tester.enterText(_field('Session name'), 'Morning doubles');

    await _pickEndTime(tester, '9', '30');
    expect(
      find.text('Planned end must be after the planned start.'),
      findsOneWidget,
    );
    await _tap(tester, 'Save');
    expect(await db.select(db.sessions).get(), isEmpty);

    await _pickEndTime(tester, '9', '31');
    expect(
      find.text('Planned end must be after the planned start.'),
      findsNothing,
    );
    await _tap(tester, 'Save');
    final session = await db.select(db.sessions).getSingle();
    expect(
      session.plannedEndAt,
      DateTime(2026, 1, 15, 9, 31).toUtc().millisecondsSinceEpoch,
    );
  });

  testWidgets('adds committed courts and shows validation and write errors', (
    tester,
  ) async {
    final db = await _open(tester);
    await _openRoster(tester, db);
    await tester.scrollUntilVisible(find.text('Add court').hitTestable(), 150);
    await _tap(tester, 'Add court');
    final field = find.byType(TextField);

    await tester.enterText(field, '-1');
    await _tap(tester, 'Add');
    expect(find.text('Enter a positive whole number.'), findsOneWidget);

    await db.customStatement("""
      CREATE TRIGGER reject_court_event BEFORE INSERT ON session_events
      WHEN NEW.kind = 'addCourt'
      BEGIN SELECT RAISE(ABORT, 'test court event failure'); END
    """);
    await tester.enterText(field, '2');
    await _tap(tester, 'Add');
    expect(find.text('Could not add court. Try again.'), findsOneWidget);
    expect(await db.select(db.courts).get(), isEmpty);

    await db.customStatement('DROP TRIGGER reject_court_event');
    await _tap(tester, 'Add');
    expect(find.text('Court 2'), findsOneWidget);
    expect((await db.select(db.courts).getSingle()).isOperational, isTrue);

    await tester.scrollUntilVisible(find.text('Add court').hitTestable(), 150);
    await _tap(tester, 'Add court');
    await tester.enterText(field, '2');
    await _tap(tester, 'Add');
    expect(
      find.text('Court 2 already exists in this session.'),
      findsOneWidget,
    );
    await _tap(tester, 'Cancel');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tap(tester, 'Friday doubles');
    await tester.scrollUntilVisible(find.text('Court 2').hitTestable(), 150);
    expect(find.text('Court 2'), findsOneWidget);
  });

  testWidgets('opens live matches from session detail', (tester) async {
    final db = await _open(tester);
    await _openRoster(tester, db);
    await _tap(tester, 'Live matches');
    expect(find.text('No live matches.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Queue'), findsOneWidget);
    expect(find.text('Add player'), findsOneWidget);
  });

  testWidgets('creates, activates and starts a manual match in SQLite', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final db = await _open(tester);
    const names = ['Alex', 'Bea', 'Casey', 'Dee'];
    for (final name in names) {
      await PlayerRepository(db).createPlayer(
        cmdId: 'profile-$name',
        player: Player(id: name, name: name, skillLevel: 2),
      );
    }

    await _tap(tester, 'Create session');
    await tester.enterText(_field('Session name'), 'Friday doubles');
    await _tap(tester, 'Save');
    await _tap(tester, 'Friday doubles');
    final planned = await db.select(db.sessions).getSingle();
    expect(planned.status, SessionStatus.planned);
    expect(planned.actualStartAt, isNull);
    await _tap(tester, 'Manual match');
    expect(
      find.textContaining('Start the session from session details'),
      findsOneWidget,
    );
    expect(find.text('Confirm match'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await db.customStatement("""
      CREATE TRIGGER reject_start BEFORE INSERT ON session_events
      WHEN NEW.kind = 'startSession'
      BEGIN SELECT RAISE(ABORT, 'test activation failure'); END
    """);
    await _tap(tester, 'Start session');
    expect(find.text('Could not start session. Try again.'), findsOneWidget);
    expect(await db.select(db.sessions).getSingle(), planned);
    await db.customStatement('DROP TRIGGER reject_start');
    await _tap(tester, 'Start session');
    final active = await db.select(db.sessions).getSingle();
    expect(active.status, SessionStatus.active);
    expect(active.version, planned.version + 1);
    final activation = (await db.select(db.sessionEvents).get()).singleWhere(
      (event) => event.kind == SessionCommandKind.startSession,
    );
    expect(active.actualStartAt, activation.occurredAt);
    expect(find.text('Start session'), findsNothing);

    await _tap(tester, 'Manual match');
    expect(find.textContaining('No operational courts'), findsOneWidget);
    expect(
      find.text('Four available, unassigned players are required.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Confirm match'),
          )
          .onPressed,
      isNull,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tap(tester, 'Add court');
    await tester.enterText(find.byType(TextField), '1');
    await _tap(tester, 'Add');
    final court = await db.select(db.courts).getSingle();

    for (final name in names) {
      await _tap(tester, 'Add player');
      await _tap(tester, '$name · Level 2');
      await tester.tap(find.byTooltip('Roster actions for $name'));
      await tester.pumpAndSettle();
      await _tap(tester, 'Record arrival');
    }

    await _tap(tester, 'Manual match');
    await tester.tap(find.byKey(const ValueKey('manual-match-court')));
    await tester.pumpAndSettle();
    await _tap(tester, 'Court 1');
    for (final (index, name) in names.indexed) {
      final team = index < 2 ? 'A' : 'B';
      final slot = index % 2 + 1;
      await tester.tap(find.byKey(ValueKey('Team $team · Player $slot')));
      await tester.pumpAndSettle();
      await _tap(tester, '$name (skill 2)');
    }
    await _tap(tester, 'Confirm match');
    final confirmed = await db.select(db.matches).getSingle();
    expect(confirmed.origin, MatchOrigin.manual);
    expect(confirmed.status, MatchStatus.confirmed);
    expect(confirmed.courtId, court.id);
    await _tap(tester, 'Start match');
    final playing = await db.select(db.matches).getSingle();
    expect(playing.id, confirmed.id);
    expect(playing.status, MatchStatus.inProgress);
    expect(playing.actualStartAt, isNotNull);
    expect(find.text('Playing'), findsOneWidget);
  });

  testWidgets('explains why manual setup is unavailable after a session ends', (
    tester,
  ) async {
    final db = await _open(tester);
    final now = DateTime.now().toUtc();
    await SessionRepository(db).createSession(
      cmdId: 'ended-session',
      sessionId: 'ended',
      details: SessionDetails(
        name: 'Ended doubles',
        plannedStartAt: now.subtract(const Duration(hours: 1)),
        plannedEndAt: now,
        actualStartAt: now.subtract(const Duration(hours: 1)),
        actualEndAt: now,
        defaultMatchDurationMinutes: 15,
        status: SessionStatus.ended,
      ),
      now: now,
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'Ended doubles');
    expect(find.text('Start session'), findsNothing);
    await _tap(tester, 'Manual match');
    expect(find.text('This session has ended.'), findsOneWidget);
    expect(find.text('Confirm match'), findsNothing);
  });

  testWidgets('rejects a stale picker choice after a committed roster add', (
    tester,
  ) async {
    final db = await _open(tester);
    final session = await _openRoster(tester, db);
    await _tap(tester, 'Add player');

    await SessionRepository(db).addPlayer(
      cmdId: 'external-add',
      sessionId: session.id,
      membershipId: 'member',
      playerId: 'alex',
      now: DateTime.now().toUtc(),
    );
    await tester.pumpAndSettle();
    final member = await db.select(db.playerSessions).getSingle();
    final updatedSession = await db.select(db.sessions).getSingle();
    final events = await db.select(db.sessionEvents).get();

    await _tap(tester, 'Alex · Level 2');
    expect(find.text('Could not add player.'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Alex'), findsOneWidget);
    expect(await db.select(db.playerSessions).getSingle(), member);
    expect(await db.select(db.sessions).getSingle(), updatedSession);
    expect(await db.select(db.sessionEvents).get(), events);
  });

  testWidgets('rolls back a departure clear when its event write fails', (
    tester,
  ) async {
    final db = await _open(tester);
    final session = await _openRoster(tester, db);
    final now = DateTime.now().toUtc();
    await SessionRepository(db).addPlayer(
      cmdId: 'seed-member',
      sessionId: session.id,
      membershipId: 'member',
      playerId: 'alex',
      expectedDepartureAt: now.add(const Duration(hours: 1)),
      now: now,
    );
    await tester.pumpAndSettle();
    final member = await db.select(db.playerSessions).getSingle();
    final updatedSession = await db.select(db.sessions).getSingle();
    final events = await db.select(db.sessionEvents).get();
    await db.customStatement("""
      CREATE TRIGGER reject_event BEFORE INSERT ON session_events
      BEGIN SELECT RAISE(ABORT, 'Event rejected'); END
    """);

    await _rosterAction(tester, 'Clear expected departure');
    expect(find.text('Could not update expected departure.'), findsOneWidget);
    expect(find.textContaining('Expected departure ·'), findsOneWidget);
    expect(await db.select(db.playerSessions).getSingle(), member);
    expect(await db.select(db.sessions).getSingle(), updatedSession);
    expect(await db.select(db.sessionEvents).get(), events);
  });

  testWidgets('adds a profile once and commits attendance transitions', (
    tester,
  ) async {
    final db = await _open(tester);
    await _openRoster(tester, db);
    final roster = db.select(db.playerSessions);

    await _tap(tester, 'Add player');
    await _tap(tester, 'Alex · Level 2');
    expect(find.widgetWithText(ListTile, 'Alex'), findsOneWidget);
    expect(find.text('Expected'), findsOneWidget);
    final member = await roster.getSingle();
    expect(member.playerId, 'alex');

    await _tap(tester, 'Add player');
    expect(find.text('Alex · Level 2'), findsNothing);
    expect(find.text('Sam · Level 3'), findsOneWidget);
    await _tap(tester, 'Cancel');
    expect(await roster.getSingle(), member);

    await _rosterAction(tester, 'Record arrival');
    expect(find.text('Present'), findsOneWidget);
    final arrived = await roster.getSingle();
    expect(arrived.waitingSince, arrived.actualArrivalAt);
    expect(arrived.waitingSince, isNotNull);
    expect(arrived.everPresent, isTrue);

    await _rosterAction(tester, 'Start break');
    expect(find.text('On break'), findsOneWidget);
    expect((await roster.getSingle()).waitingSince, isNull);

    await _rosterAction(tester, 'Return from break');
    expect(find.text('Waiting'), findsOneWidget);
    final returned = await roster.getSingle();
    final events = await db.select(db.sessionEvents).get();
    final attendance = events.where(
      (event) => event.kind == SessionCommandKind.setPlayerStatus,
    );
    expect(returned.waitingSince, attendance.last.occurredAt);
    expect(returned.waitingSince, greaterThan(arrived.waitingSince!));
    expect(returned.actualArrivalAt, arrived.actualArrivalAt);

    await _rosterAction(tester, 'Record departure');
    expect(find.text('Departed'), findsOneWidget);
    final departed = await roster.getSingle();
    expect(departed.actualDepartureAt, isNotNull);
    expect(departed.waitingSince, isNull);
    expect(departed.everPresent, isTrue);
  });

  testWidgets('departure saves preserve intervening arrival edits', (
    tester,
  ) async {
    final db = await _open(tester);
    final session = await _openRoster(tester, db);
    final now = DateTime.now().toUtc();
    await SessionRepository(db).addPlayer(
      cmdId: 'seed-member',
      sessionId: session.id,
      membershipId: 'member',
      playerId: 'alex',
      expectedArrivalAt: now,
      now: now,
    );
    await tester.pumpAndSettle();
    final roster = db.select(db.playerSessions);

    await _rosterAction(tester, 'Edit expected departure');
    await _tap(tester, 'OK');
    expect(find.byType(TimePickerDialog), findsOneWidget);
    final updatedArrival = now.add(const Duration(minutes: 15));
    await SessionRepository(db).updateExpectedTimes(
      cmdId: 'intervening-arrival-edit',
      sessionId: session.id,
      membershipId: 'member',
      expectedArrivalAt: updatedArrival,
      now: now,
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'OK');
    final member = await roster.getSingle();
    final plannedEnd = DateTime.fromMillisecondsSinceEpoch(
      session.plannedEndAt,
    );
    expect(
      member.expectedDepartureAt,
      plannedEnd.millisecondsSinceEpoch -
          plannedEnd.second * 1000 -
          plannedEnd.millisecond,
    );
    expect(member.expectedArrivalAt, updatedArrival.millisecondsSinceEpoch);
    expect(find.textContaining('Expected departure ·'), findsOneWidget);

    await _rosterAction(tester, 'Clear expected departure');
    final cleared = await roster.getSingle();
    expect(cleared.expectedDepartureAt, isNull);
    expect(cleared.expectedArrivalAt, member.expectedArrivalAt);
    expect(find.textContaining('Expected departure ·'), findsNothing);
  });

  testWidgets('surfaces roster write errors without changing attendance', (
    tester,
  ) async {
    final db = await _open(tester);
    await _openRoster(tester, db);
    final roster = db.select(db.playerSessions);
    await db.customStatement("""
      CREATE TRIGGER reject_add BEFORE INSERT ON player_sessions
      BEGIN SELECT RAISE(ABORT, 'Write rejected'); END
    """);
    await _tap(tester, 'Add player');
    await _tap(tester, 'Alex · Level 2');
    expect(find.text('Could not add player.'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Alex'), findsNothing);
    expect(await roster.get(), isEmpty);

    await db.customStatement('DROP TRIGGER reject_add');
    await _tap(tester, 'Add player');
    await _tap(tester, 'Alex · Level 2');
    final member = await roster.getSingle();
    await db.customStatement("""
      CREATE TRIGGER reject_attendance BEFORE UPDATE ON player_sessions
      BEGIN SELECT RAISE(ABORT, 'Write rejected'); END
    """);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await _rosterAction(tester, 'Record arrival');
    expect(find.text('Could not update attendance.'), findsOneWidget);
    expect(find.text('Expected'), findsOneWidget);
    expect(await roster.getSingle(), member);
  });

  testWidgets('validates session name and duration before writing', (
    tester,
  ) async {
    final db = await _open(tester);
    await _tap(tester, 'Create session');
    await tester.enterText(_field('Session name'), '  ');
    await tester.enterText(_field('Default match duration (minutes)'), '0');
    await _tap(tester, 'Save');
    expect(find.text('Enter a session name.'), findsOneWidget);
    expect(
      find.text('Enter a positive whole number of minutes.'),
      findsOneWidget,
    );
    expect(await db.select(db.sessions).get(), isEmpty);

    await tester.enterText(_field('Session name'), 'Friday doubles');
    await tester.enterText(_field('Default match duration (minutes)'), '1.5');
    await _tap(tester, 'Save');
    expect(
      find.text('Enter a positive whole number of minutes.'),
      findsOneWidget,
    );
    expect(await db.select(db.sessions).get(), isEmpty);
  });

  testWidgets('creates, navigates, edits and confirms deletion in SQLite', (
    tester,
  ) async {
    final db = await _open(tester);
    await _tap(tester, 'Create session');
    await tester.enterText(_field('Session name'), '  Friday doubles  ');
    await _tap(tester, 'Save');
    expect(find.widgetWithText(ListTile, 'Friday doubles'), findsOneWidget);

    await _tap(tester, 'Friday doubles');
    expect(find.widgetWithText(AppBar, 'Friday doubles'), findsOneWidget);
    expect(find.text('15 min'), findsOneWidget);
    final original = await db.select(db.sessions).getSingle();
    expect(original.defaultMatchDurationMinutes, 15);
    expect(
      original.plannedEndAt - original.plannedStartAt,
      const Duration(hours: 2).inMilliseconds,
    );

    await _tap(tester, 'Edit session');
    await tester.enterText(_field('Session name'), 'Evening doubles');
    await tester.enterText(_field('Default match duration (minutes)'), '21');
    final start = DateTime.fromMillisecondsSinceEpoch(original.plannedStartAt);
    await _pickEndDate(
      tester,
      DateTime(start.year, start.month, start.day - 1),
    );
    await _tap(tester, 'Save');
    expect(
      find.text('Planned end must be after the planned start.'),
      findsOneWidget,
    );
    expect(await db.select(db.sessions).getSingle(), original);

    final newEndDate = DateTime(start.year, start.month, start.day + 2);
    await _pickEndDate(tester, newEndDate);
    await _tap(tester, 'Save');
    expect(find.widgetWithText(AppBar, 'Evening doubles'), findsOneWidget);
    expect(find.text('21 min'), findsOneWidget);
    final updated = await db.select(db.sessions).getSingle();
    final updatedEnd = DateTime.fromMillisecondsSinceEpoch(
      updated.plannedEndAt,
    );
    expect(DateUtils.isSameDay(updatedEnd, newEndDate), isTrue);
    expect(updated.plannedStartAt, original.plannedStartAt);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Evening doubles'), findsOneWidget);
    await _tap(tester, 'Evening doubles');
    expect(find.text('21 min'), findsOneWidget);

    await _tap(tester, 'Delete session');
    expect(find.text('Delete Evening doubles?'), findsOneWidget);
    await _tap(tester, 'Cancel');
    expect((await db.select(db.sessions).getSingle()).deletedAt, isNull);
    await _tap(tester, 'Delete session');
    await _tap(tester, 'Delete');
    expect(find.text('No sessions yet.'), findsOneWidget);
    expect((await db.select(db.sessions).getSingle()).deletedAt, isNotNull);

    final context = tester.element(find.byType(CourtQueueApp));
    final router = ProviderScope.containerOf(context).read(routerProvider);
    router.go('/sessions/${original.id}');
    await tester.pumpAndSettle();
    expect(find.text('Session not found.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('No sessions yet.'), findsOneWidget);
  });

  testWidgets('stale delete confirmation surfaces the repository guard', (
    tester,
  ) async {
    final db = await _open(tester);
    await _tap(tester, 'Create session');
    await tester.enterText(_field('Session name'), 'Friday doubles');
    await _tap(tester, 'Save');
    final original = await db.select(db.sessions).getSingle();
    await _tap(tester, 'Friday doubles');
    await _tap(tester, 'Delete session');

    await SessionRepository(db).deleteSession(
      cmdId: 'external-delete',
      sessionId: original.id,
      now: DateTime.now().toUtc(),
    );
    final deleted = await db.select(db.sessions).getSingle();
    await tester.pumpAndSettle();
    await _tap(tester, 'Delete');

    expect(find.text('Could not delete session.'), findsOneWidget);
    expect(await db.select(db.sessions).getSingle(), deleted);
    await _tap(tester, 'Cancel');
    expect(find.text('Session not found.'), findsOneWidget);
  });

  testWidgets('failed create, edit and delete stay open without a UI update', (
    tester,
  ) async {
    final db = await _open(tester);
    final now = DateTime.now().toUtc();
    await SessionRepository(db).createSession(
      cmdId: 'seed',
      sessionId: 'session',
      details: SessionDetails(
        name: 'Original',
        plannedStartAt: now,
        plannedEndAt: now.add(const Duration(hours: 1)),
        defaultMatchDurationMinutes: 15,
      ),
      now: now,
    );
    await db.customStatement("""
      CREATE TRIGGER reject_create BEFORE INSERT ON sessions
      BEGIN SELECT RAISE(ABORT, 'Write rejected'); END
    """);
    await db.customStatement("""
      CREATE TRIGGER reject_update BEFORE UPDATE ON sessions
      BEGIN SELECT RAISE(ABORT, 'Write rejected'); END
    """);
    await tester.pumpAndSettle();

    await _tap(tester, 'Create session');
    await tester.enterText(_field('Session name'), 'New session');
    await _tap(tester, 'Save');
    expect(find.text('Could not save session.'), findsOneWidget);
    expect(find.text('New session'), findsOneWidget);
    await _tap(tester, 'Cancel');

    await _tap(tester, 'Original');
    await _tap(tester, 'Edit session');
    await tester.enterText(_field('Session name'), 'New name');
    await _tap(tester, 'Save');
    expect(find.text('Could not save session.'), findsOneWidget);
    expect(find.text('New name'), findsOneWidget);
    await _tap(tester, 'Cancel');

    await _tap(tester, 'Delete session');
    await _tap(tester, 'Delete');
    expect(find.text('Could not delete session.'), findsOneWidget);
    await _tap(tester, 'Cancel');
    expect(find.widgetWithText(AppBar, 'Original'), findsOneWidget);
    final persisted = await db.select(db.sessions).getSingle();
    expect(persisted.name, 'Original');
    expect(persisted.deletedAt, isNull);
  });
}
