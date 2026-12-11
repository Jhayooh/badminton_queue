import 'package:badminton_queue_db/badminton_queue_db.dart';

int? parseExpenseCentavos(String input) {
  final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(input.trim());
  if (match == null) return null;
  final fraction = (match[2] ?? '').padRight(2, '0');
  return int.tryParse('${match[1]}$fraction', radix: 10);
}

int? parseShuttleQuantity(String input) {
  final digits = input.trim();
  if (!RegExp(r'^\d+$').hasMatch(digits)) return null;
  return int.tryParse(digits, radix: 10);
}

int? parseBillingCount(String input) {
  final count = parseShuttleQuantity(input);
  return count != null && count > 0 ? count : null;
}

String? validatePaymentAmount(String input, int outstandingCentavos) {
  final amount = parseExpenseCentavos(input);
  if (amount == null || amount <= 0) {
    return 'Enter a positive peso amount with up to 2 decimals.';
  }
  if (amount > outstandingCentavos) return 'Amount exceeds the balance.';
  return null;
}

String formatExpenseInput(int centavos) =>
    '${centavos ~/ 100}.${(centavos % 100).toString().padLeft(2, '0')}';
String? describeBillingDifference(BigInt? difference) {
  if (difference == null || difference == BigInt.zero) return null;
  final label = difference.isNegative ? 'Shortfall' : 'Surplus';
  return '$label: ${formatBillingTotal(difference.abs())}';
}

String formatBillingTotal(BigInt centavos) {
  final hundred = BigInt.from(100);
  final pesos = (centavos ~/ hundred).toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  final cents = (centavos % hundred).toString().padLeft(2, '0');
  return '\u20b1$pesos.$cents';
}

String? billingFinalizationBlocker(ExpenseEstimate estimate) {
  if (!estimate.hasDraft) return 'Save draft expenses to finalize billing.';
  if (estimate.automaticCount == 0) {
    return 'At least one player must have been present to finalize billing.';
  }
  if (estimate.billingCount != estimate.automaticCount) {
    return 'Match the billing count to the automatic count to finalize billing.';
  }
  return null;
}

extension EarlyLeaverPolicyLabel on EarlyLeaverPolicy {
  String get label => switch (this) {
    EarlyLeaverPolicy.full => 'Full charge',
    EarlyLeaverPolicy.waive => 'Waive',
    EarlyLeaverPolicy.custom => 'Custom amount',
  };
}
