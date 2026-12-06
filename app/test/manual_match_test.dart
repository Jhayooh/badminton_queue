import 'dart:convert';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/data/database_provider.dart';
import 'package:court_queue/features/matches/presentation/live_matches_screen.dart';
import 'package:court_queue/features/matches/presentation/manual_match_screen.dart';
import 'package:court_queue/features/sessions/domain/session_providers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _session = 'session';
const _names = ['Alex', 'Bea', 'Casey', 'Dee', 'Eli', 'Fran'];
const _skills = [1, 2, 2, 2, 3, 4];

class _SkillChangingRepository extends SessionRepository {
  _SkillChangingRepository(this.db) : super(db);

  final CourtQueueDatabase db;
  bool changeSkillBeforeConfirmation = false;
  int configReadAttempts = 0;
  int sessionReadAttempts = 0;
  bool failFirstConfigRead = false;

  @override
  Stream<SessionState?> watchSessionState(String sessionId) {
    sessionReadAttempts++;
    return super.watchSessionState(sessionId);
  }

  @override
  Stream<SchedulingConfigSnapshot?> watchSchedulingConfigSnapshot(
    String sessionId,
  ) {
    configReadAttempts++;
    if (failFirstConfigRead && configReadAttempts == 1) {
      return Stream.error(StateError('Config read failed'));
    }
    return super.watchSchedulingConfigSnapshot(sessionId);
  }

  @override
  Future<void> confirmManualMatch({
    required String cmdId,
    required String sessionId,
    required String matchId,
    required String courtId,
    required List<String> teamA,
    required List<String> teamB,
    required DateTime now,
    ManualMatchApproval? approval,
  }) async {
    if (changeSkillBeforeConfirmation) {
      changeSkillBeforeConfirmation = false;
      await (db.update(db.players)..where((row) => row.id.equals('profile-0')))
          .write(const PlayersCompanion(skillLevel: Value(1)));
    }
    await super.confirmManualMatch(
      cmdId: cmdId,
      sessionId: sessionId,
      matchId: matchId,
      courtId: courtId,
      teamA: teamA,
      teamB: teamB,
      now: now,
      approval: approval,
    );
  }
}

Future<void> _seed(CourtQueueDatabase db) async {
  final now = DateTime.utc(2026, 12, 4);
  await SessionRepository(db).createSession(
    cmdId: 'create-session',
    sessionId: _session,
    now: now,
    details: SessionDetails(
      name: 'Doubles',
      status: SessionStatus.active,
      plannedStartAt: now,
      plannedEndAt: now.add(const Duration(hours: 2)),
      defaultMatchDurationMinutes: 15,
    ),
  );
  await db.batch((batch) {
    batch.insertAll(db.courts, [
      CourtsCompanion.insert(id: 'court-1', sessionId: _session, number: 1),
      CourtsCompanion.insert(
        id: 'court-2',
        sessionId: _session,
        number: 2,
        isOperational: const Value(false),
      ),
    ]);
    for (final (index, name) in [..._names, 'On break'].indexed) {
      batch.insert(
        db.players,
        PlayersCompanion.insert(
          id: 'profile-$index',
          name: name,
          skillLevel: index < _skills.length ? _skills[index] : 2,
        ),
      );
      batch.insert(
        db.playerSessions,
        PlayerSessionsCompanion.insert(
          id: 'member-$index',
          sessionId: _session,
          playerId: 'profile-$index',
          status: index < _names.length
              ? AttendanceStatus.waiting
              : AttendanceStatus.onBreak,
        ),
      );
    }
  });
}

Finder get _confirm => find.widgetWithText(FilledButton, 'Confirm match');

