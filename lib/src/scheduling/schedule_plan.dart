import '../rules/compatibility_matrix.dart';
import '../models/session_state.dart';

class MatchProposal {
  const MatchProposal({
    required this.courtId,
    required this.queuePosition,
    required this.teamA,
    required this.teamB,
    required this.verdict,
    required this.cost,
    this.warnings = const [],
  });

  final String courtId;
  final int queuePosition;
  final List<String> teamA;
  final List<String> teamB;
  final Verdict verdict;
  final double cost;
  final List<String> warnings;

  bool get needsApproval => verdict == Verdict.needsApproval;
  String get key => matchKey(teamA, teamB);
}

enum PlanFlagKind { lockedMatchPlayerUnavailable, activeMatchPlayerUnavailable }

class PlanFlag {
  const PlanFlag({
    required this.kind,
    required this.matchId,
    required this.playerId,
    required this.message,
    this.replacementPlayerId,
  });

  final PlanFlagKind kind;
  final String matchId;
  final String playerId;
  final String message;

  /// Suggested replacement; organizer approves or rejects.
  final String? replacementPlayerId;
}

class SchedulePlan {
  const SchedulePlan({
    this.upserts = const [],
    this.removals = const [],
    this.flags = const [],
    this.explanations = const [],
  });

  /// New auto suggestions to write.
  final List<MatchProposal> upserts;

  /// Ids of existing auto suggestions to delete.
  final List<String> removals;
  final List<PlanFlag> flags;

  /// Why slots could not be filled, with alternatives.
  final List<String> explanations;

  bool get isEmpty =>
      upserts.isEmpty && removals.isEmpty && flags.isEmpty;
}
