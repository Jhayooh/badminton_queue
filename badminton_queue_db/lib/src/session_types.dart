import 'package:badminton_queue/badminton_queue.dart' show PaymentStatus;

enum SessionStatus { planned, active, ended }

enum AttendanceStatus {
  expected,
  present,
  waiting,
  playing,
  onBreak,
  departed;

  bool get isPresent => switch (this) {
    present || waiting || playing || onBreak => true,
    expected || departed => false,
  };

  bool get isWaiting => this == present || this == waiting;
}

enum SessionCommandKind {
  createSession,
  updateSession,
  deleteSession,
  addPlayer,
  updateExpectedTimes,
  setPlayerStatus,
  removePlayer,
  startMatch,
  completeMatch,
  addCourt,
  confirmManualMatch,
  pauseMatch,
  resumeMatch,
  cancelMatch,
  applySuggestions,
  confirmSuggestion,
  replaceDraftExpenses,
  setBillingCountOverride,
  setEarlyLeaverPolicy,
  finalizeBilling,
  reorderCourtSuggestions,
  startSession,
}

enum EarlyLeaverPolicy { full, waive, custom }

typedef FinalizedBillingDue = ({
  String membershipId,
  String playerName,
  EarlyLeaverPolicy policy,
  int? customCentavos,
  int baseCentavos,
  int adjustedCentavos,
});

typedef PaymentBalance = ({
  FinalizedBillingDue due,
  int paidCentavos,
  int outstandingCentavos,
  PaymentStatus status,
});

class FinalizedBilling {
  FinalizedBilling({
    required this.sessionId,
    required this.finalizedAt,
    required this.courtTotal,
    required this.shuttleTotal,
    required this.expenseTotal,
    required this.billingCount,
    required this.billingCountOverride,
    required this.adjustedTotalCentavos,
    required this.shortfallCentavos,
    required this.surplusCentavos,
    required List<FinalizedBillingDue> dues,
  }) : dues = List.unmodifiable(dues);

  final String sessionId;
  final DateTime finalizedAt;
  final int courtTotal;
  final int shuttleTotal;
  final int expenseTotal;
  final int billingCount;
  final int? billingCountOverride;
  final BigInt adjustedTotalCentavos;
  final BigInt shortfallCentavos;
  final BigInt surplusCentavos;
  final List<FinalizedBillingDue> dues;
}

typedef BillingParticipant = ({
  String membershipId,
  String playerName,
  EarlyLeaverPolicy policy,
  int? customCentavos,
  int? baseCentavos,
  int? adjustedCentavos,
});

class DraftExpenses {
  const DraftExpenses.combined({
    required int rentalCentavos,
    required this.shuttleUnitPriceCentavos,
    required this.shuttleQuantity,
  }) : combinedRentalCentavos = rentalCentavos,
       courtRentalCentavos = const {};

  DraftExpenses.perCourt({
    required Map<String, int> courtRentalCentavos,
    required this.shuttleUnitPriceCentavos,
    required this.shuttleQuantity,
  }) : combinedRentalCentavos = null,
       courtRentalCentavos = Map.unmodifiable(courtRentalCentavos);

  /// Null selects per-court rental, including an empty draft.
  final int? combinedRentalCentavos;
  final Map<String, int> courtRentalCentavos;
  final int shuttleUnitPriceCentavos;
  final int shuttleQuantity;
}

typedef ExpenseShare = ({String membershipId, String playerName, int centavos});

class ExpenseEstimate {
  const ExpenseEstimate({
    required this.courtTotal,
    required this.shuttleTotal,
    required this.total,
    required this.shares,
    required this.hasDraft,
    required this.automaticCount,
    required this.billingCountOverride,
    required this.anonymousShares,
    required this.billingParticipants,
    required this.adjustmentDifference,
  });

  final int courtTotal;
  final int shuttleTotal;
  final int total;
  final List<ExpenseShare> shares;
  final bool hasDraft;
  final int automaticCount;
  final int? billingCountOverride;
  final List<({int count, int centavos})> anonymousShares;
  final List<BillingParticipant> billingParticipants;

  /// Adjusted charges minus expenses, when named shares can be calculated.
  final BigInt? adjustmentDifference;

  int get billingCount => billingCountOverride ?? automaticCount;
}

class ExpenseEstimateOutOfRange implements Exception {
  const ExpenseEstimateOutOfRange({
    required this.automaticCount,
    required this.billingCountOverride,
  });

  final int automaticCount;
  final int? billingCountOverride;
}

class DuplicateCourtNumberException implements Exception {
  const DuplicateCourtNumberException(this.number);

  final int number;
}

class SessionDetails {
  const SessionDetails({
    required this.name,
    required this.plannedStartAt,
    required this.plannedEndAt,
    required this.defaultMatchDurationMinutes,
    this.status = SessionStatus.planned,
    this.actualStartAt,
    this.actualEndAt,
  });

  final String name;
  final SessionStatus status;
  final DateTime plannedStartAt;
  final DateTime plannedEndAt;
  final DateTime? actualStartAt;
  final DateTime? actualEndAt;
  final int defaultMatchDurationMinutes;
}