Future<void> _choosePlayer(WidgetTester tester, int slot, int player) async {
  final team = slot < 2 ? 'A' : 'B';
  final dropdown = find.byKey(ValueKey('Team $team · Player ${slot % 2 + 1}'));
  await tester.ensureVisible(dropdown);
  await tester.tap(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(
    find.text('${_names[player]} (skill ${_skills[player]})').last,
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (finder.evaluate().isEmpty && DateTime.now().isBefore(deadline)) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await tester.pumpAndSettle();
  }
  expect(finder, findsOneWidget);
}

void main() {
  for (final requiresApproval in [false, true]) {
    testWidgets(
      requiresApproval
          ? 'rejects forbidden teams, requires approval, and retries a failed write'
          : 'updates the preview from persisted rules and confirms in SQLite',
      (tester) async {
        await tester.runAsync(() async {
          final db = CourtQueueDatabase(NativeDatabase.memory());
          final repository = _SkillChangingRepository(db);
          final container = ProviderContainer(
            overrides: [
              databaseProvider.overrideWith((ref) => db),
              sessionRepositoryProvider.overrideWith((ref) => repository),
            ],
          );
          try {
            await _seed(db);
            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: container,
                child: const MaterialApp(
                  home: LiveMatchesScreen(sessionId: _session),
                ),
              ),
            );
            await container.read(sessionStateProvider(_session).future);
            await tester.pumpAndSettle();
            await tester.tap(find.text('Manual match'));
            await tester.pumpAndSettle();
            expect(tester.widget<FilledButton>(_confirm).onPressed, isNull);
            await tester.tap(find.byKey(const ValueKey('manual-match-court')));
            await tester.pumpAndSettle();
            expect(find.text('Court 2'), findsNothing);
            await tester.tap(find.text('Court 1').last);
            await tester.pumpAndSettle();

            await _choosePlayer(tester, 0, 0);
            final second = find.byKey(const ValueKey('Team A · Player 2'));
            final available = tester
                .widget<DropdownButton<String>>(second)
                .items!;
            expect(
              available.map((item) => item.value),
              isNot(contains('member-0')),
            );
            expect(
              available.map((item) => item.value),
              isNot(contains('member-6')),
            );
            await _choosePlayer(tester, 1, requiresApproval ? 5 : 4);
            await _choosePlayer(tester, 2, 2);
            await _choosePlayer(tester, 3, 3);

            if (requiresApproval) {
              expect(find.text('Team 1-4 is not allowed'), findsOneWidget);
              expect(tester.widget<FilledButton>(_confirm).onPressed, isNull);
              await _choosePlayer(tester, 1, 1);
              expect(
                find.textContaining('Organizer approval needed'),
                findsOneWidget,
              );
              expect(tester.widget<FilledButton>(_confirm).onPressed, isNull);
              await tester.tap(find.text('I approve this matchup'));
              await tester.pumpAndSettle();

              final alex = db.update(db.players)
                ..where((row) => row.id.equals('profile-0'));
              await alex.write(const PlayersCompanion(skillLevel: Value(3)));
              await _pumpUntil(
                tester,
                find.text('Organizer approval needed: 2-3 vs 2-2'),
              );
              expect(tester.widget<FilledButton>(_confirm).onPressed, isNull);
              expect(
                tester
                    .widget<CheckboxListTile>(find.byType(CheckboxListTile))
                    .value,
                isFalse,
              );

              final bea = db.update(db.playerSessions)
                ..where((row) => row.id.equals('member-1'));
              await bea.write(
                const PlayerSessionsCompanion(
                  status: Value(AttendanceStatus.onBreak),
                ),
              );
              await _pumpUntil(tester, find.text('Select player'));
              expect(
                tester.widget<DropdownButton<String>>(second).value,
                isNull,
              );
              expect(tester.widget<FilledButton>(_confirm).onPressed, isNull);

              await bea.write(
                const PlayerSessionsCompanion(
                  status: Value(AttendanceStatus.waiting),
                ),
              );
              await _pumpUntil(
                tester,
                find.text('Organizer approval needed: 2-3 vs 2-2'),
              );
              expect(tester.widget<FilledButton>(_confirm).onPressed, isNull);
              await tester.tap(find.text('I approve this matchup'));
              await tester.pumpAndSettle();
              await db.customStatement("""
                CREATE TRIGGER reject_confirmation BEFORE INSERT ON session_events
                WHEN NEW.kind = 'confirmManualMatch'
                BEGIN SELECT RAISE(ABORT, 'test write failure'); END
              """);
              await tester.tap(_confirm);
              await _pumpUntil(
                tester,
                find.textContaining('Could not confirm match'),
              );
              expect(await db.select(db.matches).get(), isEmpty);
              expect(await db.select(db.matchPlayers).get(), isEmpty);
              expect(
                tester.widget<DropdownButton<String>>(second).value,
                'member-1',
              );
              expect(
                tester
                    .widget<CheckboxListTile>(find.byType(CheckboxListTile))
                    .value,
                isTrue,
              );
              await db.customStatement('DROP TRIGGER reject_confirmation');

              repository.changeSkillBeforeConfirmation = true;
              await tester.tap(_confirm);
              await _pumpUntil(
                tester,
                find.textContaining('The matchup changed'),
              );
              await _pumpUntil(
                tester,
                find.text('Organizer approval needed: 1-2 vs 2-2'),
              );
              expect(await db.select(db.matches).get(), isEmpty);
              expect(await db.select(db.matchPlayers).get(), isEmpty);
              expect(tester.widget<FilledButton>(_confirm).onPressed, isNull);
              expect(
                tester
                    .widget<CheckboxListTile>(find.byType(CheckboxListTile))
                    .value,
                isFalse,
              );
              await tester.tap(find.text('I approve this matchup'));
              await tester.pumpAndSettle();
            } else {
              expect(find.text('Allowed: 1-3 vs 2-2'), findsOneWidget);
              final config = (await db.select(db.schedulingConfigs).getSingle())
                  .configJson;
              final json = jsonDecode(config) as Map<String, dynamic>;
              final matrix = json['matrix'] as Map<String, dynamic>;
              final rules = matrix['rules'] as List<dynamic>;
              final rule = rules.cast<Map<String, dynamic>>().singleWhere(
                (rule) => rule['teamA'] == '1-3' && rule['teamB'] == '2-2',
              );
              Future<void> setVerdict(String verdict) async {
                rule['verdict'] = verdict;
                await (db.update(
                  db.schedulingConfigs,
                )..where((row) => row.sessionId.equals(_session))).write(
                  SchedulingConfigsCompanion(
                    configJson: Value(jsonEncode(json)),
                  ),
                );
              }

              await setVerdict('needsApproval');
              final approvalLabel = find.text('I approve this matchup');
              await _pumpUntil(
                tester,
                find.text('Organizer approval needed: 1-3 vs 2-2'),
              );
              expect(tester.widget<FilledButton>(_confirm).onPressed, isNull);
              await tester.tap(approvalLabel);
              await tester.pumpAndSettle();
              expect(
                tester.widget<FilledButton>(_confirm).onPressed,
                isNotNull,
              );

              await setVerdict('forbidden');
              await _pumpUntil(
                tester,
                find.text('Matchup 1-3 vs 2-2 is too unbalanced'),
              );
              expect(approvalLabel, findsNothing);
              expect(tester.widget<FilledButton>(_confirm).onPressed, isNull);

              await setVerdict('needsApproval');
              await _pumpUntil(tester, approvalLabel);
              expect(
                tester
                    .widget<CheckboxListTile>(find.byType(CheckboxListTile))
                    .value,
                isFalse,
              );
              expect(tester.widget<FilledButton>(_confirm).onPressed, isNull);
              await tester.tap(approvalLabel);
              await tester.pumpAndSettle();
            }

            await tester.tap(_confirm);
            await _pumpUntil(tester, find.text('Confirmed'));
            expect(find.text('Court 1'), findsOneWidget);
            expect(
              find.text(
                'Alex & ${requiresApproval ? 'Bea' : 'Eli'} vs Casey & Dee',
              ),
              findsOneWidget,
            );
            expect(find.text('Complete match'), findsNothing);
            final match = await db.select(db.matches).getSingle();
            expect(match.status, MatchStatus.confirmed);
            expect(match.origin, MatchOrigin.manual);
            expect(match.courtId, 'court-1');
            expect(match.actualStartAt, isNull);
            final assignments = await db.select(db.matchPlayers).get();
            expect(assignments, hasLength(4));
            expect(
              assignments.every((assignment) => assignment.isLocked),
              isTrue,
            );
          } finally {
            await tester.pumpWidget(const SizedBox.shrink());
            container.dispose();
            await db.close();
          }
        });
      },
    );
  }

  testWidgets(
    'Retry reloads config and session data after a config read error',
    (tester) async {
      await tester.runAsync(() async {
        final db = CourtQueueDatabase(NativeDatabase.memory());
        final repository = _SkillChangingRepository(db)
          ..failFirstConfigRead = true;
        final container = ProviderContainer(
          overrides: [
            sessionRepositoryProvider.overrideWith((ref) => repository),
          ],
        );
        try {
          await _seed(db);
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: const MaterialApp(
                home: ManualMatchScreen(sessionId: _session),
              ),
            ),
          );
          final retry = find.text('Could not load match options. Retry');
          await _pumpUntil(tester, retry);
          expect(repository.configReadAttempts, 1);
          expect(repository.sessionReadAttempts, 1);
          await tester.tap(retry);
          await _pumpUntil(tester, _confirm);
          expect(repository.configReadAttempts, 2);
          expect(repository.sessionReadAttempts, 2);
          expect(retry, findsNothing);

          await tester.tap(find.byKey(const ValueKey('manual-match-court')));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Court 1').last);
          await tester.pumpAndSettle();
          await _choosePlayer(tester, 0, 0);
          await _choosePlayer(tester, 1, 4);
          await _choosePlayer(tester, 2, 2);
          await _choosePlayer(tester, 3, 3);
          expect(find.text('Allowed: 1-3 vs 2-2'), findsOneWidget);
          expect(tester.widget<FilledButton>(_confirm).onPressed, isNotNull);
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
          await db.close();
        }
      });
    },
  );
}
