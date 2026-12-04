import 'package:badminton_queue/badminton_queue.dart';

final _seedMatrix = CompatibilityMatrix.seed();

/// Previews manual doubles using the same default rules as confirmation.
MatchValidation validateManualMatch(
  List<SkillLevel> teamA,
  List<SkillLevel> teamB, {
  CompatibilityMatrix? matrix,
}) => SkillCompatibilityValidator(
  matrix ?? _seedMatrix,
).validatePlayers(teamA, teamB);
