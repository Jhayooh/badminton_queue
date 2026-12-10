import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/data/database_provider.dart';
import 'package:court_queue/features/matches/domain/live_matches_provider.dart';
import 'package:court_queue/features/matches/domain/match_cancellation.dart';
import 'package:court_queue/features/matches/domain/match_completion.dart';
import 'package:court_queue/features/matches/domain/match_start.dart';
import 'package:court_queue/features/matches/presentation/live_matches_screen.dart';
import 'package:court_queue/features/queue/domain/waiting_queue_provider.dart';
import 'package:court_queue/features/sessions/domain/session_providers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _start = DateTime.utc(2026, 12, 4);

class _GatedPauseRepository extends SessionRepository {
  _GatedPauseRepository(super.database);

  final entered = Completer<void>();
  final release = Completer<void>();
  int calls = 0;

  @override
  Future<void> pauseMatch({
    required String cmdId,
    required String sessionId,
    required String matchId,
    required DateTime now,
  }) async {
    calls++;
    if (!entered.isCompleted) entered.complete();
    await release.future;
    await super.pauseMatch(
      cmdId: cmdId,
      sessionId: sessionId,
      matchId: matchId,
      now: now,
    );
  }
}

class _GatedStartRepository extends SessionRepository {
  _GatedStartRepository(super.database);

  final entered = Completer<void>();
  final release = Completer<void>();
  int calls = 0;

  @override
  Future<void> startMatch({
    required String cmdId,
    required String sessionId,
    required String matchId,
    required DateTime now,
  }) async {
    calls++;
    if (!entered.isCompleted) entered.complete();
    await release.future;
    await super.startMatch(
      cmdId: cmdId,
      sessionId: sessionId,
      matchId: matchId,
      now: now,
    );
  }
}

class _GatedCompletionRepository extends SessionRepository {
  _GatedCompletionRepository(super.database);

  final release = Completer<void>();
  int calls = 0;

  @override
  Future<void> completeMatch({
    required String cmdId,
    required String sessionId,
    required String matchId,
    required DateTime now,
  }) async {
    calls++;
    await release.future;
    await super.completeMatch(
      cmdId: cmdId,
      sessionId: sessionId,
      matchId: matchId,
      now: now,
    );
  }
}

