enum PaymentStatus { unpaid, partial, paid }

class PaymentSummary {
  const PaymentSummary({
    required this.totalCharged,
    required this.totalCollected,
    required this.totalOutstanding,
    required this.paidCount,
    required this.partialCount,
    required this.unpaidCount,
  });
  final int totalCharged;
  final int totalCollected;
  final int totalOutstanding;
  final int paidCount;
  final int partialCount;
  final int unpaidCount;
}

/// Status and balance are always derived from dues and transactions.
class PaymentLedger {
  const PaymentLedger();

  int balance(int due, int paid) => due - paid;

  PaymentStatus status(int due, int paid) {
    if (due <= 0 || paid >= due) return PaymentStatus.paid;
    if (paid <= 0) return PaymentStatus.unpaid;
    return PaymentStatus.partial;
  }

  /// [dues]: playerId -> amount due. [transactions]: playerId -> payments.
  PaymentSummary summarize(
      Map<String, int> dues, Map<String, List<int>> transactions) {
    var charged = 0, collected = 0, outstanding = 0;
    var paidN = 0, partialN = 0, unpaidN = 0;
    dues.forEach((id, due) {
      final paid = (transactions[id] ?? const <int>[]).fold(0, (s, v) => s + v);
      charged += due;
      collected += paid;
      if (due > paid) outstanding += due - paid;
      switch (status(due, paid)) {
        case PaymentStatus.paid:
          paidN++;
        case PaymentStatus.partial:
          partialN++;
        case PaymentStatus.unpaid:
          unpaidN++;
      }
    });
    return PaymentSummary(
      totalCharged: charged,
      totalCollected: collected,
      totalOutstanding: outstanding,
      paidCount: paidN,
      partialCount: partialN,
      unpaidCount: unpaidN,
    );
  }
}
