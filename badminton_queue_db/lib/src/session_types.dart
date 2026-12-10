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
