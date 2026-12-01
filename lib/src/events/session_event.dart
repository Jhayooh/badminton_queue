/// Events that trigger (partial) rescheduling. The SessionState passed to the
/// engine already reflects the event; the event only scopes the recalculation.
sealed class SessionEvent {
  const SessionEvent();
}

class InitialSchedule extends SessionEvent {
  const InitialSchedule();
}

class PlayerArrived extends SessionEvent {
  const PlayerArrived(this.playerId);
  final String playerId;
}

class PlayerReturned extends SessionEvent {
  const PlayerReturned(this.playerId);
  final String playerId;
}

/// Break or departure (idle player).
class PlayerUnavailable extends SessionEvent {
  const PlayerUnavailable(this.playerId);
  final String playerId;
}

class ExpectedDepartureChanged extends SessionEvent {
  const ExpectedDepartureChanged(this.playerId);
  final String playerId;
}

/// A match finished (early or late) or was cancelled; the court is free.
class CourtFreed extends SessionEvent {
  const CourtFreed(this.courtId);
  final String courtId;
}

class CourtsChanged extends SessionEvent {
  const CourtsChanged();
}

/// Organizer edited/created/deleted a match, or session end/config changed.
class ManualChange extends SessionEvent {
  const ManualChange();
}
