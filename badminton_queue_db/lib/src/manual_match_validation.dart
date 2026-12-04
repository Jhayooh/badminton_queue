import 'package:badminton_queue/badminton_queue.dart';

final _seedMatrix = CompatibilityMatrix.seed();

typedef ManualMatchPlayer = ({String membershipId, SkillLevel skill});

/// The individual skills and membership IDs in each approved team.
typedef ManualMatchApproval = ({
  (ManualMatchPlayer, ManualMatchPlayer) teamA,
  (ManualMatchPlayer, ManualMatchPlayer) teamB,
});

class StaleManualMatchApproval extends StateError {
  StaleManualMatchApproval()
    : super('The matchup changed. Review it and approve it again if required.');
}

/// Previews manual doubles using the same default rules as confirmation.
MatchValidation validateManualMatch(
  List<SkillLevel> teamA,
  List<SkillLevel> teamB, {
  CompatibilityMatrix? matrix,
}) => SkillCompatibilityValidator(
  matrix ?? _seedMatrix,
).validatePlayers(teamA, teamB);