Future<void> _seed(CourtQueueDatabase db) async {
  await SessionRepository(db).createSession(
    cmdId: 'create',
    sessionId: 'session',
    now: _start,
    details: SessionDetails(
      name: 'Doubles',
      status: SessionStatus.active,
      plannedStartAt: _start,
      plannedEndAt: _start.add(const Duration(hours: 2)),
      defaultMatchDurationMinutes: 15,
    ),
  );
  for (final number in [1, 2]) {
    final courtId = 'court-$number';
    final matchId = 'match-$number';
    final start = _start.add(Duration(seconds: number == 1 ? 0 : 10));
    await db
        .into(db.courts)
        .insert(
          CourtsCompanion.insert(
            id: courtId,
            sessionId: 'session',
            number: number,
          ),
        );
    await db
        .into(db.matches)
        .insert(
          MatchesCompanion.insert(
            id: matchId,
            sessionId: 'session',
            courtId: Value(courtId),
            status: MatchStatus.inProgress,
            origin: MatchOrigin.confirmed,
            expectedDurationSec: 60,
            actualStartAt: Value(start.millisecondsSinceEpoch),
            pausedTotalMs: const Value(5000),
            pausedAt: Value(
              number == 1
                  ? null
                  : start
                        .add(const Duration(seconds: 35))
                        .millisecondsSinceEpoch,
            ),
          ),
        );
    for (final (index, name) in ['Alex', 'Sam', 'Jo', 'Lee'].indexed) {
      final id = '$number-$index';
      await db
          .into(db.players)
          .insert(PlayersCompanion.insert(id: id, name: name, skillLevel: 2));
      await db
          .into(db.playerSessions)
          .insert(
            PlayerSessionsCompanion.insert(
              id: id,
              sessionId: 'session',
              playerId: id,
              status: AttendanceStatus.playing,
            ),
          );
      await db
          .into(db.matchPlayers)
          .insert(
            MatchPlayersCompanion.insert(
              matchId: matchId,
              playerSessionId: id,
              team: index < 2 ? MatchTeam.a : MatchTeam.b,
              isLocked: const Value(true),
            ),
          );
    }
  }
  await db
      .into(db.matches)
      .insert(
        MatchesCompanion.insert(
          id: 'up-next',
          sessionId: 'session',
          status: MatchStatus.confirmed,
          origin: MatchOrigin.confirmed,
          expectedDurationSec: 60,
        ),
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('reviews, confirms and separately starts a refilled court', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final db = CourtQueueDatabase(NativeDatabase.memory());
      final now = _start.add(const Duration(minutes: 1));
      final repository = SessionRepository(db);
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWith((ref) => db),
          liveMatchClockProvider.overrideWithValue(() => now),
        ],
      );
      try {
        await _seed(db);
        final config = await db.select(db.schedulingConfigs).getSingle();
        final json = jsonDecode(config.configJson) as Map<String, dynamic>;
        final matrix = json['matrix'] as Map<String, dynamic>;
        final rule = (matrix['rules'] as List<dynamic>)
            .cast<Map<String, dynamic>>()
            .singleWhere(
              (rule) => rule['teamA'] == '2-2' && rule['teamB'] == '2-2',
            );
        rule['verdict'] = 'needsApproval';
        json['allowNeedsApproval'] = true;
        await db
            .update(db.schedulingConfigs)
            .write(
              SchedulingConfigsCompanion(configJson: Value(jsonEncode(json))),
            );
        await repository.completeMatch(
          cmdId: 'complete-first',
          sessionId: 'session',
          matchId: 'match-1',
          now: now,
        );
        await repository.refillFreedCourt(
          sessionId: 'session',
          completionCmdId: 'complete-first',
          now: now,
        );
        final suggestion =
            await (db.select(db.matches)..where(
                  (row) => row.status.equalsValue(MatchStatus.suggested),
                ))
                .getSingle();
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: LiveMatchesScreen(sessionId: 'session'),
            ),
          ),
        );
        final row = find.byKey(ValueKey(suggestion.id));
        Finder action(String label) =>
            find.descendant(of: row, matching: find.text(label));
        Future<void> waitFor(Finder finder) async {
          for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
            await Future<void>.delayed(const Duration(milliseconds: 10));
            await tester.pump();
          }
          expect(finder, findsOneWidget);
        }

        Future<void> review() async {
          await waitFor(action('Review suggestion'));
          await tester.tap(action('Review suggestion'));
          await tester.pumpAndSettle();
          expect(find.text('Approve this lineup?'), findsOneWidget);
        }

        Future<MatchRow> persisted() => (db.select(
          db.matches,
        )..where((row) => row.id.equals(suggestion.id))).getSingle();

        await review();
        expect(action('Court 1'), findsOneWidget);
        expect(tester.widget(row), isA<ListTile>());
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(
          find.widgetWithText(FilledButton, 'Approve and confirm'),
          findsOneWidget,
        );
        expect(action('Start match'), findsNothing);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(await persisted(), suggestion);

        await db.customStatement("""
          CREATE TRIGGER reject_confirmation BEFORE INSERT ON session_events
          WHEN NEW.kind = 'confirmSuggestion'
          BEGIN SELECT RAISE(ABORT, 'test write failure'); END
        """);
        await review();
        await tester.tap(find.text('Approve and confirm'));
        await tester.pumpAndSettle();
        await waitFor(
          find.text(
            'Could not confirm suggestion. Review the lineup and try again.',
          ),
        );
        expect(await persisted(), suggestion);
        expect(action('Start match'), findsNothing);

        await db.customStatement('DROP TRIGGER reject_confirmation');
        await review();
        await tester.tap(find.text('Approve and confirm'));
        await tester.pumpAndSettle();
        await waitFor(action('Start match'));
        final confirmed = await persisted();
        expect(confirmed.status, MatchStatus.confirmed);
        expect(confirmed.actualStartAt, isNull);

        await tester.tap(action('Start match'));
        await tester.pumpAndSettle();
        await waitFor(action('Playing'));
        expect((await persisted()).status, MatchStatus.inProgress);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await db.close();
      }
    });
  });

  for (final (id, status, label) in [
    ('match-1', MatchStatus.inProgress, 'Playing'),
    ('match-2', MatchStatus.inProgress, 'Paused'),
    ('up-next', MatchStatus.confirmed, 'Confirmed'),
  ]) {
    testWidgets('cancels a $label match after dismissal and write retry', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final db = CourtQueueDatabase(NativeDatabase.memory());
        final now = _start.add(const Duration(seconds: 50));
        final container = ProviderContainer(
          overrides: [
            databaseProvider.overrideWith((ref) => db),
            liveMatchClockProvider.overrideWithValue(now.toLocal),
          ],
        );
        try {
          await _seed(db);
          await (db.update(db.matches)
                ..where((row) => row.id.equals('up-next')))
              .write(const MatchesCompanion(origin: Value(MatchOrigin.manual)));
          await db.customStatement('''
            CREATE TRIGGER reject_cancellation BEFORE INSERT ON session_events
            WHEN NEW.kind = 'cancelMatch'
            BEGIN SELECT RAISE(ABORT, 'test write failure'); END
          ''');
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: const MaterialApp(
                home: LiveMatchesScreen(sessionId: 'session'),
              ),
            ),
          );
          await container.read(sessionStateProvider('session').future);
          await tester.pumpAndSettle();
          final queueProvider = waitingQueueProvider('session');
          final queueSubscription = container.listen(queueProvider, (_, _) {});
          addTearDown(queueSubscription.close);
          expect(container.read(queueProvider).requireValue, isEmpty);

          final row = find.byKey(ValueKey(id));
          Finder within(String text) =>
              find.descendant(of: row, matching: find.text(text));
          Future<MatchRow> persisted() => (db.select(
            db.matches,
          )..where((row) => row.id.equals(id))).getSingle();
          Future<void> openConfirmation(String action) async {
            await tester.ensureVisible(within(action));
            await tester.tap(within(action));
            await tester.pumpAndSettle();
            expect(find.text('Cancel this match?'), findsOneWidget);
          }

          Future<void> confirm(MatchCancellationStatus? expected) async {
            final finished = Completer<void>();
            final listener = container.listen(matchCancellationProvider, (
              before,
              after,
            ) {
              if (before?[id] == MatchCancellationStatus.pending &&
                  after[id] == expected) {
                finished.complete();
              }
            });
            try {
              await tester.tap(find.text('Confirm cancellation'));
              await finished.future.timeout(const Duration(seconds: 5));
              await tester.pumpAndSettle();
            } finally {
              listener.close();
            }
          }

          final original = await persisted();
          final assignments = await db.select(db.matchPlayers).get();
          final players = await db.select(db.playerSessions).get();
          expect(original.status, status);
          expect(within(label), findsOneWidget);
          await openConfirmation('Cancel match');
          await tester.tap(find.text('Keep match'));
          await tester.pumpAndSettle();
          expect(await persisted(), original);
          expect(await db.select(db.sessionEvents).get(), hasLength(1));

          await openConfirmation('Cancel match');
          await confirm(MatchCancellationStatus.failed);
          expect(within('Could not cancel match.'), findsOneWidget);
          expect(within(label), findsOneWidget);
          expect(await persisted(), original);
          expect(await db.select(db.matchPlayers).get(), assignments);
          expect(await db.select(db.playerSessions).get(), players);
          expect(container.read(queueProvider).requireValue, isEmpty);
          expect(await db.select(db.sessionEvents).get(), hasLength(1));

          await db.customStatement('DROP TRIGGER reject_cancellation');
          await openConfirmation('Retry cancellation');
          await confirm(null);
          expect(row, findsNothing);
          final cancelled = await persisted();
          expect(cancelled.status, MatchStatus.cancelled);
          final snapshot = container
              .read(sessionStateProvider('session'))
              .requireValue!;
          expect(
            snapshot.matches.singleWhere((match) => match.id == id).status,
            MatchStatus.cancelled,
          );
          final queue = container.read(queueProvider).requireValue!;
          expect(
            queue.map((player) => player.id),
            status == MatchStatus.inProgress
                ? assignments
                      .where((assignment) => assignment.matchId == id)
                      .map((assignment) => assignment.playerSessionId)
                : isEmpty,
          );
          for (final player in queue) {
            expect(player.attendance, AttendanceStatus.waiting.name);
            expect(player.waitingSince, now);
          }
          expect(
            cancelled.actualEndAt,
            status == MatchStatus.inProgress
                ? now.millisecondsSinceEpoch
                : null,
          );
          final updatedAssignments = await db.select(db.matchPlayers).get();
          expect(
            updatedAssignments.where((assignment) => assignment.isLocked),
            assignments.where((assignment) => assignment.matchId != id),
          );
          expect(await db.select(db.playerGameHistory).get(), isEmpty);
          final events = await db.select(db.sessionEvents).get();
          expect(events.map((event) => event.kind), [
            SessionCommandKind.createSession,
            SessionCommandKind.cancelMatch,
          ]);
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
          await db.close();
        }
      });
    });
  }

  for (final failure in ['none', 'write', 'occupied court']) {
    testWidgets('starts a confirmed match with initial failure: $failure', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final db = CourtQueueDatabase(NativeDatabase.memory());
        final repository = _GatedStartRepository(db);
        final commandTime = _start.add(const Duration(minutes: 2));
        var now = commandTime;
        final container = ProviderContainer(
          overrides: [
            sessionRepositoryProvider.overrideWith((ref) => repository),
            liveMatchClockProvider.overrideWithValue(() => now.toLocal()),
          ],
        );
        try {
          await _seed(db);
          final occupied = failure == 'occupied court';
          Future<void> freeCourt() => repository.completeMatch(
            cmdId: 'free-court',
            sessionId: 'session',
            matchId: 'match-1',
            now: commandTime,
          );
          final court = occupied ? 'court-1' : 'court-3';
          if (!occupied) {
            await repository.addCourt(
              cmdId: 'add-court',
              sessionId: 'session',
              courtId: court,
              number: 3,
              now: commandTime,
            );
          }
          const names = ['Ari', 'Bo', 'Cam', 'Dev', 'Eli'];
          await db.batch((batch) {
            for (final name in names) {
              batch.insert(
                db.players,
                PlayersCompanion.insert(id: name, name: name, skillLevel: 2),
              );
              batch.insert(
                db.playerSessions,
                PlayerSessionsCompanion.insert(
                  id: name,
                  playerId: name,
                  sessionId: 'session',
                  status: AttendanceStatus.waiting,
                ),
              );
            }
          });
          await repository.confirmManualMatch(
            cmdId: 'confirm',
            sessionId: 'session',
            matchId: 'to-start',
            courtId: court,
            teamA: names.sublist(0, 2),
            teamB: names.sublist(2, 4),
            now: commandTime,
          );
          if (failure == 'write') {
            await db.customStatement("""
              CREATE TRIGGER reject_start BEFORE INSERT ON session_events
              WHEN NEW.kind = 'startMatch'
              BEGIN SELECT RAISE(ABORT, 'test write failure'); END
            """);
          }
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: const MaterialApp(
                home: LiveMatchesScreen(sessionId: 'session'),
              ),
            ),
          );
          await container.read(sessionStateProvider('session').future);
          await tester.pumpAndSettle();
          final queue = container.listen(
            waitingQueueProvider('session'),
            (_, _) {},
          );
          List<String> waiting() =>
              queue.read().requireValue!.map((player) => player.name).toList();
          final row = find.byKey(const ValueKey('to-start'));
          Finder within(String text) =>
              find.descendant(of: row, matching: find.text(text));
          Future<MatchRow> persisted() => (db.select(
            db.matches,
          )..where((row) => row.id.equals('to-start'))).getSingle();
          Future<void> awaitText(String label) async {
            final deadline = DateTime.now().add(const Duration(seconds: 5));
            do {
              await tester.pumpAndSettle();
              if (within(label).evaluate().isNotEmpty) return;
              await Future<void>.delayed(const Duration(milliseconds: 10));
            } while (DateTime.now().isBefore(deadline));
            expect(within(label), findsOneWidget);
          }

          expect(waiting(), names);
          await tester.ensureVisible(within('Start match'));
          await tester.tap(within('Start match'));
          await repository.entered.future.timeout(const Duration(seconds: 5));
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<TextButton>(
                  find.ancestor(
                    of: within('Starting…'),
                    matching: find.byType(TextButton),
                  ),
                )
                .onPressed,
            isNull,
          );
          await container
              .read(matchStartProvider.notifier)
              .start('session', 'to-start');
          expect(repository.calls, 1);
          expect(within('Confirmed'), findsOneWidget);
          expect((await persisted()).actualStartAt, isNull);
          expect(waiting(), names);
          repository.release.complete();

          if (failure != 'none') {
            await awaitText('Retry start');
            expect(within('Could not start match.'), findsOneWidget);
            expect(within('Confirmed'), findsOneWidget);
            expect((await persisted()).actualStartAt, isNull);
            expect(waiting(), names);
            if (occupied) {
              await freeCourt();
            } else {
              await db.customStatement('DROP TRIGGER reject_start');
            }
            now = now.add(const Duration(seconds: 20));
            await tester.tap(within('Retry start'));
          }

          await awaitText('00:00 elapsed');
          expect(within('Confirmed'), findsNothing);
          expect(within('Ari & Bo vs Cam & Dev'), findsOneWidget);
          expect(within(occupied ? 'Court 1' : 'Court 3'), findsOneWidget);
          expect(waiting().where(names.take(4).contains), isEmpty);
          expect(waiting(), contains('Eli'));
          final match = await persisted();
          expect(match.status, MatchStatus.inProgress);
          expect(match.courtId, court);
          expect(match.actualStartAt, now.millisecondsSinceEpoch);
          // Move the clock farther than one sampling tick. The timer must use
          // the committed timestamp even when the clock jumps after start.
          now = now.add(const Duration(seconds: 17));
          await awaitText('00:17 elapsed');
          final events = await db.select(db.sessionEvents).get();
          expect(
            events.where(
              (event) => event.kind == SessionCommandKind.startMatch,
            ),
            hasLength(1),
          );
          expect(repository.calls, failure == 'none' ? 1 : 2);
        } finally {
          if (!repository.release.isCompleted) repository.release.complete();
          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
          await db.close();
        }
      });
    });
  }

  testWidgets('pending completion blocks only the selected match', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final database = CourtQueueDatabase(NativeDatabase.memory());
      final repository = _GatedCompletionRepository(database);
      final container = ProviderContainer(
        overrides: [
          sessionRepositoryProvider.overrideWith((ref) => repository),
          liveMatchClockProvider.overrideWithValue(
            () => _start.add(const Duration(seconds: 80)),
          ),
        ],
      );
      final finished = Completer<void>();
      container.listen(matchCompletionProvider, (previous, next) {
        if (previous!.contains('match-1') && next.isEmpty) finished.complete();
      });
      try {
        await _seed(database);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: LiveMatchesScreen(sessionId: 'session'),
            ),
          ),
        );
        await container.read(sessionStateProvider('session').future);
        await tester.pumpAndSettle();

        Finder actionFor(String matchId, [String label = 'Complete match']) =>
            find.descendant(
              of: find.byKey(ValueKey(matchId)),
              matching: find.widgetWithText(TextButton, label),
            );

        final firstAction = actionFor('match-1');
        await tester.tap(firstAction);
        await tester.pumpAndSettle();
        expect(repository.calls, 0);
        await tester.tap(find.text('Complete'));
        await tester.pumpAndSettle();
        expect(repository.calls, 1);
        expect(
          tester
              .widget<TextButton>(actionFor('match-1', 'Completing…'))
              .onPressed,
          isNull,
        );
        expect(
          tester
              .widget<TextButton>(
                find.widgetWithText(TextButton, 'Pause match'),
              )
              .onPressed,
          isNull,
        );
        await container
            .read(matchPauseProvider.notifier)
            .setPaused('session', 'match-1', pause: true);
        expect(
          tester
              .widget<TextButton>(actionFor('match-1', 'Cancel match'))
              .onPressed,
          isNull,
        );
        expect(
          tester
              .widget<TextButton>(actionFor('match-2', 'Cancel match'))
              .onPressed,
          isNotNull,
        );
        await container
            .read(matchCancellationProvider.notifier)
            .cancel('session', 'match-1');
        expect(container.read(matchCancellationProvider), isEmpty);
        expect(
          tester.widget<TextButton>(actionFor('match-2')).onPressed,
          isNotNull,
        );
        expect(
          container.read(waitingQueueProvider('session')).requireValue,
          isEmpty,
        );

        final duplicate = container
            .read(matchCompletionProvider.notifier)
            .complete('session', 'match-1');
        expect(repository.calls, 1);
        repository.release.complete();
        await duplicate.timeout(const Duration(seconds: 5));
        await finished.future.timeout(const Duration(seconds: 5));
        expect(repository.calls, 1);
      } finally {
        if (!repository.release.isCompleted) repository.release.complete();
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await database.close();
      }
    });
  });

  testWidgets('pause and resume use committed state and allow retry', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final db = CourtQueueDatabase(NativeDatabase.memory());
      final repository = _GatedPauseRepository(db);
      var now = _start.add(const Duration(seconds: 50));
      final container = ProviderContainer(
        overrides: [
          sessionRepositoryProvider.overrideWith((ref) => repository),
          liveMatchClockProvider.overrideWithValue(() => now.toLocal()),
        ],
      );
      try {
        await _seed(db);
        await db.customStatement('''
          CREATE TRIGGER reject_pause BEFORE INSERT ON session_events
          WHEN NEW.kind = 'pauseMatch'
          BEGIN SELECT RAISE(ABORT, 'test write failure'); END
        ''');
        final assignments = await db.select(db.matchPlayers).get();
        final players = await db.select(db.playerSessions).get();
        Future<MatchRow> persisted(String id) => (db.select(
          db.matches,
        )..where((row) => row.id.equals(id))).getSingle();
        final otherCourt = await persisted('match-2');
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: LiveMatchesScreen(sessionId: 'session'),
            ),
          ),
        );
        await container.read(sessionStateProvider('session').future);
        await tester.pumpAndSettle();

        const firstId = 'match-1';
        final firstCourt = find.byKey(const ValueKey(firstId));
        Finder onCourt(String label, {String id = firstId}) => find.descendant(
          of: find.byKey(ValueKey(id)),
          matching: find.text(label),
        );
        Finder button(String label, {String id = firstId}) => find.ancestor(
          of: onCourt(label, id: id),
          matching: find.byType(TextButton),
        );
        Future<void> awaitText(String label) async {
          final deadline = DateTime.now().add(const Duration(seconds: 5));
          while (onCourt(label).evaluate().isEmpty &&
              DateTime.now().isBefore(deadline)) {
            await Future<void>.delayed(const Duration(milliseconds: 10));
            await tester.pump(const Duration(seconds: 1));
          }
          expect(onCourt(label), findsOneWidget);
        }

        await tester.tap(onCourt('Pause match'));
        await repository.entered.future.timeout(const Duration(seconds: 5));
        await tester.pump();
        expect(onCourt('Playing'), findsOneWidget);
        expect(
          tester.widget<TextButton>(button('Pause match')).onPressed,
          isNull,
        );
        expect(
          tester.widget<TextButton>(button('Complete match')).onPressed,
          isNull,
        );
        expect(
          tester
              .widget<TextButton>(button('Resume match', id: 'match-2'))
              .onPressed,
          isNotNull,
        );
        final pause = container.read(matchPauseProvider.notifier);
        await pause.setPaused('session', firstId, pause: true);
        await pause.setPaused('session', firstId, pause: false);
        await container
            .read(matchCompletionProvider.notifier)
            .complete('session', firstId);
        expect(repository.calls, 1);
        repository.release.complete();
        await awaitText('Could not pause match. Try again.');
        expect(onCourt('Playing'), findsOneWidget);
        expect((await persisted(firstId)).pausedAt, isNull);
        expect(await db.select(db.playerGameHistory).get(), isEmpty);

        await db.customStatement('DROP TRIGGER reject_pause');
        await tester.tap(onCourt('Pause match'));
        await awaitText('Paused');
        expect(onCourt('Could not pause match. Try again.'), findsNothing);
        expect((await persisted(firstId)).pausedAt, now.millisecondsSinceEpoch);
        now = now.add(const Duration(seconds: 20));
        await tester.pump(const Duration(seconds: 1));
        expect(onCourt('00:45 elapsed'), findsOneWidget);
        expect(await persisted('match-2'), otherCourt);
        expect(await db.select(db.matchPlayers).get(), assignments);
        expect(await db.select(db.playerSessions).get(), players);

        final pausedMatch = await persisted(firstId);
        await db.customStatement('''
          CREATE TRIGGER reject_resume BEFORE INSERT ON session_events
          WHEN NEW.kind = 'resumeMatch'
          BEGIN SELECT RAISE(ABORT, 'test write failure'); END
        ''');
        await tester.tap(onCourt('Resume match'));
        await awaitText('Could not resume match. Try again.');
        expect(onCourt('Paused'), findsOneWidget);
        expect(onCourt('00:45 elapsed'), findsOneWidget);
        expect(await persisted(firstId), pausedMatch);
        expect(
          tester.widget<TextButton>(button('Resume match')).onPressed,
          isNotNull,
        );
        expect(
          tester.widget<TextButton>(button('Complete match')).onPressed,
          isNotNull,
        );

        await db.customStatement('DROP TRIGGER reject_resume');
        now = now.add(const Duration(seconds: 5));
        await tester.tap(onCourt('Resume match'));
        await awaitText('Playing');
        expect(onCourt('Could not resume match. Try again.'), findsNothing);
        expect(onCourt('00:45 elapsed'), findsOneWidget);
        expect((await persisted(firstId)).pausedTotalMs, 30000);
        now = now.add(const Duration(seconds: 5));
        await awaitText('00:50 elapsed');
        expect(await persisted('match-2'), otherCourt);
        expect(await db.select(db.matchPlayers).get(), assignments);
        expect(await db.select(db.playerSessions).get(), players);

        await tester.tap(onCourt('Pause match'));
        await awaitText('Paused');
        now = now.add(const Duration(minutes: 2));
        await tester.pump(const Duration(seconds: 1));
        expect(onCourt('00:50 elapsed'), findsOneWidget);
        await (db.update(
          db.playerSessions,
        )..where((row) => row.id.equals('1-0'))).write(
          const PlayerSessionsCompanion(
            status: Value(AttendanceStatus.departed),
          ),
        );
        await tester.tap(onCourt('Complete match'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Complete'));
        for (var i = 0; i < 100 && firstCourt.evaluate().isNotEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          await tester.pump();
        }
        expect(firstCourt, findsNothing);
        final reason = find.textContaining('Court 1: Only 3 available');
        for (var i = 0; i < 100 && reason.evaluate().isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          await tester.pump();
        }
        expect(find.byType(SnackBar), findsOneWidget);
        expect(reason, findsOneWidget);
        final completed = await persisted(firstId);
        expect(completed.status, MatchStatus.completed);
        expect(completed.actualEndAt, now.millisecondsSinceEpoch);
        expect(completed.playedDurationMs, 50000);
        expect(await db.select(db.playerGameHistory).get(), hasLength(4));
        expect(await persisted('match-2'), otherCourt);
      } finally {
        if (!repository.release.isCompleted) repository.release.complete();
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await db.close();
      }
    });
  });

  testWidgets('cancel, failed write and retry of an overtime match', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final database = CourtQueueDatabase(NativeDatabase.memory());
      final now = _start.add(const Duration(seconds: 80));
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWith((ref) => database),
          liveMatchClockProvider.overrideWithValue(now.toLocal),
        ],
      );
      try {
        await _seed(database);
        await database.customStatement('''
          CREATE TRIGGER reject_completion BEFORE INSERT ON session_events
          WHEN NEW.kind = 'completeMatch'
          BEGIN SELECT RAISE(ABORT, 'test write failure'); END
        ''');
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: LiveMatchesScreen(sessionId: 'session'),
            ),
          ),
        );
        final snapshot = sessionStateProvider('session');
        await container.read(snapshot.future);
        await tester.pumpAndSettle();

        final firstCourt = find.byKey(const ValueKey('match-1'));
        final completeMatch = find.descendant(
          of: firstCourt,
          matching: find.text('Complete match'),
        );
        Future<void> openConfirmation() async {
          await tester.tap(completeMatch);
          await tester.pumpAndSettle();
          expect(find.text('Complete this match?'), findsOneWidget);
        }

        final queue = container.listen(
          waitingQueueProvider('session'),
          (_, _) {},
        );
        Future<MatchRow> firstMatch() => (database.select(
          database.matches,
        )..where((row) => row.id.equals('match-1'))).getSingle();

        Future<void> expectUnchanged() async {
          final match = await firstMatch();
          expect(match.status, MatchStatus.inProgress);
          expect(match.actualEndAt, isNull);
          final assignments = await (database.select(
            database.matchPlayers,
          )..where((row) => row.matchId.equals('match-1'))).get();
          expect(
            assignments.map((assignment) => assignment.isLocked),
            everyElement(isTrue),
          );
          expect(assignments, hasLength(4));
          expect(
            await database.select(database.sessionEvents).get(),
            hasLength(1),
          );
          expect(
            await database.select(database.playerGameHistory).get(),
            isEmpty,
          );
        }

        expect(queue.read().requireValue, isEmpty);
        expect(find.text('Overtime'), findsOneWidget);
        await openConfirmation();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(firstCourt, findsOneWidget);
        await expectUnchanged();

        Future<void> confirm() async {
          final finished = Completer<void>();
          final listener = container.listen(matchCompletionProvider, (
            before,
            after,
          ) {
            if (before!.contains('match-1') && after.isEmpty)
              finished.complete();
          });
          try {
            await tester.tap(find.text('Complete'));
            await finished.future.timeout(const Duration(seconds: 5));
            await tester.pumpAndSettle();
          } finally {
            listener.close();
          }
        }

        await openConfirmation();
        await confirm();
        expect(
          find.text('Could not complete match. Try again.'),
          findsOneWidget,
        );
        expect(firstCourt, findsOneWidget);
        expect(queue.read().requireValue, isEmpty);
        await expectUnchanged();
        tester
            .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
            .removeCurrentSnackBar();

        await database.customStatement('DROP TRIGGER reject_completion');
        await database.customStatement("""
          CREATE TRIGGER reject_refill BEFORE INSERT ON session_events
          WHEN NEW.kind = 'applySuggestions'
          BEGIN
            SELECT RAISE(ABORT, 'Refill failed');
          END
        """);
        final released = Completer<void>();
        final queueUpdate = container.listen(waitingQueueProvider('session'), (
          _,
          next,
        ) {
          if (next.value?.length == 4 && !released.isCompleted)
            released.complete();
        });
        final duplicate = container.listen(matchCompletionProvider, (
          before,
          after,
        ) {
          if (before!.isEmpty && after.contains('match-1')) {
            unawaited(
              container
                  .read(matchCompletionProvider.notifier)
                  .complete('session', 'match-1'),
            );
          }
        });
        await openConfirmation();
        await confirm();
        await released.future.timeout(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(
          find.text('Match completed. Could not refill the court.'),
          findsOneWidget,
        );
        expect(firstCourt, findsNothing);
        expect(find.text('Court 2'), findsOneWidget);
        expect(queue.read().requireValue!.map((player) => player.name), [
          'Alex',
          'Sam',
          'Jo',
          'Lee',
        ]);
        expect(
          await database.select(database.playerGameHistory).get(),
          hasLength(4),
        );
        final match = await firstMatch();
        expect(match.status, MatchStatus.completed);
        expect(match.actualEndAt, now.millisecondsSinceEpoch);
        final events = await database.select(database.sessionEvents).get();
        expect(
          events.where(
            (event) => event.kind == SessionCommandKind.completeMatch,
          ),
          hasLength(1),
        );
        duplicate.close();
        queueUpdate.close();
        queue.close();
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await database.close();
      }
    });
  });

  test('elapsed, pause and overtime recover from the SQLite file', () async {
    final directory = await Directory.systemTemp.createTemp('live-matches-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/session.sqlite');
    final seedDatabase = CourtQueueDatabase(NativeDatabase(file));
    try {
      await _seed(seedDatabase);
    } finally {
      await seedDatabase.close();
    }

    for (final millis in [4999, 64999, 65000, 125000]) {
      final database = CourtQueueDatabase(NativeDatabase(file));
      var now = _start.add(Duration(milliseconds: millis));
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWith((ref) => database),
          liveMatchClockProvider.overrideWithValue(() => now),
        ],
      );
      try {
        final provider = liveMatchesProvider('session');
        final overtime = Completer<void>();
        final listener = container.listen(provider, (_, next) {
          if (next.value?.firstOrNull?.isOvertime == true &&
              !overtime.isCompleted) {
            overtime.complete();
          }
        });
        await container.read(sessionStateProvider('session').future);
        final rows = listener.read().requireValue!;
        expect(rows.map((row) => row.courtNumber), [1, 2]);
        expect(rows.first.teamA, 'Alex & Sam');
        expect(rows.first.teamB, 'Jo & Lee');
        expect(
          rows.first.elapsed,
          Duration(milliseconds: millis < 5000 ? 0 : millis - 5000),
        );
        expect(rows.first.isPaused, isFalse);
        expect(rows.first.isOvertime, millis >= 65000);
        expect(rows.last.elapsed, const Duration(seconds: 30));
        expect(rows.last.isPaused, isTrue);
        expect(rows.last.isOvertime, isFalse);
        if (millis == 64999) {
          final changesBefore = await database
              .customSelect('SELECT total_changes() AS count')
              .getSingle();
          now = _start.add(const Duration(seconds: 65));
          await overtime.future.timeout(const Duration(seconds: 5));
          final changesAfter = await database
              .customSelect('SELECT total_changes() AS count')
              .getSingle();
          expect(
            changesAfter.read<int>('count'),
            changesBefore.read<int>('count'),
          );
        }
        expect(
          (await database.select(database.matches).get())
              .where((match) => match.status == MatchStatus.inProgress)
              .length,
          2,
        );
      } finally {
        container.dispose();
        await database.close();
      }
    }
  });

  testWidgets('samples only when the live route and app are visible', (
    tester,
  ) async {
    final state = await tester.runAsync(() async {
      final database = CourtQueueDatabase(NativeDatabase.memory());
      try {
        await _seed(database);
        return await SessionRepository(database)
            .watchSessionState('session')
            .first;
      } finally {
        await database.close();
      }
    });
    var now = _start.add(const Duration(seconds: 64));
    var clockReads = 0;
    final navigatorKey = GlobalKey<NavigatorState>();
    final setLifecycle = tester.binding.handleAppLifecycleStateChanged;
    void backgroundApp() {
      setLifecycle(AppLifecycleState.inactive);
      setLifecycle(AppLifecycleState.hidden);
      setLifecycle(AppLifecycleState.paused);
    }

    void foregroundApp() {
      setLifecycle(AppLifecycleState.hidden);
      setLifecycle(AppLifecycleState.inactive);
      setLifecycle(AppLifecycleState.resumed);
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionStateProvider('session')
              .overrideWith((ref) => Stream.value(state)),
          liveMatchClockProvider.overrideWithValue(() {
            clockReads++;
            return now;
          }),
        ],
        child: MaterialApp(
          navigatorKey: navigatorKey,
          home: const Scaffold(body: Text('Session detail')),
        ),
      ),
    );
    expect(clockReads, 0);
    unawaited(
      navigatorKey.currentState!.push<void>(
        MaterialPageRoute(
          builder: (_) => const LiveMatchesScreen(sessionId: 'session'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Court 1'), findsOneWidget);
    expect(find.text('Court 2'), findsOneWidget);
    expect(find.text('Alex & Sam vs Jo & Lee'), findsNWidgets(2));
    expect(find.text('00:59 elapsed'), findsOneWidget);
    expect(find.text('00:30 elapsed'), findsOneWidget);
    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('Overtime'), findsNothing);

    now = _start.add(const Duration(seconds: 72));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('01:07 elapsed'), findsOneWidget);
    expect(find.text('Overtime'), findsOneWidget);
    expect(find.text('00:30 elapsed'), findsOneWidget);
    expect(find.text('Paused'), findsOneWidget);

    backgroundApp();
    final readsWhilePaused = clockReads;
    now = _start.add(const Duration(seconds: 80));
    await tester.pump(const Duration(seconds: 3));
    expect(clockReads, readsWhilePaused);

    foregroundApp();
    await tester.pump();
    expect(clockReads, greaterThan(readsWhilePaused));
    expect(find.text('01:15 elapsed'), findsOneWidget);
    expect(find.text('00:30 elapsed'), findsOneWidget);

    unawaited(
      navigatorKey.currentState!.push<void>(
        MaterialPageRoute(
          builder: (_) => const Scaffold(body: Text('Covering page')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Covering page'), findsOneWidget);
    final readsWhileCovered = clockReads;
    now = _start.add(const Duration(seconds: 87));
    backgroundApp();
    foregroundApp();
    await tester.pump(const Duration(seconds: 3));
    expect(clockReads, readsWhileCovered);
    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.text('01:22 elapsed'), findsOneWidget);
    expect(find.text('00:30 elapsed'), findsOneWidget);

    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.text('Session detail'), findsOneWidget);
    final readsAfterPop = clockReads;
    await tester.pump(const Duration(seconds: 3));
    expect(clockReads, readsAfterPop);
  });

  for (final (state, message) in [
    (const SessionState(players: [], courts: []), 'No live matches.'),
    (null, 'Session not found.'),
  ]) {
    testWidgets('displays "$message" for the session snapshot', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionStateProvider('session')
                .overrideWith((ref) => Stream.value(state)),
            liveMatchClockProvider.overrideWithValue(
              () => throw StateError('A clock sample requires an active match'),
            ),
          ],
          child: const MaterialApp(
            home: LiveMatchesScreen(sessionId: 'session'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
    });
  }
}
