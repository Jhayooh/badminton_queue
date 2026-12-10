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
}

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
