import 'dart:async';
import 'dart:io';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

final _now = DateTime.utc(2026);
final _rentalConflict = throwsA(
  isA<SqliteException>().having(
    (error) => error.extendedResultCode,
    'extendedResultCode',
    1811, // SQLITE_CONSTRAINT_TRIGGER
  ),
);

class _V10Database extends CourtQueueDatabase {
  _V10Database(super.executor);

  @override
  int get schemaVersion => 10;
}

Future<void> _removeExpenseGuards(CourtQueueDatabase db) async {
  for (final trigger in [
    db.courtExpensePerCourtInsert,
    db.courtExpensePerCourtUpdate,
    db.sessionExpenseCombinedInsert,
    db.sessionExpenseCombinedUpdate,
  ]) {
    await db.customStatement('DROP TRIGGER ${trigger.entityName}');
  }
}

Future<void> _insertCourtExpense(CourtQueueDatabase db) => db.customStatement(
  "INSERT INTO court_expenses VALUES ('session', 'court-a', 10000)",
);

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

Future<void> _override(SessionRepository repo, String cmdId, int? count) =>
    repo.setBillingCountOverride(
      cmdId: cmdId,
      sessionId: 'session',
      count: count,
      now: _now,
    );

Future<void> _addMember(
  CourtQueueDatabase db,
  SessionRepository repo,
  String id, {
  String session = 'session',
  bool attended = true,
}) async {
  await PlayerRepository(db).createPlayer(
    cmdId: 'profile-$id',
    player: Player(id: id, name: id, skillLevel: 1),
  );
  await repo.addPlayer(
    cmdId: 'membership-$id',
    sessionId: session,
    membershipId: id,
    playerId: id,
    now: _now,
  );
  if (attended) {
    await repo.setPlayerStatus(
      cmdId: 'present-$id',
      sessionId: session,
      membershipId: id,
      status: AttendanceStatus.present,
      now: _now,
    );
  }
}

Future<void> _policy(
  SessionRepository repo,
  String cmd,
  EarlyLeaverPolicy policy, {
  String member = 'a',
  int? amount,
}) => repo.setEarlyLeaverPolicy(
  cmdId: cmd,
  sessionId: 'session',
  membershipId: member,
  policy: policy,
  customCentavos: amount,
  now: _now,
);

