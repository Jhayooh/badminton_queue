import 'package:badminton_queue/badminton_queue.dart';
import 'package:test/test.dart';

void main() {
  const calc = ExpenseCalculator();

  test('PRD 16.3: 600 + 120x3 over 12 = 80 each', () {
    final b = calc.calculate(
        rental: const CombinedRental(60000),
        shuttlePrice: 12000,
        shuttleQty: 3,
        attendedCount: 12);
    expect(b.total, 96000);
    expect(b.shares.every((s) => s == 8000), isTrue);
  });

  test('PRD 16.8: 3 courts x 300 + 4 shuttles = 1380, 115 each', () {
    final b = calc.calculate(
        rental: const PerCourtRental([30000, 30000, 30000]),
        shuttlePrice: 12000,
        shuttleQty: 4,
        attendedCount: 12);
    expect(b.courtTotal, 90000);
    expect(b.total, 138000);
    expect(b.shares.first, 11500);
  });

  test('uneven split: shares sum exactly to total', () {
    final b = calc.calculate(
        rental: const CombinedRental(1000),
        shuttlePrice: 0,
        shuttleQty: 0,
        attendedCount: 3);
    expect(b.shares, [334, 333, 333]);
    expect(b.collected, b.total);
    expect(b.surplus, 0);
  });

  test('round up to peso leaves a surplus', () {
    final b = calc.calculate(
        rental: const CombinedRental(100000),
        shuttlePrice: 0,
        shuttleQty: 0,
        attendedCount: 3,
        roundUpToPeso: true);
    expect(b.shares, [33400, 33400, 33400]);
    expect(b.surplus, 200);
  });

  test('override flag and count', () {
    final b = calc.calculate(
        rental: const CombinedRental(90000),
        shuttlePrice: 0,
        shuttleQty: 0,
        attendedCount: 12,
        billingCountOverride: 9);
    expect(b.isOverridden, isTrue);
    expect(b.shares.length, 9);
    expect(b.shares.first, 10000);
  });

  test('no players: no shares, no crash', () {
    final b = calc.calculate(
        rental: const CombinedRental(50000),
        shuttlePrice: 0,
        shuttleQty: 0,
        attendedCount: 0);
    expect(b.shares, isEmpty);
    expect(b.total, 50000);
  });

  test('negative input rejected', () {
    expect(
        () => calc.calculate(
            rental: const CombinedRental(-1),
            shuttlePrice: 0,
            shuttleQty: 0,
            attendedCount: 1),
        throwsArgumentError);
  });

  test('allocate maps ids in order', () {
    final b = calc.calculate(
        rental: const CombinedRental(1000),
        shuttlePrice: 0,
        shuttleQty: 0,
        attendedCount: 3);
    expect(b.allocate(['a', 'b', 'c']), {'a': 334, 'b': 333, 'c': 333});
    expect(() => b.allocate(['a']), throwsArgumentError);
  });

  test('formatPeso', () {
    expect(formatPeso(138000), '₱1,380.00');
    expect(formatPeso(5), '₱0.05');
  });

  test('payment status and summary', () {
    const l = PaymentLedger();
    expect(l.status(8000, 0), PaymentStatus.unpaid);
    expect(l.status(8000, 3000), PaymentStatus.partial);
    expect(l.status(8000, 8000), PaymentStatus.paid);
    final s = l.summarize({
      'a': 8000,
      'b': 8000,
      'c': 8000
    }, {
      'a': [8000],
      'b': [2000, 1000]
    });
    expect(s.totalCharged, 24000);
    expect(s.totalCollected, 11000);
    expect(s.totalOutstanding, 13000);
    expect([s.paidCount, s.partialCount, s.unpaidCount], [1, 1, 1]);
  });
}
