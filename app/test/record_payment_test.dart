import 'dart:async';
import 'dart:io';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/features/expenses/presentation/expense_estimate_dialog.dart';
import 'package:court_queue/features/sessions/domain/session_providers.dart';
import 'package:drift/native.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _GatedPaymentRepository extends SessionRepository {
  _GatedPaymentRepository(super.db);

  Completer<void>? gate;
  final commandIds = <String>[];

  @override
  Future<void> recordPayment({
    required String cmdId,
    required String sessionId,
    required String membershipId,
    required int amountCentavos,
    required DateTime now,
  }) async {
    commandIds.add(cmdId);
    final pending = gate;
    if (pending != null) await pending.future;
    await super.recordPayment(
      cmdId: cmdId,
      sessionId: sessionId,
      membershipId: membershipId,
      amountCentavos: amountCentavos,
      now: now,
    );
  }
}

Future<void> _seedBill(
  CourtQueueDatabase db,
  SessionRepository repository,
) async {
  final now = DateTime.utc(2026);
  await repository.createSession(
    cmdId: 'create-session',
    sessionId: 'session',
    details: SessionDetails(
      name: 'Doubles',
      plannedStartAt: now,
      plannedEndAt: now.add(const Duration(hours: 2)),
      defaultMatchDurationMinutes: 15,
    ),
    now: now,
  );
  for (final name in ['Alex', 'Blake']) {
    await PlayerRepository(db).createPlayer(
      cmdId: 'profile-$name',
      player: Player(id: name, name: name, skillLevel: 1),
    );
    await repository.addPlayer(
      cmdId: 'add-$name',
      sessionId: 'session',
      membershipId: name,
      playerId: name,
      now: now,
    );
    await repository.setPlayerStatus(
      cmdId: 'present-$name',
      sessionId: 'session',
      membershipId: name,
      status: AttendanceStatus.present,
      now: now,
    );
  }
  await repository.replaceDraftExpenses(
    cmdId: 'draft',
    sessionId: 'session',
    draft: const DraftExpenses.combined(
      rentalCentavos: 4002,
      shuttleUnitPriceCentavos: 0,
      shuttleQuantity: 0,
    ),
    now: now,
  );
  await repository.finalizeBilling(
    cmdId: 'finalize',
    sessionId: 'session',
    now: now,
  );
}

void main() {
  testWidgets('validates, retries and persists partial and full payments', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync('courtqueue-payment');
    final file = File(
      '${directory.path}${Platform.pathSeparator}courtqueue.db',
    );
    late CourtQueueDatabase db;
    late _GatedPaymentRepository repository;
    await tester.runAsync(() async {
      db = CourtQueueDatabase(NativeDatabase(file));
      repository = _GatedPaymentRepository(db);
      await _seedBill(db, repository);
    });
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await db.close();
        await directory.delete(recursive: true);
      });
    });

    Future<void> showBill() async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionRepositoryProvider.overrideWith((_) => repository),
          ],
          child: const MaterialApp(
            home: Scaffold(body: ExpenseEstimateDialog(sessionId: 'session')),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(String label) async {
      final target = find.text(label);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    final field = find.widgetWithText(TextFormField, 'Amount in pesos');
    String enteredAmount() => tester
        .widget<EditableText>(
          find.descendant(of: field, matching: find.byType(EditableText)),
        )
        .controller
        .text;

    await showBill();
    expect(find.text('Collected: \u20b10.00'), findsOneWidget);
    expect(find.text('Outstanding: \u20b140.02'), findsOneWidget);
    expect(find.text('Unpaid'), findsNWidgets(2));
    await tap('Record payment for Alex');
    expect(enteredAmount(), '20.01');
    for (final input in [
      '',
      '0',
      '-1',
      '1.001',
      '92233720368547758.08',
      '20.02',
    ]) {
      await tester.enterText(field, input);
      await tap('Record payment');
      expect(
        find.text(
          input == '20.02'
              ? 'Amount exceeds the balance.'
              : 'Enter a positive peso amount with up to 2 decimals.',
        ),
        findsOneWidget,
      );
    }
    expect(repository.commandIds, isEmpty);
    await tester.runAsync(
      () => db.customStatement("""
      CREATE TRIGGER reject_payment BEFORE INSERT ON payment_transactions
      BEGIN SELECT RAISE(ABORT, 'test write failure'); END
    """),
    );
    await tester.enterText(field, '10.03');
    await tap('Record payment');
    expect(find.text('Could not record payment. Try again.'), findsOneWidget);
    expect(enteredAmount(), '10.03');
    expect(
      await tester.runAsync(() => db.select(db.paymentTransactions).get()),
      isEmpty,
    );
    expect(
      await tester.runAsync(
        () =>
            (db.select(db.appliedCommands)..where(
                  (row) => row.cmdId.equals(repository.commandIds.single),
                ))
                .getSingleOrNull(),
      ),
      isNull,
    );
    await tester.runAsync(
      () => db.customStatement('DROP TRIGGER reject_payment'),
    );

    final gate = repository.gate = Completer<void>();
    final retry = find.widgetWithText(FilledButton, 'Retry');
    await tester.tap(retry);
    await tester.tap(retry);
    await tester.pump();
    expect(repository.commandIds, hasLength(2));
    expect(repository.commandIds.toSet(), hasLength(1));
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Saving…'))
          .onPressed,
      isNull,
    );
    expect(
      await tester.runAsync(() => db.select(db.paymentTransactions).get()),
      isEmpty,
    );
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Partially paid'), findsOneWidget);
    expect(find.text('Paid: \u20b110.03'), findsOneWidget);
    expect(find.text('Remaining: \u20b19.98'), findsOneWidget);
    expect(find.text('Collected: \u20b110.03'), findsOneWidget);
    expect(find.text('Outstanding: \u20b129.99'), findsOneWidget);

    await tap('Record payment for Alex');
    expect(enteredAmount(), '9.98');
    await tap('Record payment');
    expect(repository.commandIds.toSet(), hasLength(2));
    expect(find.text('Paid'), findsOneWidget);
    expect(find.text('Unpaid'), findsOneWidget);
    expect(find.text('Record payment for Alex'), findsNothing);
    expect(find.text('Collected: \u20b120.01'), findsOneWidget);
    expect(find.text('Outstanding: \u20b120.01'), findsOneWidget);
    expect(
      (await tester.runAsync(() => db.select(db.paymentTransactions).get()))!
          .map((row) => row.amountCentavos),
      unorderedEquals([1003, 998]),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await db.close();
      db = CourtQueueDatabase(NativeDatabase(file));
      repository = _GatedPaymentRepository(db);
    });
    await showBill();
    expect(find.text('Paid: \u20b120.01'), findsOneWidget);
    expect(find.text('Remaining: \u20b10.00'), findsOneWidget);
    expect(find.text('Paid'), findsOneWidget);
    expect(find.text('Collected: \u20b120.01'), findsOneWidget);
    expect(find.text('Outstanding: \u20b120.01'), findsOneWidget);
    expect(find.text('Record payment for Blake'), findsOneWidget);
  });
}