void main() {
  late CourtQueueDatabase db;
  late SessionRepository repo;

  Future<void> finalize(SessionRepository repo, String cmdId) =>
      repo.finalizeBilling(cmdId: cmdId, sessionId: 'session', now: _now);

  Future<void> pay(
    SessionRepository repo,
    String cmdId,
    int amount, {
    String session = 'session',
    String member = 'a',
  }) => repo.recordPayment(
    cmdId: cmdId,
    sessionId: session,
    membershipId: member,
    amountCentavos: amount,
    now: _now.toLocal(),
  );

  Future<void> expectAppendOnly(CourtQueueDatabase database) async {
    for (final sql in [
      'UPDATE payment_transactions SET amount_centavos = 2',
      'DELETE FROM payment_transactions',
      'INSERT OR REPLACE INTO payment_transactions SELECT * FROM payment_transactions',
    ]) {
      await expectLater(database.customStatement(sql), _rentalConflict);
    }
  }

  test('v14 snapshots accept append-only payments after migration', () async {
    final dir = await Directory.systemTemp.createTemp('payments_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/payments.sqlite');
    var database = CourtQueueDatabase(NativeDatabase(file));
    addTearDown(() => database.close());
    var repository = SessionRepository(database);
    await _createSession(repository, 'session');
    await _addMember(database, repository, 'a');
    await _replace(repository, 'draft', _combined);
    const exactDue = 9007199254740993;
    await _policy(
      repository,
      'exact-due',
      EarlyLeaverPolicy.custom,
      amount: exactDue,
    );
    await finalize(repository, 'final');
    final snapshot = (await repository.getFinalizedBilling('session'))!;
    final due = snapshot.dues.single.adjustedCentavos;
    expect(due, exactDue);

    await database.customStatement('DROP TABLE payment_transactions');
    await database.customStatement('PRAGMA user_version = 14');
    await database.close();
    database = CourtQueueDatabase(NativeDatabase(file));
    repository = SessionRepository(database);
    expect(
      (await repository.getPaymentBalances('session'))!.single.status,
      PaymentStatus.unpaid,
    );
    await pay(repository, 'partial', 1);
    final partial = (await repository.getPaymentBalances('session'))!.single;
    expect(partial.paidCentavos, 1);
    expect(partial.outstandingCentavos, due - 1);
    expect(partial.status, PaymentStatus.partial);
    await pay(repository, 'full', due - 1);
    await expectAppendOnly(database);
    await database.close();
    database = CourtQueueDatabase(NativeDatabase(file));
    repository = SessionRepository(database);
    await pay(repository, 'partial', -1, session: 'missing');
    final balance = (await repository.getPaymentBalances('session'))!.single;
    expect(balance.paidCentavos, due);
    expect(balance.outstandingCentavos, 0);
    expect(balance.status, PaymentStatus.paid);
    expect(
      (await repository.getFinalizedBilling('session'))!.dues,
      snapshot.dues,
    );
    final rows = await database.select(database.paymentTransactions).get();
    expect(rows, hasLength(2));
    expect(
      rows.map((row) => row.recordedAt),
      everyElement(_now.millisecondsSinceEpoch),
    );
  });

  test(
    'payments validate targets and serialize retries and competing writes',
    () async {
      final database = CourtQueueDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = SessionRepository(database);
      await _createSession(repository, 'session');
      await _createSession(repository, 'other');
      await _addMember(database, repository, 'a');
      await _addMember(database, repository, 'waived');
      await _addMember(database, repository, 'b', session: 'other');
      expect(await repository.getPaymentBalances('session'), isNull);
      await expectLater(pay(repository, 'retry', 1), throwsStateError);
      await expectLater(
        pay(repository, 'missing', 1, session: 'missing'),
        throwsStateError,
      );
      await _replace(repository, 'draft', _combined);
      await _policy(
        repository,
        'waive',
        EarlyLeaverPolicy.waive,
        member: 'waived',
      );
      await finalize(repository, 'final');
      await repository.replaceDraftExpenses(
        cmdId: 'other-draft',
        sessionId: 'other',
        draft: _combined,
        now: _now,
      );
      await repository.finalizeBilling(
        cmdId: 'other-final',
        sessionId: 'other',
        now: _now,
      );
      await expectLater(
        pay(repository, 'cross', 1, member: 'b'),
        throwsStateError,
      );
      await expectLater(
        pay(repository, 'zero-due', 1, member: 'waived'),
        throwsArgumentError,
      );
      for (final amount in [0, -1, _combined.combinedRentalCentavos! * 2]) {
        await expectLater(
          pay(repository, 'invalid', amount),
          throwsArgumentError,
        );
      }

      await database.customStatement("""
      CREATE TRIGGER fail_payment BEFORE INSERT ON payment_transactions
      BEGIN SELECT RAISE(ABORT, 'injected failure'); END
    """);
      await expectLater(pay(repository, 'retry', 1), _rentalConflict);
      expect(
        await database.select(database.paymentTransactions).get(),
        isEmpty,
      );
      await database.customStatement('DROP TRIGGER fail_payment');
      await pay(repository, 'draft', 1); // Claimed by a different command.
      await Future.wait([
        pay(repository, 'retry', 1),
        pay(repository, 'retry', 1),
      ]);
      final partial = (await repository.getPaymentBalances('session'))!.first;
      expect(partial.paidCentavos, 1);
      final remaining = partial.outstandingCentavos;
      final first = pay(repository, 'winner', remaining);
      final second = expectLater(
        pay(repository, 'overlap', remaining),
        throwsArgumentError,
      );
      await Future.wait([first, second]);
      await expectAppendOnly(database);
      expect(
        (await repository.getPaymentBalances('session'))!.first.status,
        PaymentStatus.paid,
      );
      expect(
        await database.select(database.paymentTransactions).get(),
        hasLength(2),
      );
      expect(
        (await repository.getPaymentBalances('other'))!.single.paidCentavos,
        0,
      );
    },
  );

  test(
    'v13 migration preserves inputs and finalized billing survives reopening',
    () async {
      final dir = await Directory.systemTemp.createTemp('billing_snapshot_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/courtqueue.sqlite');
      Future<void> open(
        Future<void> Function(CourtQueueDatabase, SessionRepository) action,
      ) async {
        final database = CourtQueueDatabase(NativeDatabase(file));
        try {
          await action(database, SessionRepository(database));
        } finally {
          await database.close();
        }
      }

      await open((db, repo) async {
        await _createSession(repo, 'session');
        for (final id in ['c', 'b', 'a']) {
          await _addMember(db, repo, id);
        }
        await _addMember(db, repo, 'expected', attended: false);
        await repo.setPlayerStatus(
          cmdId: 'departed-a',
          sessionId: 'session',
          membershipId: 'a',
          status: AttendanceStatus.departed,
          now: _now,
        );
        await _replace(
          repo,
          'draft',
          const DraftExpenses.combined(
            rentalCentavos: 96,
            shuttleUnitPriceCentavos: 2,
            shuttleQuantity: 2,
          ),
        );
        await _override(repo, 'count', 3);
        await _policy(repo, 'waive', EarlyLeaverPolicy.waive, member: 'b');
        await _policy(
          repo,
          'custom',
          EarlyLeaverPolicy.custom,
          member: 'c',
          amount: 7,
        );
        await db.customStatement('DROP TABLE IF EXISTS payment_transactions');
        await db.customStatement('DROP TABLE billing_snapshots');
        await db.customStatement('PRAGMA user_version = 13');
      });
      await open((db, repo) async {
        expect(await repo.getFinalizedBilling('session'), isNull);
        await finalize(repo, 'draft');
        expect(await repo.getFinalizedBilling('session'), isNull);
        await finalize(repo, 'final');
        await _replace(repo, 'new-draft', _combined);
        await _override(repo, 'new-count', 4);
        await repo.setPlayerStatus(
          cmdId: 'arrive',
          sessionId: 'session',
          membershipId: 'expected',
          status: AttendanceStatus.present,
          now: _now,
        );
        await _policy(repo, 'new-policy', EarlyLeaverPolicy.full, member: 'b');
      });
      await open((db, repo) async {
        await finalize(repo, 'final');
        final snapshot = (await repo.getFinalizedBilling('session'))!;
        expect(snapshot.finalizedAt, _now);
        expect(snapshot.finalizedAt.isUtc, isTrue);
        expect(snapshot.billingCount, 3);
        expect(snapshot.billingCountOverride, 3);
        expect(snapshot.courtTotal, 96);
        expect(snapshot.shuttleTotal, 4);
        expect(snapshot.expenseTotal, 100);
        expect(snapshot.dues.map((due) => due.membershipId), ['a', 'b', 'c']);
        expect(snapshot.dues.map((due) => due.baseCentavos), [34, 33, 33]);
        expect(snapshot.dues.map((due) => due.adjustedCentavos), [34, 0, 7]);
        expect(snapshot.dues[1].policy, EarlyLeaverPolicy.waive);
        expect(snapshot.dues[2].customCentavos, 7);
        expect(snapshot.adjustedTotalCentavos, BigInt.from(41));
        expect(snapshot.shortfallCentavos, BigInt.from(59));
        expect(snapshot.surplusCentavos, BigInt.zero);
        expect(snapshot.dues.clear, throwsUnsupportedError);
        for (final sql in [
          'UPDATE billing_snapshots SET expense_total = 0',
          'DELETE FROM billing_snapshots',
          'INSERT OR REPLACE INTO billing_snapshots SELECT * FROM billing_snapshots',
        ]) {
          await expectLater(db.customStatement(sql), _rentalConflict);
        }
      });
    },
  );

  test(
    'v12 upgrade preserves billing inputs and policies survive reopening',
    () async {
      final dir = await Directory.systemTemp.createTemp('billing_policy_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/courtqueue.sqlite');
      Future<void> open(
        Future<void> Function(CourtQueueDatabase, SessionRepository) action,
      ) async {
        final db = CourtQueueDatabase(NativeDatabase(file));
        try {
          await action(db, SessionRepository(db));
        } finally {
          await db.close();
        }
      }

      await open((db, repo) async {
        await _createSession(repo, 'session');
        await _addMember(db, repo, 'a');
        await _replace(repo, 'draft', _combined);
        await _override(repo, 'count', 1);
        await db.customStatement('DROP TABLE billing_members');
        await db.customStatement('DROP TABLE IF EXISTS payment_transactions');
        await db.customStatement('DROP TABLE billing_snapshots');
        await db.customStatement('PRAGMA user_version = 12');
      });
      await open((db, repo) async {
        final estimate = (await repo.watchExpenseEstimate('session').first)!;
        expect(estimate.total, 72000);
        expect(estimate.billingCountOverride, 1);
        expect(
          estimate.billingParticipants.single.policy,
          EarlyLeaverPolicy.full,
        );
        expect(estimate.billingParticipants.single.adjustedCentavos, 72000);
        await _policy(repo, 'custom', EarlyLeaverPolicy.custom, amount: 1);
      });
      await open((db, repo) async {
        final estimate = (await repo.watchExpenseEstimate('session').first)!;
        expect(estimate.billingParticipants.single.baseCentavos, 72000);
        expect(estimate.billingParticipants.single.adjustedCentavos, 1);
        expect(estimate.adjustmentDifference, BigInt.from(-71999));
      });
    },
  );

  test(
    'upgrades v11 and persists overrides and clearing across reopening',
    () async {
      final dir = await Directory.systemTemp.createTemp('billing_override_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/courtqueue.sqlite');
      Future<void> withDatabase(
        Future<void> Function(CourtQueueDatabase) run,
      ) async {
        final database = CourtQueueDatabase(NativeDatabase(file));
        try {
          await run(database);
        } finally {
          await database.close();
        }
      }

      await withDatabase((database) async {
        final repository = SessionRepository(database);
        await _createSession(repository, 'session');
        await _replace(repository, 'draft', _combined);
        await database.customStatement(
          'ALTER TABLE sessions DROP COLUMN billing_count_override',
        );
        await database.customStatement('DROP TABLE billing_members');
        await database.customStatement(
          'DROP TABLE IF EXISTS payment_transactions',
        );
        await database.customStatement('DROP TABLE billing_snapshots');
        await database.customStatement('PRAGMA user_version = 11');
      });
      await withDatabase((database) async {
        final repository = SessionRepository(database);
        final estimate = (await repository
            .watchExpenseEstimate('session')
            .first)!;
        expect(estimate.billingCountOverride, isNull);
        expect(estimate.total, 72000);
        await _override(repository, 'set', 9223372036854775807);
      });
      await withDatabase((database) async {
        final repository = SessionRepository(database);
        final estimate = (await repository
            .watchExpenseEstimate('session')
            .first)!;
        expect(estimate.billingCountOverride, 9223372036854775807);
        expect(estimate.anonymousShares, [
          (count: 72000, centavos: 1),
          (count: 9223372036854703807, centavos: 0),
        ]);
        expect(estimate.shares, isEmpty);
        await _override(repository, 'clear', null);
      });
      await withDatabase((database) async {
        final estimate = (await SessionRepository(
          database,
        ).watchExpenseEstimate('session').first)!;
        expect(estimate.billingCountOverride, isNull);
        expect(estimate.total, 72000);
      });
    },
  );

  group('draft expense commands', () {
    setUp(() async {
      db = CourtQueueDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      repo = SessionRepository(db);
      await _createSession(repo, 'session');
      await _addCourt(repo, 'session', 'court-a', 1);
      await _addCourt(repo, 'session', 'court-b', 2);
    });

    test(
      'finalization validates inputs and rolls back the snapshot and command',
      () async {
        await expectLater(finalize(repo, 'retry'), throwsStateError);
        await _replace(repo, 'draft', _combined);
        await _override(repo, 'override', 1);
        await expectLater(finalize(repo, 'retry'), throwsStateError);
        await _addMember(db, repo, 'a');
        await _addMember(db, repo, 'b');
        await expectLater(finalize(repo, 'retry'), throwsStateError);
        await _override(repo, 'override-up', 3);
        await expectLater(finalize(repo, 'retry'), throwsStateError);
        await _override(repo, 'override-clear', null);
        final version = (await repo.watchSession('session').first)!.version;
        await db.customStatement("""
        CREATE TRIGGER reject_finalization BEFORE INSERT ON session_events
        WHEN NEW.kind = 'finalizeBilling'
        BEGIN SELECT RAISE(ABORT, 'reject finalization'); END
      """);
        await expectLater(finalize(repo, 'retry'), _rentalConflict);
        expect(await repo.getFinalizedBilling('session'), isNull);
        expect((await repo.watchSession('session').first)!.version, version);
        await db.customStatement('DROP TRIGGER reject_finalization');
        await finalize(repo, 'retry');
        await finalize(repo, 'retry');
        expect(
          (await repo.watchSession('session').first)!.version,
          version + 1,
        );
        expect(await repo.getFinalizedBilling('session'), isNotNull);
      },
    );

    test(
      'finalizes per-court shares for ever-present members of this session',
      () async {
        await _createSession(repo, 'other');
        await _addMember(db, repo, 'foreign', session: 'other');
        await _addMember(db, repo, 'never', attended: false);
        await _addMember(db, repo, 'b');
        await _addMember(db, repo, 'a');
        await repo.removePlayer(
          cmdId: 'remove-a',
          sessionId: 'session',
          membershipId: 'a',
          now: _now,
        );
        await _replace(
          repo,
          'per-court',
          _perCourt({'court-a': 10000, 'court-b': 20001}),
        );
        await finalize(repo, 'final-per-court');

        final snapshot = (await repo.getFinalizedBilling('session'))!;
        expect(snapshot.billingCount, 2);
        expect(snapshot.billingCountOverride, isNull);
        expect(snapshot.courtTotal, 30001);
        expect(snapshot.shuttleTotal, 15000);
        expect(snapshot.expenseTotal, 45001);
        expect(snapshot.dues.map((due) => due.membershipId), ['a', 'b']);
        expect(snapshot.dues.map((due) => due.baseCentavos), [22501, 22500]);
        expect(snapshot.dues.map((due) => due.adjustedCentavos), [
          22501,
          22500,
        ]);
        expect(snapshot.adjustedTotalCentavos, BigInt.from(45001));
        expect(snapshot.shortfallCentavos, BigInt.zero);
        expect(snapshot.surplusCentavos, BigInt.zero);
        expect(await repo.getFinalizedBilling('other'), isNull);
      },
    );

    test(
      'competing commands preserve a single snapshot with exact surplus',
      () async {
        await _addMember(db, repo, 'a');
        await _addMember(db, repo, 'b');
        await _replace(repo, 'draft', _combined);
        const max = 9223372036854775807;
        await _policy(repo, 'custom-a', EarlyLeaverPolicy.custom, amount: max);
        await _policy(
          repo,
          'custom-b',
          EarlyLeaverPolicy.custom,
          member: 'b',
          amount: max,
        );
        await finalize(repo, 'profile-a');
        expect(await repo.getFinalizedBilling('session'), isNull);
        final first = finalize(repo, 'first');
        final competing = expectLater(
          finalize(repo, 'second'),
          throwsStateError,
        );
        await Future.wait([first, competing]);
        await finalize(repo, 'first');
        final snapshot = (await repo.getFinalizedBilling('session'))!;
        final exactTotal = BigInt.from(max) * BigInt.two;
        expect(snapshot.dues.map((due) => due.adjustedCentavos), [max, max]);
        expect(snapshot.adjustedTotalCentavos, exactTotal);
        expect(snapshot.surplusCentavos, exactTotal - BigInt.from(72000));
        expect(snapshot.shortfallCentavos, BigInt.zero);
        final events = await db.select(db.sessionEvents).get();
        expect(
          events
              .where(
                (event) => event.kind == SessionCommandKind.finalizeBilling,
              )
              .map((event) => event.cmdId),
          ['first'],
        );
      },
    );

    test(
      'estimates committed drafts and all ever-present shares live',
      () async {
        await _createSession(repo, 'other');
        for (final id in ['b', 'a', 'never', 'foreign']) {
          await PlayerRepository(db).createPlayer(
            cmdId: 'create-$id',
            player: Player(id: id, name: id, skillLevel: 1),
          );
          await repo.addPlayer(
            cmdId: 'add-$id',
            sessionId: id == 'foreign' ? 'other' : 'session',
            membershipId: id,
            playerId: id,
            now: _now,
          );
        }
        await repo.setPlayerStatus(
          cmdId: 'foreign-present',
          sessionId: 'other',
          membershipId: 'foreign',
          status: AttendanceStatus.present,
          now: _now,
        );
        await repo.replaceDraftExpenses(
          cmdId: 'foreign-draft',
          sessionId: 'other',
          draft: _combined,
          now: _now,
        );
        final foreign = (await repo.watchExpenseEstimate('other').first)!;
        expect(foreign.shares.single.membershipId, 'foreign');
        final updates = StreamIterator(repo.watchExpenseEstimate('session'));
        addTearDown(updates.cancel);
        Future<ExpenseEstimate?> next() async {
          expect(await updates.moveNext(), isTrue);
          return updates.current;
        }

        Future<ExpenseEstimate> attendance(
          String id,
          AttendanceStatus status,
        ) async {
          await repo.setPlayerStatus(
            cmdId: '$id-${status.name}',
            sessionId: 'session',
            membershipId: id,
            status: status,
            now: _now,
          );
          return (await next())!;
        }

        expect((await next())!.hasDraft, isFalse);
        await _replace(repo, 'combined', _combined);
        final empty = (await next())!;
        expect(
          (empty.courtTotal, empty.shuttleTotal, empty.total),
          (45000, 27000, 72000),
        );
        expect(empty.shares, isEmpty);

        final first = await attendance('b', AttendanceStatus.present);
        expect(first.shares.single.centavos, 72000);
        final departed = await attendance('b', AttendanceStatus.departed);
        expect(departed.shares, first.shares);
        await repo.removePlayer(
          cmdId: 'remove-b',
          sessionId: 'session',
          membershipId: 'b',
          now: _now,
        );
        expect((await next())!.shares, first.shares);
        final second = await attendance('a', AttendanceStatus.waiting);
        expect(second.shares.map((share) => share.membershipId), ['a', 'b']);

        await _replace(
          repo,
          'per-court',
          _perCourt({'court-a': 10000, 'court-b': 20001}),
        );
        final updated = (await next())!;
        expect(
          (updated.courtTotal, updated.shuttleTotal, updated.total),
          (30001, 15000, 45001),
        );
        expect(updated.shares.map((share) => share.membershipId), ['a', 'b']);
        expect(updated.shares.map((share) => share.centavos), [22501, 22500]);
        expect(
          updated.shares.fold(0, (sum, share) => sum + share.centavos),
          updated.total,
        );

        await _override(repo, 'same-count', 2);
        final same = (await next())!;
        expect(same.billingCountOverride, 2);
        expect(same.automaticCount, 2);
        expect(same.shares, updated.shares);

        await _override(repo, 'different-count', 3);
        final different = (await next())!;
        expect(different.automaticCount, 2);
        expect(different.billingCount, 3);
        expect(different.anonymousShares, [
          (count: 1, centavos: 15001),
          (count: 2, centavos: 15000),
        ]);
        expect(different.shares, isEmpty);

        await _override(repo, 'clear', null);
        final cleared = (await next())!;
        expect(cleared.billingCountOverride, isNull);
        expect(cleared.shares, updated.shares);
      },
    );

    test(
      'draft charge policies preserve shares and isolate failed writes',
      () async {
        await _createSession(repo, 'other');
        await _addMember(db, repo, 'a');
        await _addMember(db, repo, 'b');
        await _addMember(db, repo, 'never', attended: false);
        await _addMember(db, repo, 'foreign', session: 'other');
        await _replace(repo, 'draft', _combined);
        final updates = StreamIterator(repo.watchExpenseEstimate('session'));
        addTearDown(updates.cancel);
        Future<ExpenseEstimate> next([
          bool Function(ExpenseEstimate)? matches,
        ]) async {
          while (await updates.moveNext()) {
            final estimate = updates.current!;
            if (matches == null || matches(estimate)) return estimate;
          }
          throw StateError('Estimate stream closed before the expected update');
        }

        final initial = await next();
        expect(initial.billingParticipants.map((p) => p.policy), [
          EarlyLeaverPolicy.full,
          EarlyLeaverPolicy.full,
        ]);
        await _policy(repo, 'waive', EarlyLeaverPolicy.waive);
        final waived = await next();
        expect(waived.shares, initial.shares);
        expect(waived.billingParticipants.map((p) => p.adjustedCentavos), [
          0,
          36000,
        ]);
        expect(waived.adjustmentDifference, BigInt.from(-36000));

        for (final member in ['never', 'foreign', 'missing']) {
          await expectLater(
            _policy(repo, 'retry', EarlyLeaverPolicy.waive, member: member),
            throwsStateError,
          );
        }
        for (final (policy, amount) in [
          (EarlyLeaverPolicy.custom, null),
          (EarlyLeaverPolicy.custom, -1),
          (EarlyLeaverPolicy.full, 1),
          (EarlyLeaverPolicy.waive, 0),
        ]) {
          await expectLater(
            _policy(repo, 'retry', policy, amount: amount),
            throwsArgumentError,
          );
        }
        await db.customStatement("""
        CREATE TRIGGER reject_policy BEFORE INSERT ON session_events
        WHEN NEW.cmd_id = 'retry'
        BEGIN SELECT RAISE(ABORT, 'Write rejected'); END
      """);
        await expectLater(
          _policy(repo, 'retry', EarlyLeaverPolicy.custom, amount: 0),
          throwsA(isA<SqliteException>()),
        );
        expect(
          (await db.select(db.billingMembers).get()).single.policy,
          EarlyLeaverPolicy.waive,
        );
        await db.customStatement('DROP TRIGGER reject_policy');
        const max = 9223372036854775807;
        await _policy(repo, 'retry', EarlyLeaverPolicy.custom, amount: max);
        expect(
          (await db.select(db.billingMembers).get()).single.customCentavos,
          max,
        );
        final custom = await next(
          (e) => e.billingParticipants.first.customCentavos == max,
        );
        expect(custom.shares, initial.shares);
        expect(
          custom.adjustmentDifference,
          BigInt.from(max) - BigInt.from(36000),
        );
        await _policy(repo, 'retry', EarlyLeaverPolicy.full);
        await _policy(
          repo,
          'custom-b',
          EarlyLeaverPolicy.custom,
          member: 'b',
          amount: max,
        );
        expect(
          (await next(
            (e) => e.billingParticipants.last.customCentavos == max,
          )).adjustmentDifference,
          BigInt.from(max) * BigInt.two - BigInt.from(72000),
        );

        await _override(repo, 'mismatch', 3);
        final mismatch = await next((e) => e.billingCountOverride == 3);
        expect(mismatch.shares, isEmpty);
        expect(mismatch.anonymousShares.single, (count: 3, centavos: 24000));
        expect(mismatch.billingParticipants.first.customCentavos, max);
        expect(mismatch.billingParticipants.first.baseCentavos, isNull);
        expect(mismatch.billingParticipants.first.adjustedCentavos, isNull);
        expect(mismatch.adjustmentDifference, isNull);
        await _policy(repo, 'full-a', EarlyLeaverPolicy.full);
        final full = await next(
          (e) => e.billingParticipants.first.policy == EarlyLeaverPolicy.full,
        );
        expect(full.billingParticipants.first.customCentavos, isNull);
        expect(
          (await repo.watchExpenseEstimate('other').first)!
              .billingParticipants
              .single
              .policy,
          EarlyLeaverPolicy.full,
        );
      },
    );

    test(
      'policy changes preserve the remainder centavo across count changes',
      () async {
        await _addMember(db, repo, 'a');
        await _addMember(db, repo, 'b');
        await _replace(
          repo,
          'odd-draft',
          const DraftExpenses.combined(
            rentalCentavos: 101,
            shuttleUnitPriceCentavos: 0,
            shuttleQuantity: 0,
          ),
        );

        Future<ExpenseEstimate> estimate() async =>
            (await repo.watchExpenseEstimate('session').first)!;

        final original = await estimate();
        expect(original.shares.map((share) => share.centavos), [51, 50]);
        await _override(repo, 'fewer-shares', 1);
        await _policy(repo, 'zero-charge', EarlyLeaverPolicy.custom, amount: 0);
        final unassigned = await estimate();
        expect(unassigned.anonymousShares.single, (count: 1, centavos: 101));
        expect(unassigned.billingParticipants.first.customCentavos, 0);
        expect(unassigned.billingParticipants.first.adjustedCentavos, isNull);

        await _override(repo, 'restore-count', null);
        final adjusted = await estimate();
        expect(adjusted.shares, original.shares);
        expect(adjusted.billingParticipants.map((p) => p.adjustedCentavos), [
          0,
          50,
        ]);
        expect(adjusted.adjustmentDifference, BigInt.from(-51));

        await _policy(repo, 'restore-full', EarlyLeaverPolicy.full);
        final restored = await estimate();
        expect(restored.shares, original.shares);
        expect(restored.billingParticipants.first.adjustedCentavos, 51);
        expect(restored.adjustmentDifference, BigInt.zero);
      },
    );

    test('validates overrides and retries a rolled-back command', () async {
      for (final count in [0, -1]) {
        await expectLater(_override(repo, 'retry', count), throwsArgumentError);
      }
      await db.customStatement("""
        CREATE TRIGGER reject_override BEFORE INSERT ON session_events
        WHEN NEW.cmd_id = 'retry'
        BEGIN SELECT RAISE(ABORT, 'Write rejected'); END
      """);
      await expectLater(_override(repo, 'retry', 3), throwsException);
      expect(
        (await repo.watchExpenseEstimate('session').first)!
            .billingCountOverride,
        isNull,
      );
      await db.customStatement('DROP TRIGGER reject_override');
      await _override(repo, 'retry', 3);
      await _override(repo, 'retry', null);
      expect(
        (await repo.watchExpenseEstimate('session').first)!
            .billingCountOverride,
        3,
      );
    });

    test('reports totals outside the integer range without wrapping', () async {
      await _replace(
        repo,
        'large',
        const DraftExpenses.combined(
          rentalCentavos: 9223372036854775807,
          shuttleUnitPriceCentavos: 1,
          shuttleQuantity: 1,
        ),
      );
      await expectLater(
        repo.watchExpenseEstimate('session').first,
        throwsA(isA<ExpenseEstimateOutOfRange>()),
      );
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
      'SQLite rejects inserting or moving a court charge into combined mode',
      () async {
        await _replace(repo, 'combined', _combined);
        await _createSession(repo, 'other');
        await _addCourt(repo, 'other', 'foreign', 1);
        await repo.replaceDraftExpenses(
          cmdId: 'other-draft',
          sessionId: 'other',
          draft: _perCourt({'foreign': 22000}),
          now: _now,
        );

        await expectLater(_insertCourtExpense(db), _rentalConflict);
        await expectLater(
          db.customStatement("""
          UPDATE court_expenses SET session_id = 'session', court_id = 'court-a'
          WHERE session_id = 'other'
        """),
          _rentalConflict,
        );
        final court = await db.select(db.courtExpenses).getSingle();
        expect(court.sessionId, 'other');
        expect(court.courtId, 'foreign');
        expect(court.rentalCentavos, 22000);
      },
    );

    test(
      'SQLite rejects updating or replacing a parent with existing court charges',
      () async {
        await _replace(repo, 'per-court', _perCourt({'court-a': 10000}));
        await expectLater(
          db.customStatement("""
          UPDATE session_expenses SET combined_rental_centavos = 0
          WHERE session_id = 'session'
        """),
          _rentalConflict,
        );
        await expectLater(
          db.customStatement("""
          INSERT OR REPLACE INTO session_expenses VALUES ('session', 0, 0, 0)
        """),
          _rentalConflict,
        );
        final draft = (await repo.getDraftExpenses('session'))!;
        expect(draft.combinedRentalCentavos, isNull);
        expect(draft.courtRentalCentavos, {'court-a': 10000});
      },
    );

    test('repository surfaces mixed drafts on read and replacement', () async {
      await _replace(repo, 'combined', _combined);
      await _removeExpenseGuards(db);
      await _insertCourtExpense(db);

      await expectLater(repo.getDraftExpenses('session'), throwsStateError);
      await expectLater(
        _replace(repo, 'replace', _perCourt({})),
        throwsStateError,
      );
      expect(
        (await db.select(db.sessionExpenses).getSingle())
            .combinedRentalCentavos,
        45000,
      );
      expect(
        (await db.select(db.courtExpenses).getSingle()).rentalCentavos,
        10000,
      );
      expect(
        (await db.select(db.appliedCommands).get()).map((row) => row.cmdId),
        isNot(contains('replace')),
      );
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
      'rolls back a combined-to-per-court swap when the second charge fails',
      () async {
        await _replace(repo, 'combined', _combined);
        final originalSession = await repo.watchSession('session').first;
        final perCourt = _perCourt({'court-a': 10000, 'court-b': 35000});
        await db.customStatement("""
          CREATE TRIGGER reject_second_court BEFORE INSERT ON court_expenses
          WHEN NEW.court_id = 'court-b'
          BEGIN SELECT RAISE(ABORT, 'test failure on second court'); END
        """);

        await expectLater(_replace(repo, 'swap', perCourt), _rentalConflict);
        final original = (await repo.getDraftExpenses('session'))!;
        expect(
          original.combinedRentalCentavos,
          _combined.combinedRentalCentavos,
        );
        expect(
          original.shuttleUnitPriceCentavos,
          _combined.shuttleUnitPriceCentavos,
        );
        expect(original.shuttleQuantity, _combined.shuttleQuantity);
        expect(await db.select(db.courtExpenses).get(), isEmpty);
        expect(await repo.watchSession('session').first, originalSession);

        await db.customStatement('DROP TRIGGER reject_second_court');
        await _replace(repo, 'swap', perCourt);
        final updated = (await repo.getDraftExpenses('session'))!;
        expect(updated.combinedRentalCentavos, isNull);
        expect(updated.courtRentalCentavos, perCourt.courtRentalCentavos);
        expect(
          updated.shuttleUnitPriceCentavos,
          perCourt.shuttleUnitPriceCentavos,
        );
        expect(updated.shuttleQuantity, perCourt.shuttleQuantity);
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

  for (final mixed in [false, true]) {
    test(
      'upgrading v10 ${mixed ? 'rejects mixed drafts' : 'preserves valid drafts'}',
      () async {
        final dir = await Directory.systemTemp.createTemp(
          'draft_expenses_v10_',
        );
        addTearDown(() => dir.delete(recursive: true));
        final file = File('${dir.path}/courtqueue.sqlite');
        final legacy = _V10Database(NativeDatabase(file));
        try {
          final repo = SessionRepository(legacy);
          await _createSession(repo, 'session');
          await _addCourt(repo, 'session', 'court-a', 1);
          await _replace(
            repo,
            'draft',
            mixed ? _combined : _perCourt({'court-a': 10000}),
          );
          await _removeExpenseGuards(legacy);
          await legacy.customStatement('DROP TABLE billing_members');
          await legacy.customStatement(
            'DROP TABLE IF EXISTS payment_transactions',
          );
          await legacy.customStatement('DROP TABLE billing_snapshots');
          if (mixed) await _insertCourtExpense(legacy);
          await legacy.customStatement(
            'ALTER TABLE sessions DROP COLUMN billing_count_override',
          );
        } finally {
          await legacy.close();
        }

        final upgraded = CourtQueueDatabase(NativeDatabase(file));
        try {
          final repo = SessionRepository(upgraded);
          if (mixed) {
            await expectLater(
              repo.getDraftExpenses('session'),
              throwsStateError,
            );
          } else {
            await _replace(repo, 'draft', _combined);
            expect(
              (await repo.getDraftExpenses('session'))!.courtRentalCentavos,
              {'court-a': 10000},
            );
            await expectLater(
              upgraded.customStatement(
                'UPDATE session_expenses SET combined_rental_centavos = 0',
              ),
              _rentalConflict,
            );
            await _replace(repo, 'switch', _combined);
            await expectLater(_insertCourtExpense(upgraded), _rentalConflict);
          }
        } finally {
          await upgraded.close();
        }

        if (mixed) {
          final reopened = _V10Database(NativeDatabase(file));
          addTearDown(reopened.close);
          final parent = await reopened
              .select(reopened.sessionExpenses)
              .getSingle();
          final child = await reopened
              .select(reopened.courtExpenses)
              .getSingle();
          expect(parent.combinedRentalCentavos, 45000);
          expect(child.rentalCentavos, 10000);
          final version = await reopened
              .customSelect('PRAGMA user_version')
              .getSingle();
          expect(version.read<int>('user_version'), 10);
        }
      },
    );
  }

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
        await legacy.customStatement(
          'ALTER TABLE sessions DROP COLUMN billing_count_override',
        );
        await legacy.customStatement('DROP TABLE billing_members');
        await legacy.customStatement(
          'DROP TABLE IF EXISTS payment_transactions',
        );
        await legacy.customStatement('DROP TABLE billing_snapshots');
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
