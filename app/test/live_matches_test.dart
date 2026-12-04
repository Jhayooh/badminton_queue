import 'dart:async';
import 'dart:io';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/data/database_provider.dart';
import 'package:court_queue/features/matches/domain/live_matches_provider.dart';
import 'package:court_queue/features/matches/domain/match_completion.dart';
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

        Finder actionFor(String matchId) => find.descendant(
          of: find.byKey(ValueKey(matchId)),
          matching: find.byType(TextButton),
        );

        final firstAction = actionFor('match-1');
        await tester.tap(firstAction);
        await tester.pumpAndSettle();
        expect(repository.calls, 0);
        await tester.tap(find.text('Complete'));
        await tester.pumpAndSettle();
        expect(repository.calls, 1);
        expect(tester.widget<TextButton>(firstAction).onPressed, isNull);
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

        await database.customStatement('DROP TRIGGER reject_completion');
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
