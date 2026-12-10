import 'dart:io';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

final _now = DateTime.utc(2026);
const _combined = DraftExpenses.combined(
  rentalCentavos: 45000,
  shuttleUnitPriceCentavos: 9000,
  shuttleQuantity: 3,
);

DraftExpenses _perCourt(Map<String, int> rentals) => DraftExpenses.perCourt(
  courtRentalCentavos: rentals,
  shuttleUnitPriceCentavos: 7500,
  shuttleQuantity: 2,
);

Future<void> _createSession(SessionRepository repo, String id) =>
    repo.createSession(
      cmdId: 'create-$id',
      sessionId: id,
      details: SessionDetails(
        name: id,
        plannedStartAt: _now,
        plannedEndAt: _now.add(const Duration(hours: 2)),
        defaultMatchDurationMinutes: 15,
      ),
      now: _now,
    );

Future<void> _addCourt(
  SessionRepository repo,
  String session,
  String court,
  int number,
) => repo.addCourt(
  cmdId: 'add-$court',
  sessionId: session,
  courtId: court,
  number: number,
  now: _now,
);

Future<void> _replace(
  SessionRepository repo,
  String cmdId,
  DraftExpenses draft,
) => repo.replaceDraftExpenses(
  cmdId: cmdId,
  sessionId: 'session',
  draft: draft,
  now: _now,
);

