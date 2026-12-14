import 'skill.dart';

enum PlayerStatus {
  expected,
  present,
  waiting,
  scheduled,
  playing,
  temporarilyUnavailable,
  leavingAfterMatch,
  departed,
}

class PlayerInfo {
  const PlayerInfo({
    required this.id,
    required this.name,
    required this.skill,
    this.status = PlayerStatus.waiting,
    this.expectedDeparture,
    this.waitingSince,
    this.completedGames = 0,
    this.consecutiveGames = 0,
    this.playMinutes = 0,
    this.teammateCounts = const {},
    this.opponentCounts = const {},
  });

  final String id;
  final String name;
  final SkillLevel skill;
  final PlayerStatus status;
  final DateTime? expectedDeparture;

  /// Wait-clock start: arrival, return from break, or last game completion.
  final DateTime? waitingSince;
  final int completedGames;
  final int consecutiveGames;
  final int playMinutes;

  /// playerId -> times teamed / opposed (derived from match history).
  final Map<String, int> teammateCounts;
  final Map<String, int> opponentCounts;

  /// Can be put into a NEW match.
  bool get isAvailable =>
      status == PlayerStatus.present || status == PlayerStatus.waiting;

  /// Still part of the session's future (used for fairness averages).
  /// Departed, on-break and not-yet-arrived players are ignored.
  bool get inSession =>
      isAvailable ||
      status == PlayerStatus.scheduled ||
      status == PlayerStatus.playing ||
      status == PlayerStatus.leavingAfterMatch;
}

class Court {
  const Court({required this.id, required this.number, this.isOperational = true});
  final String id;
  final int number;
  final bool isOperational;
}

enum MatchStatus { suggested, confirmed, ready, inProgress, completed, cancelled }

enum MatchOrigin { auto, confirmed, manual }

class Match {
  const Match({
    required this.id,
    required this.teamA,
    required this.teamB,
    this.status = MatchStatus.suggested,
    this.origin = MatchOrigin.auto,
    this.courtId,
    this.queuePosition = 0,
    this.actualStart,
    this.pausedAt,
    this.pausedTotalMs = 0,
    this.playedDurationMs,
    this.expectedDurationSec = 900,
    this.hasLockedAssignments = false,
  });

  final String id;
  final List<String> teamA;
  final List<String> teamB;
  final MatchStatus status;
  final MatchOrigin origin;
  final String? courtId;

  /// Depth within the court's queue (0 = next up).
  final int queuePosition;
  final DateTime? actualStart;

  /// Start of the current pause, if any.
  final DateTime? pausedAt;

  /// Milliseconds accumulated across prior pauses.
  final int pausedTotalMs;

  /// Persisted playing time, when recorded at completion.
  final int? playedDurationMs;
  final int expectedDurationSec;
  final bool hasLockedAssignments;

  List<String> get playerIds => [...teamA, ...teamB];
  bool get isActive => status == MatchStatus.inProgress;
  bool get isOpen =>
      status != MatchStatus.completed && status != MatchStatus.cancelled;

  /// The only kind of match the engine may rewrite.
  bool get isAutoSuggestion =>
      origin == MatchOrigin.auto && status == MatchStatus.suggested;

  /// Protected: confirmed, ready, in-progress or manual.
  bool get isLocked => isOpen && !isAutoSuggestion;

  String get key => matchKey(teamA, teamB);
}

/// Canonical identity of a matchup: same players + same teams.
String matchKey(List<String> a, List<String> b) {
  final x = (List.of(a)..sort()).join(',');
  final y = (List.of(b)..sort()).join(',');
  return ([x, y]..sort()).join('|');
}

class SessionState {
  const SessionState({
    required this.players,
    required this.courts,
    this.matches = const [],
    this.defaultMatchDuration = const Duration(minutes: 15),
    this.version = 0,
  });

  final List<PlayerInfo> players;
  final List<Court> courts;
  final List<Match> matches;
  final Duration defaultMatchDuration;
  final int version;
}
