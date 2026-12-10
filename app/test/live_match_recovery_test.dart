import 'dart:io';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/data/database_provider.dart';
import 'package:court_queue/features/matches/domain/live_matches_provider.dart';
import 'package:court_queue/features/matches/presentation/live_matches_screen.dart';
import 'package:court_queue/features/sessions/domain/session_providers.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('recovers a paused match and refills only its court', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final directory = await Directory.systemTemp.createTemp(
        'match-recovery-',
      );
      addTearDown(() => directory.delete(recursive: true));
      const sessionId = 'doubles';
      const matchId = 'first-match';
      const otherMatchId = 'other-suggestion';
      final start = DateTime.utc(2026, 12, 4);
      var now = start;

      ProviderContainer openScope() => ProviderContainer(
        overrides: [
          databaseDirectoryProvider.overrideWith((ref) => directory),
          liveMatchClockProvider.overrideWithValue(() => now),
        ],
      );

      Future<void> mount(ProviderContainer scope) => tester.pumpWidget(
        UncontrolledProviderScope(
          container: scope,
          child: const MaterialApp(
            home: LiveMatchesScreen(sessionId: sessionId),
          ),
        ),
      );

      Future<void> close(ProviderContainer scope, CourtQueueDatabase db) async {
        await tester.pumpWidget(const SizedBox.shrink());
        scope.dispose();
        await db.close();
      }

      final matchRow = find.byKey(const ValueKey(matchId));
      Finder inMatch(String label) =>
          find.descendant(of: matchRow, matching: find.text(label));

      Future<void> waitFor(bool Function() ready) async {
        final deadline = Stopwatch()..start();
        while (!ready() && deadline.elapsed < const Duration(seconds: 5)) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          await tester.pump();
        }
        expect(ready(), isTrue);
      }

      Future<void> tapMatch(String label) async {
        final action = find.descendant(
          of: matchRow,
          matching: find.widgetWithText(TextButton, label),
        );
        await waitFor(
          () =>
              action.evaluate().isNotEmpty &&
              tester.widget<TextButton>(action).onPressed != null,
        );
        await tester.ensureVisible(action);
        await tester.tap(action);
      }

      Future<MatchRow> match(CourtQueueDatabase db, String id) => (db.select(
        db.matches,
      )..where((row) => row.id.equals(id))).getSingle();

      Future<List<MatchPlayer>> assignments(CourtQueueDatabase db, String id) =>
          (db.select(
            db.matchPlayers,
          )..where((row) => row.matchId.equals(id))).get();

      final first = openScope();
      final db = await first.read(databaseProvider.future);
      late final List<CourtRow> courts;
      late final MatchRow pausedMatch;
      late final MatchRow otherMatch;
      late final List<MatchPlayer> otherLineup;
      const firstPlayers = ['Alex', 'Bo', 'Cam', 'Dev'];
      const otherPlayers = ['Eli', 'Fran', 'Gray', 'Hal'];
      try {
        await SessionRepository(db).createSession(
          cmdId: 'create',
          sessionId: sessionId,
          now: start,
          details: SessionDetails(
            name: 'Doubles',
            status: SessionStatus.active,
            plannedStartAt: start,
            plannedEndAt: start.add(const Duration(hours: 2)),
            defaultMatchDurationMinutes: 1,
          ),
        );
        final sessions = first.read(sessionCommandsProvider.notifier);
        await sessions.addCourt(sessionId, 1);
        await sessions.addCourt(sessionId, 2);
        courts = await (db.select(
          db.courts,
        )..orderBy([(row) => OrderingTerm.asc(row.number)])).get();
        expect(courts.map((court) => court.number), [1, 2]);

        // Preload two unconfirmed suggestions. All live transitions use the app.
        await db.batch((batch) {
          for (final (id, court, names, slot) in [
            (matchId, courts.first, firstPlayers, 0),
            (otherMatchId, courts.last, otherPlayers, 3),
          ]) {
            batch.insert(
              db.matches,
              MatchesCompanion.insert(
                id: id,
                sessionId: sessionId,
                courtId: Value(court.id),
                status: MatchStatus.suggested,
                origin: MatchOrigin.auto,
                queuePosition: Value(slot),
                expectedDurationSec: 60,
              ),
            );
            for (final (index, name) in names.indexed) {
              batch.insert(
                db.players,
                PlayersCompanion.insert(id: name, name: name, skillLevel: 2),
              );
              batch.insert(
                db.playerSessions,
                PlayerSessionsCompanion.insert(
                  id: name,
                  sessionId: sessionId,
                  playerId: name,
                  status: AttendanceStatus.waiting,
                ),
              );
              batch.insert(
                db.matchPlayers,
                MatchPlayersCompanion.insert(
                  matchId: id,
                  playerSessionId: name,
                  team: index < 2 ? MatchTeam.a : MatchTeam.b,
                ),
              );
            }
          }
        });
        otherMatch = await match(db, otherMatchId);
        otherLineup = await assignments(db, otherMatchId);
        await mount(first);
        await tapMatch('Confirm suggestion');
        await waitFor(() => inMatch('Start match').evaluate().isNotEmpty);
        final confirmed = await match(db, matchId);
        expect(confirmed.status, MatchStatus.confirmed);
        expect(confirmed.actualStartAt, isNull);

        await tapMatch('Start match');
        await waitFor(() => inMatch('Playing').evaluate().isNotEmpty);
        now = start.add(const Duration(seconds: 40));
        await tapMatch('Pause match');
        await waitFor(() => inMatch('Paused').evaluate().isNotEmpty);
        pausedMatch = await match(db, matchId);
        expect(pausedMatch.actualStartAt, start.millisecondsSinceEpoch);
        expect(pausedMatch.pausedAt, now.millisecondsSinceEpoch);
      } finally {
        await close(first, db);
      }

      now = start.add(const Duration(minutes: 10, seconds: 40));
      final reopened = openScope();
      final recoveredDb = await reopened.read(databaseProvider.future);
      try {
        expect(recoveredDb, isNot(same(db)));
        expect(await match(recoveredDb, matchId), pausedMatch);
        expect(
          await recoveredDb.select(recoveredDb.courts).get(),
          unorderedEquals(courts),
        );
        final lineup = await assignments(recoveredDb, matchId);
        expect(
          lineup.map((row) => row.playerSessionId),
          unorderedEquals(firstPlayers),
        );
        expect(lineup.map((row) => row.isLocked), everyElement(isTrue));
        final members = recoveredDb.playerSessions;
        final otherMembers = await (recoveredDb.select(
          members,
        )..where((row) => row.id.isIn(otherPlayers))).get();
        Future<List<PlayerSession>> recoveredPlayers() => (recoveredDb.select(
          members,
        )..where((row) => row.id.isIn(firstPlayers))).get();
        expect(
          (await recoveredPlayers()).map((row) => row.status),
          everyElement(AttendanceStatus.playing),
        );

        await mount(reopened);
        await waitFor(() => inMatch('Paused').evaluate().isNotEmpty);
        expect(inMatch('Court 1'), findsOneWidget);
        expect(inMatch('00:40 elapsed'), findsOneWidget);
        await tapMatch('Resume match');
        await waitFor(() => inMatch('Playing').evaluate().isNotEmpty);
        expect(inMatch('00:40 elapsed'), findsOneWidget);
        final resumed = await match(recoveredDb, matchId);
        expect(resumed.pausedAt, isNull);
        expect(
          resumed.pausedTotalMs,
          const Duration(minutes: 10).inMilliseconds,
        );

        now = now.add(const Duration(seconds: 35));
        await waitFor(() => inMatch('Overtime').evaluate().isNotEmpty);
        expect(inMatch('01:15 elapsed'), findsOneWidget);
        expect(await match(recoveredDb, matchId), resumed);
        expect(
          await recoveredDb.select(recoveredDb.playerGameHistory).get(),
          isEmpty,
        );

        await tapMatch('Complete match');
        await tester.pumpAndSettle();
        expect(find.text('Complete this match?'), findsOneWidget);
        await tester.tap(find.text('Complete'));
        await waitFor(
          () =>
              matchRow.evaluate().isEmpty &&
              find.text('Suggested').evaluate().length == 2,
        );

        final completed = await match(recoveredDb, matchId);
        expect(completed.status, MatchStatus.completed);
        expect(completed.actualEndAt, now.millisecondsSinceEpoch);
        expect(completed.playedDurationMs, 75000);
        expect(
          (await assignments(recoveredDb, matchId)).map((row) => row.isLocked),
          everyElement(isFalse),
        );
        for (final player in await recoveredPlayers()) {
          expect(player.status, AttendanceStatus.waiting);
          expect(player.waitingSince, now.millisecondsSinceEpoch);
        }
        final history = await recoveredDb
            .select(recoveredDb.playerGameHistory)
            .get();
        expect(history.map((row) => row.matchId), everyElement(matchId));
        expect(
          history.map((row) => row.playerSessionId),
          unorderedEquals(firstPlayers),
        );

        final refill =
            await (recoveredDb.select(recoveredDb.matches)..where(
                  (row) =>
                      row.status.equalsValue(MatchStatus.suggested) &
                      row.courtId.equals(courts.first.id),
                ))
                .getSingle();
        final refillLineup = await assignments(recoveredDb, refill.id);
        expect(
          refillLineup.map((row) => row.playerSessionId),
          unorderedEquals(firstPlayers),
        );
        expect(refillLineup.map((row) => row.isLocked), everyElement(isFalse));
        expect(await match(recoveredDb, otherMatchId), otherMatch);
        expect(
          await assignments(recoveredDb, otherMatchId),
          unorderedEquals(otherLineup),
        );
        expect(
          await (recoveredDb.select(
            members,
          )..where((row) => row.id.isIn(otherPlayers))).get(),
          unorderedEquals(otherMembers),
        );
        expect(
          await recoveredDb.select(recoveredDb.courts).get(),
          unorderedEquals(courts),
        );
        final events = await recoveredDb
            .select(recoveredDb.sessionEvents)
            .get();
        expect(
          events.where((row) => row.kind == SessionCommandKind.completeMatch),
          hasLength(1),
        );
        expect(
          events.where(
            (row) => row.kind == SessionCommandKind.applySuggestions,
          ),
          hasLength(1),
        );
      } finally {
        await close(reopened, recoveredDb);
      }
    });
  });
}