void main() {
  late CourtQueueDatabase db;
  late SessionRepository repo;

  group('draft expense commands', () {
    setUp(() async {
      db = CourtQueueDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      repo = SessionRepository(db);
      await _createSession(repo, 'session');
      await _addCourt(repo, 'session', 'court-a', 1);
      await _addCourt(repo, 'session', 'court-b', 2);
    });

    test('switches modes and replaces all previous court amounts', () async {
      expect(await repo.getDraftExpenses('session'), isNull);
      await _replace(repo, 'combined', _combined);
      final combined = (await repo.getDraftExpenses('session'))!;
      expect(combined.combinedRentalCentavos, 45000);
      expect(combined.shuttleUnitPriceCentavos, 9000);
      expect(combined.shuttleQuantity, 3);
      expect(combined.courtRentalCentavos, isEmpty);

      final amounts = {'court-a': 10000, 'court-b': 35000};
      final draft = _perCourt(amounts);
      amounts.clear();
      await _replace(repo, 'per-court', draft);
      final perCourt = (await repo.getDraftExpenses('session'))!;
      expect(perCourt.combinedRentalCentavos, isNull);
      expect(perCourt.courtRentalCentavos, {
        'court-a': 10000,
        'court-b': 35000,
      });
      expect(perCourt.shuttleUnitPriceCentavos, 7500);
      expect(perCourt.shuttleQuantity, 2);

      await _replace(repo, 'update-per-court', _perCourt({'court-b': 0}));
      expect((await repo.getDraftExpenses('session'))!.courtRentalCentavos, {
        'court-b': 0,
      });
      await _replace(repo, 'combined-again', _combined);
      expect(await db.select(db.courtExpenses).get(), isEmpty);
      await _replace(repo, 'per-court', draft);
      expect(
        (await repo.getDraftExpenses('session'))!.combinedRentalCentavos,
        45000,
      );
    });

    test(
      'distinguishes zero combined rental from an empty per-court draft',
      () async {
        const zero = DraftExpenses.combined(
          rentalCentavos: 0,
          shuttleUnitPriceCentavos: 0,
          shuttleQuantity: 0,
        );
        await _replace(repo, 'zero', zero);
        expect(
          (await repo.getDraftExpenses('session'))!.combinedRentalCentavos,
          0,
        );

        await _replace(repo, 'empty', _perCourt({}));
        final empty = (await repo.getDraftExpenses('session'))!;
        expect(empty.combinedRentalCentavos, isNull);
        expect(empty.courtRentalCentavos, isEmpty);
      },
    );

    test('SQLite rejects a court expense owned by another session', () async {
      await _createSession(repo, 'other');
      await _addCourt(repo, 'other', 'foreign', 1);
      await _replace(repo, 'draft', _perCourt({'court-a': 10000}));

      await expectLater(
        db
            .into(db.courtExpenses)
            .insert(
              CourtExpensesCompanion.insert(
                sessionId: 'session',
                courtId: 'foreign',
                rentalCentavos: 100,
              ),
            ),
        throwsA(
          isA<SqliteException>().having(
            (error) => error.extendedResultCode,
            'extendedResultCode',
            787, // SQLITE_CONSTRAINT_FOREIGNKEY
          ),
        ),
      );
      expect((await repo.getDraftExpenses('session'))!.courtRentalCentavos, {
        'court-a': 10000,
      });
    });

    test(
      'rejects foreign courts, unknown courts and negative inputs',
      () async {
        await _createSession(repo, 'other');
        await _addCourt(repo, 'other', 'foreign', 1);
        for (final invalid in [
          _perCourt({'court-a': 1000, 'foreign': 2000}),
          _perCourt({'unknown': 1000}),
          _perCourt({'court-a': -1}),
          const DraftExpenses.combined(
            rentalCentavos: -1,
            shuttleUnitPriceCentavos: 0,
            shuttleQuantity: 0,
          ),
          const DraftExpenses.combined(
            rentalCentavos: 0,
            shuttleUnitPriceCentavos: -1,
            shuttleQuantity: 0,
          ),
          const DraftExpenses.combined(
            rentalCentavos: 0,
            shuttleUnitPriceCentavos: 0,
            shuttleQuantity: -1,
          ),
        ]) {
          await expectLater(
            _replace(repo, 'retry', invalid),
            throwsArgumentError,
          );
        }
        expect(await repo.getDraftExpenses('session'), isNull);
        await _replace(repo, 'retry', _combined);
        expect(
          (await repo.getDraftExpenses('session'))!.combinedRentalCentavos,
          45000,
        );
      },
    );

    test(
      'rolls back replacement and command claim when event insert fails',
      () async {
        await _replace(repo, 'original', _perCourt({'court-a': 10000}));
        final session = await repo.watchSession('session').first;
        await db.customStatement('''
        CREATE TRIGGER reject_expense_event BEFORE INSERT ON session_events
        WHEN NEW.cmd_id = 'retry'
        BEGIN SELECT RAISE(ABORT, 'test failure'); END
      ''');
        await expectLater(_replace(repo, 'retry', _combined), throwsException);
        final unchanged = (await repo.getDraftExpenses('session'))!;
        expect(unchanged.combinedRentalCentavos, isNull);
        expect(unchanged.courtRentalCentavos, {'court-a': 10000});
        expect(await repo.watchSession('session').first, session);

        await db.customStatement('DROP TRIGGER reject_expense_event');
        await _replace(repo, 'retry', _combined);
        expect(
          (await repo.getDraftExpenses('session'))!.combinedRentalCentavos,
          45000,
        );
        expect(await db.select(db.courtExpenses).get(), isEmpty);
      },
    );
  });

  test(
    'upgrades a v9 file and retains data and command replay across reopen',
    () async {
      final dir = await Directory.systemTemp.createTemp('draft_expenses_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/courtqueue.sqlite');
      final legacy = CourtQueueDatabase(NativeDatabase(file));
      late final Session original;
      try {
        final repo = SessionRepository(legacy);
        await _createSession(repo, 'session');
        await _addCourt(repo, 'session', 'court-a', 1);
        original = (await repo.watchSession('session').first)!;
        await legacy.customStatement('DROP TABLE court_expenses');
        await legacy.customStatement('DROP TABLE session_expenses');
        await legacy.customStatement('PRAGMA user_version = 9');
      } finally {
        await legacy.close();
      }

      final upgraded = CourtQueueDatabase(NativeDatabase(file));
      try {
        final repo = SessionRepository(upgraded);
        expect(await repo.watchSession('session').first, original);
        expect(await repo.getDraftExpenses('session'), isNull);
        await _replace(repo, 'add-court-a', _combined);
        expect(await repo.getDraftExpenses('session'), isNull);
        await _replace(repo, 'draft', _perCourt({'court-a': 45000}));
      } finally {
        await upgraded.close();
      }

      final reopened = CourtQueueDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final repo = SessionRepository(reopened);
      await _replace(repo, 'draft', _combined);
      final persisted = (await repo.getDraftExpenses('session'))!;
      expect(persisted.combinedRentalCentavos, isNull);
      expect(persisted.courtRentalCentavos, {'court-a': 45000});
      expect(persisted.shuttleUnitPriceCentavos, 7500);
      expect(persisted.shuttleQuantity, 2);
    },
  );
}
