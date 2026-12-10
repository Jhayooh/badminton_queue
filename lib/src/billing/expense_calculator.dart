/// All money is integer centavos.
library;

import 'dart:collection';

/// Court rental comes from ONE source only, preventing double counting.
sealed class CourtRental {
  const CourtRental();
  int get total;
}

class CombinedRental extends CourtRental {
  const CombinedRental(this.amount);
  final int amount;
  @override
  int get total => amount;
}

class PerCourtRental extends CourtRental {
  const PerCourtRental(this.prices);
  final List<int> prices;
  @override
  int get total => prices.fold(0, (s, p) => s + p);
}

class ExpenseBreakdown {
  const ExpenseBreakdown({
    required this.courtTotal,
    required this.shuttleTotal,
    required this.total,
    required this.billingCount,
    required this.isOverridden,
    required this.shares,
  });

  final int courtTotal;
  final int shuttleTotal;
  final int total;
  final int billingCount;
  final bool isOverridden;

  /// One entry per billed player; sums exactly to [total] (or slightly more
  /// when round-up-to-peso is on, see [surplus]).
  final List<int> shares;

  int get collected =>
      shares is _EvenShares ? total : shares.fold(0, (s, v) => s + v);
  int get surplus => collected - total;

  /// Largest share (what the UI shows as "each player pays" when uneven).
  int get maxShare => switch (shares) {
        _EvenShares shares => shares.first,
        [] => 0,
        _ => shares.reduce((a, b) => a > b ? a : b),
      };

  int get higherShareCount => switch (shares) {
        _EvenShares shares => shares._remainder,
        _ => 0,
      };

  /// Map shares to player ids. Caller passes ids in a stable order
  /// (e.g. arrival order) so the extra centavos land deterministically.
  Map<String, int> allocate(List<String> ids) {
    if (ids.length != shares.length) {
      throw ArgumentError('Expected ${shares.length} ids, got ${ids.length}');
    }
    return {for (var i = 0; i < ids.length; i++) ids[i]: shares[i]};
  }
}

class ExpenseCalculator {
  const ExpenseCalculator();

  ExpenseBreakdown calculate({
    required CourtRental rental,
    required int shuttlePrice,
    required int shuttleQty,
    required int attendedCount,
    int? billingCountOverride,
    bool roundUpToPeso = false,
  }) {
    if (rental.total < 0 ||
        shuttlePrice < 0 ||
        shuttleQty < 0 ||
        attendedCount < 0 ||
        (billingCountOverride ?? 0) < 0) {
      throw ArgumentError('Negative values are not allowed');
    }
    final court = rental.total;
    final shuttle = shuttlePrice * shuttleQty;
    final total = court + shuttle;
    final n = billingCountOverride ?? attendedCount;

    List<int> shares;
    if (n == 0) {
      shares = const [];
    } else if (roundUpToPeso) {
      final exact = (total + n - 1) ~/ n; // ceil(total / n)
      final each = ((exact + 99) ~/ 100) * 100; // ceil to whole peso
      shares = List.filled(n, each);
    } else {
      // Largest-remainder: first `rem` players pay 1 extra centavo.
      final base = total ~/ n;
      final rem = total % n;
      shares = _EvenShares(n, base, rem);
    }

    return ExpenseBreakdown(
      courtTotal: court,
      shuttleTotal: shuttle,
      total: total,
      billingCount: n,
      isOverridden: billingCountOverride != null,
      shares: shares,
    );
  }
}

// A split has at most two amounts, even for very large billing counts.
class _EvenShares extends ListBase<int> {
  _EvenShares(this.length, this._base, this._remainder);

  @override
  final int length;
  final int _base;
  final int _remainder;

  @override
  set length(int value) => throw UnsupportedError('Shares are immutable');

  @override
  int operator [](int index) {
    RangeError.checkValidIndex(index, this);
    return _base + (index < _remainder ? 1 : 0);
  }

  @override
  void operator []=(int index, int value) =>
      throw UnsupportedError('Shares are immutable');
}

/// Formats centavos as pesos, e.g. 138000 -> "₱1,380.00" (no intl needed).
String formatPeso(int centavos) {
  final neg = centavos < 0;
  final abs = centavos.abs();
  final pesos = (abs ~/ 100).toString();
  final grouped =
      pesos.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  final cents = (abs % 100).toString().padLeft(2, '0');
  return '${neg ? '-' : ''}₱$grouped.$cents';
}
