import 'dart:async';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/features/expenses/domain/expense_input.dart';
import 'package:court_queue/features/expenses/presentation/expense_estimate_dialog.dart';
import 'package:court_queue/features/players/domain/player_providers.dart';
import 'package:court_queue/features/sessions/domain/session_providers.dart';
import 'package:court_queue/main.dart';
import 'package:drift/native.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);

String _value(WidgetTester tester, String label) => tester
    .widget<EditableText>(
      find.descendant(of: _field(label), matching: find.byType(EditableText)),
    )
    .controller
    .text;

Future<void> _selectMode(WidgetTester tester, String from, String to) async {
  await _tap(tester, from);
  await _tap(tester, to);
}

class _GatedBillingRepository extends SessionRepository {
  _GatedBillingRepository(super.db);

  Completer<void>? finalizationGate;
  int finalizationAttempts = 0;

  @override
  Future<void> finalizeBilling({
    required String cmdId,
    required String sessionId,
    required DateTime now,
  }) async {
    finalizationAttempts++;
    final gate = finalizationGate;
    if (gate != null) await gate.future;
    await super.finalizeBilling(cmdId: cmdId, sessionId: sessionId, now: now);
  }
}

void main() {
  testWidgets(
    'finalizes saved charges after retry and reopens the immutable snapshot',
    (tester) async {
      final db = CourtQueueDatabase(NativeDatabase.memory());
      final repository = _GatedBillingRepository(db);
      final now = DateTime.utc(2026);
      await tester.runAsync(() async {
        await repository.createSession(
          cmdId: 'session',
          sessionId: 'session',
          details: SessionDetails(
            name: 'Doubles',
            plannedStartAt: now,
            plannedEndAt: now.add(const Duration(hours: 2)),
            defaultMatchDurationMinutes: 15,
          ),
          now: now,
        );
        await PlayerRepository(db).createPlayer(
          cmdId: 'profile',
          player: const Player(id: 'a', name: 'Alex', skillLevel: 1),
        );
        await repository.addPlayer(
          cmdId: 'add',
          sessionId: 'session',
          membershipId: 'a',
          playerId: 'a',
          now: now,
        );
        for (final status in [
          AttendanceStatus.present,
          AttendanceStatus.departed,
        ]) {
          await repository.setPlayerStatus(
            cmdId: status.name,
            sessionId: 'session',
            membershipId: 'a',
            status: status,
            now: now,
          );
        }
        await repository.replaceDraftExpenses(
          cmdId: 'draft',
          sessionId: 'session',
          now: now,
          draft: const DraftExpenses.combined(
            rentalCentavos: 2001,
            shuttleUnitPriceCentavos: 0,
            shuttleQuantity: 0,
          ),
        );
      });
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.runAsync(db.close);
      });
      final dialog = ProviderScope(
        overrides: [sessionRepositoryProvider.overrideWith((_) => repository)],
        child: const MaterialApp(
          home: Scaffold(body: ExpenseEstimateDialog(sessionId: 'session')),
        ),
      );
      await tester.pumpWidget(dialog);
      await tester.pumpAndSettle();
      expect(find.text('Full charge'), findsOneWidget);
      await _tap(tester, 'Edit charge for Alex');
      await _selectMode(tester, 'Full charge', 'Waive');
      await _tap(tester, 'Save charge policy');
      expect(find.text('Alex: \u20b120.01'), findsOneWidget);
      expect(find.text('Adjusted charge: \u20b10.00'), findsOneWidget);
      expect(find.text('Shortfall: \u20b120.01'), findsOneWidget);
      await _tap(tester, 'Edit charge for Alex');
      await _selectMode(tester, 'Waive', 'Custom amount');
      await tester.enterText(_field('Amount in pesos'), '25.001');
      await _tap(tester, 'Save charge policy');
      expect(
        find.text('Enter a peso amount with up to 2 decimals.'),
        findsOneWidget,
      );
      await tester.enterText(_field('Amount in pesos'), '25.09');
      await _tap(tester, 'Save charge policy');
      expect(find.text('Adjusted charge: \u20b125.09'), findsOneWidget);
      expect(find.text('Surplus: \u20b15.08'), findsOneWidget);
      await _tap(tester, 'Edit billing count');
      await tester.enterText(_field('Billing count'), '2');
      await _tap(tester, 'Save override');
      expect(
        find.text('Shares are unassigned because the counts differ.'),
        findsOneWidget,
      );
      expect(find.text('Custom amount: \u20b125.09'), findsOneWidget);
      expect(find.text('Alex: \u20b120.01'), findsNothing);
      expect(find.text('Adjusted charge: \u20b125.09'), findsNothing);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Finalize billing'),
            )
            .onPressed,
        isNull,
      );
      await _tap(tester, 'Edit billing count');
      await _tap(tester, 'Use automatic count');
      await _tap(tester, 'Finalize billing');
      await _tap(tester, 'Cancel');
      expect(
        await tester.runAsync(() => repository.getFinalizedBilling('session')),
        isNull,
      );

      await tester.runAsync(
        () => db.customStatement(
          "CREATE TRIGGER reject_snapshot BEFORE INSERT ON billing_snapshots "
          "BEGIN SELECT RAISE(ABORT, 'test write failure'); END",
        ),
      );
      await _tap(tester, 'Finalize billing');
      await _tap(tester, 'Confirm finalization');
      expect(find.textContaining('Could not finalize billing'), findsOneWidget);
      expect(
        await tester.runAsync(() => repository.getFinalizedBilling('session')),
        isNull,
      );
      await tester.runAsync(
        () => db.customStatement('DROP TRIGGER reject_snapshot'),
      );
      expect(repository.finalizationAttempts, 1);
      final gate = repository.finalizationGate = Completer<void>();
      await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
      await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
      await tester.pump();
      final saving = find.widgetWithText(FilledButton, 'Finalizing…');
      expect(tester.widget<FilledButton>(saving).onPressed, isNull);
      expect(repository.finalizationAttempts, 2);
      expect(find.text('Finalized billing'), findsNothing);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Finalized billing'), findsOneWidget);
      expect(find.text('Alex'), findsOneWidget);
      expect(find.text('Due: \u20b125.09'), findsOneWidget);
      expect(find.text('Surplus: \u20b15.08'), findsOneWidget);
      expect(find.text('Finalize billing'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await repository.replaceDraftExpenses(
          cmdId: 'later-draft',
          sessionId: 'session',
          now: now,
          draft: const DraftExpenses.combined(
            rentalCentavos: 9000,
            shuttleUnitPriceCentavos: 0,
            shuttleQuantity: 0,
          ),
        );
        await PlayerRepository(db).createPlayer(
          cmdId: 'later-profile',
          player: const Player(id: 'b', name: 'Blake', skillLevel: 1),
        );
        await repository.addPlayer(
          cmdId: 'later-player',
          sessionId: 'session',
          membershipId: 'b',
          playerId: 'b',
          now: now,
        );
        await repository.setPlayerStatus(
          cmdId: 'later-arrival',
          sessionId: 'session',
          membershipId: 'b',
          status: AttendanceStatus.present,
          now: now,
        );
      });
      await tester.pumpWidget(dialog);
      await tester.pumpAndSettle();
      expect(find.text('Finalized billing'), findsOneWidget);
      expect(find.text('Total: \u20b120.01'), findsOneWidget);
      expect(find.text('Alex'), findsOneWidget);
      expect(find.text('Due: \u20b125.09'), findsOneWidget);
      expect(find.text('Surplus: \u20b15.08'), findsOneWidget);
      expect(find.textContaining('Blake'), findsNothing);
    },
  );

  test('parses and formats centavos across the SQLite integer range', () {
    expect(parseExpenseCentavos(' 0.01 '), 1);
    expect(parseExpenseCentavos('12.3'), 1230);
    expect(parseExpenseCentavos('12'), 1200);
    expect(parseExpenseCentavos('90071992547409.93'), 9007199254740993);
    expect(parseExpenseCentavos('92233720368547758.07'), 9223372036854775807);
    expect(formatExpenseInput(9223372036854775807), '92233720368547758.07');
    for (final input in [
      '',
      '-1',
      '+1',
      '1.001',
      '1e2',
      '1,000',
      '92233720368547758.08',
    ]) {
      expect(parseExpenseCentavos(input), isNull, reason: input);
    }
    expect(parseShuttleQuantity(' 0 '), 0);
    for (final input in ['', '-1', '1.5', '1e2', '9223372036854775808']) {
      expect(parseShuttleQuantity(input), isNull, reason: input);
    }
  });

  testWidgets('validates, switches rental modes and reloads committed drafts', (
    tester,
  ) async {
    final db = CourtQueueDatabase(NativeDatabase.memory());
    final repository = SessionRepository(db);
    final now = DateTime.utc(2026, 1, 1);
    await tester.runAsync(() async {
      await repository.createSession(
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
      await repository.addCourt(
        cmdId: 'seed-court',
        sessionId: 'session',
        courtId: 'court',
        number: 1,
        now: now,
      );
    });
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionRepositoryProvider.overrideWith((_) => repository),
          playerRepositoryProvider.overrideWith((_) => PlayerRepository(db)),
        ],
        child: const CourtQueueApp(),
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'Friday doubles');
    await _tap(tester, 'Expense estimate');
    expect(find.text('No draft expenses saved.'), findsOneWidget);
    await _tap(tester, 'Close');
    await _tap(tester, 'Draft expenses');

    const combined = 'Combined rental amount';
    const court = 'Court 1 rental amount';
    const price = 'Shuttlecock unit price';
    const quantity = 'Shuttlecock quantity';
    expect(_field(court), findsNothing);
    await tester.enterText(_field(combined), '9.999');
    await tester.enterText(_field(quantity), '-1');
    await _tap(tester, 'Save');
    expect(
      find.text('Enter a peso amount with up to 2 decimals.'),
      findsOneWidget,
    );
    expect(find.text('Enter a nonnegative whole number.'), findsOneWidget);
    expect(await repository.getDraftExpenses('session'), isNull);

    await tester.enterText(_field(combined), '123.45');
    await tester.enterText(_field(price), '0.09');
    await tester.enterText(_field(quantity), '2');
    await _selectMode(tester, 'Combined rental', 'Per-court rental');
    expect(_field(combined), findsNothing);
    await tester.enterText(_field(court), '27.5');
    await _selectMode(tester, 'Per-court rental', 'Combined rental');
    expect(_value(tester, combined), '123.45');
    await _tap(tester, 'Save');
    expect(
      (await repository.getDraftExpenses('session'))!.combinedRentalCentavos,
      12345,
    );

    await _tap(tester, 'Expense estimate');
    expect(find.text('Court rental: \u20b1123.45'), findsOneWidget);
    expect(find.text('Shuttlecocks: \u20b10.18'), findsOneWidget);
    expect(find.text('Total: \u20b1123.63'), findsOneWidget);
    expect(find.text('No players have been present yet.'), findsOneWidget);
    expect(find.text('Automatic billing count: 0'), findsOneWidget);
    await _tap(tester, 'Edit billing count');
    await tester.enterText(_field('Billing count'), '0');
    await _tap(tester, 'Save override');
    expect(find.text('Enter a positive whole number.'), findsOneWidget);
    await tester.enterText(_field('Billing count'), '2');
    await db.customStatement("""
      CREATE TRIGGER reject_override BEFORE UPDATE OF billing_count_override ON sessions
      BEGIN SELECT RAISE(ABORT, 'Write rejected'); END
    """);
    await _tap(tester, 'Save override');
    expect(
      find.text('Could not update billing count. Try again.'),
      findsOneWidget,
    );
    expect(_value(tester, 'Billing count'), '2');
    expect(
      (await repository.watchExpenseEstimate('session').first)!
          .billingCountOverride,
      isNull,
    );
    await db.customStatement('DROP TRIGGER reject_override');
    await _tap(tester, 'Save override');
    expect(find.text('Billing count override: 2'), findsOneWidget);
    expect(find.text('1 × \u20b161.82'), findsOneWidget);
    expect(find.text('1 × \u20b161.81'), findsOneWidget);
    await _tap(tester, 'Edit billing count');
    expect(_value(tester, 'Billing count'), '2');
    await _tap(tester, 'Use automatic count');
    expect(find.text('Billing count override: 2'), findsNothing);
    await _tap(tester, 'Close');

    await _tap(tester, 'Draft expenses');
    expect(_value(tester, combined), '123.45');
    expect(_value(tester, price), '0.09');
    expect(_value(tester, quantity), '2');
    await _selectMode(tester, 'Combined rental', 'Per-court rental');
    expect(_value(tester, court), isEmpty);
    await tester.enterText(_field(court), '27.5');
    await db.customStatement("""
      CREATE TRIGGER reject_draft BEFORE INSERT ON court_expenses
      BEGIN SELECT RAISE(ABORT, 'Write rejected'); END
    """);
    await _tap(tester, 'Save');
    expect(
      find.text('Could not save draft expenses. Try again.'),
      findsOneWidget,
    );
    expect(_value(tester, court), '27.5');
    expect(_value(tester, price), '0.09');
    expect(_value(tester, quantity), '2');
    expect(
      (await repository.getDraftExpenses('session'))!.combinedRentalCentavos,
      12345,
    );

    await db.customStatement('DROP TRIGGER reject_draft');
    await _tap(tester, 'Save');
    final draft = (await repository.getDraftExpenses('session'))!;
    expect(draft.combinedRentalCentavos, isNull);
    expect(draft.courtRentalCentavos, {'court': 2750});
    expect(draft.shuttleUnitPriceCentavos, 9);
    expect(draft.shuttleQuantity, 2);
    await _tap(tester, 'Draft expenses');
    expect(_field(combined), findsNothing);
    expect(_value(tester, court), '27.50');
    expect(_value(tester, price), '0.09');
    expect(_value(tester, quantity), '2');

    await _selectMode(tester, 'Per-court rental', 'Combined rental');
    expect(_field(court), findsNothing);
    const maxAmount = '92233720368547758.07';
    await tester.enterText(_field(combined), maxAmount);
    await _tap(tester, 'Save');
    final combinedDraft = (await repository.getDraftExpenses('session'))!;
    expect(combinedDraft.combinedRentalCentavos, 9223372036854775807);
    expect(await db.select(db.courtExpenses).get(), isEmpty);

    await _tap(tester, 'Expense estimate');
    expect(
      find.text('The expense total exceeds the supported amount.'),
      findsOneWidget,
    );
    await _tap(tester, 'Edit billing count');
    await tester.enterText(_field('Billing count'), '4');
    await _tap(tester, 'Save override');
    expect(find.text('Billing count override: 4'), findsOneWidget);
    await _tap(tester, 'Close');

    await _tap(tester, 'Draft expenses');
    expect(_field(court), findsNothing);
    expect(_value(tester, combined), maxAmount);
  });
}
