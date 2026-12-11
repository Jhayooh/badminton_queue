import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../sessions/domain/session_providers.dart';
import 'expense_input.dart';

final draftExpensesProvider = FutureProvider.autoDispose
    .family<DraftExpenses?, String>((ref, sessionId) async {
      final repository = await ref.watch(sessionRepositoryProvider.future);
      return repository.getDraftExpenses(sessionId);
    }, retry: (_, _) => null);

final expenseEstimateProvider = StreamProvider.autoDispose
    .family<ExpenseEstimate?, String>((ref, sessionId) async* {
      final repository = await ref.watch(sessionRepositoryProvider.future);
      yield* repository.watchExpenseEstimate(sessionId);
    }, retry: (_, _) => null);

final finalizedBillingProvider = FutureProvider.autoDispose
    .family<FinalizedBilling?, String>((ref, sessionId) async {
      final repository = await ref.watch(sessionRepositoryProvider.future);
      return repository.getFinalizedBilling(sessionId);
    }, retry: (_, _) => null);

typedef PaymentSummary = ({
  List<PaymentBalance> balances,
  BigInt collected,
  BigInt outstanding,
});

final paymentSummaryProvider = FutureProvider.autoDispose
    .family<PaymentSummary, String>((ref, sessionId) async {
      final repository = await ref.watch(sessionRepositoryProvider.future);
      final balances = await repository.getPaymentBalances(sessionId);
      if (balances == null) throw StateError('Billing is not finalized');
      var collected = BigInt.zero;
      var outstanding = BigInt.zero;
      for (final balance in balances) {
        collected += BigInt.from(balance.paidCentavos);
        outstanding += BigInt.from(balance.outstandingCentavos);
      }
      return (
        balances: balances,
        collected: collected,
        outstanding: outstanding,
      );
    }, retry: (_, _) => null);

final expenseCommandsProvider = NotifierProvider<ExpenseCommands, void>(
  ExpenseCommands.new,
);

class ExpenseCommands extends Notifier<void> {
  static const _uuid = Uuid();

  @override
  void build() {}

  Future<void> recordPayment({
    required String cmdId,
    required String sessionId,
    required String membershipId,
    required int amountCentavos,
  }) async {
    final repository = await ref.read(sessionRepositoryProvider.future);
    await repository.recordPayment(
      cmdId: cmdId,
      sessionId: sessionId,
      membershipId: membershipId,
      amountCentavos: amountCentavos,
      now: DateTime.now().toUtc(),
    );
    ref.invalidate(paymentSummaryProvider(sessionId));
  }

  Future<void> finalizeBilling(String sessionId) async {
    final repository = await ref.read(sessionRepositoryProvider.future);
    await repository.finalizeBilling(
      cmdId: _uuid.v4(),
      sessionId: sessionId,
      now: DateTime.now().toUtc(),
    );
    ref.invalidate(finalizedBillingProvider(sessionId));
  }

  Future<void> setEarlyLeaverPolicy(
    String sessionId,
    String membershipId,
    EarlyLeaverPolicy policy,
    int? customCentavos,
  ) async {
    final repository = await ref.read(sessionRepositoryProvider.future);
    await repository.setEarlyLeaverPolicy(
      cmdId: _uuid.v4(),
      sessionId: sessionId,
      membershipId: membershipId,
      policy: policy,
      customCentavos: customCentavos,
      now: DateTime.now().toUtc(),
    );
  }

  Future<void> setBillingCountOverride(String sessionId, int? count) async {
    final repository = await ref.read(sessionRepositoryProvider.future);
    await repository.setBillingCountOverride(
      cmdId: _uuid.v4(),
      sessionId: sessionId,
      count: count,
      now: DateTime.now().toUtc(),
    );
  }

  Future<void> save({
    required String sessionId,
    required String? combinedRental,
    required Map<String, String> courtRentals,
    required String shuttlePrice,
    required String shuttleCount,
  }) async {
    final price = parseExpenseCentavos(shuttlePrice)!;
    final quantity = parseShuttleQuantity(shuttleCount)!;
    final draft = combinedRental == null
        ? DraftExpenses.perCourt(
            courtRentalCentavos: {
              for (final rental in courtRentals.entries)
                if (rental.value.trim().isNotEmpty)
                  rental.key: parseExpenseCentavos(rental.value)!,
            },
            shuttleUnitPriceCentavos: price,
            shuttleQuantity: quantity,
          )
        : DraftExpenses.combined(
            rentalCentavos: parseExpenseCentavos(combinedRental)!,
            shuttleUnitPriceCentavos: price,
            shuttleQuantity: quantity,
          );
    final repository = await ref.read(sessionRepositoryProvider.future);
    await repository.replaceDraftExpenses(
      cmdId: _uuid.v4(),
      sessionId: sessionId,
      draft: draft,
      now: DateTime.now().toUtc(),
    );
    ref.invalidate(draftExpensesProvider(sessionId));
  }
}
