import '../models/skill.dart';
import 'compatibility_matrix.dart';

class MatchValidation {
  const MatchValidation(this.verdict, this.reason);
  final Verdict verdict;
  final String reason;

  /// Usable automatically (no organizer approval needed).
  bool get isAllowed => verdict == Verdict.allowed;
  bool get needsApproval => verdict == Verdict.needsApproval;
  bool get isForbidden => verdict == Verdict.forbidden;
}

class SkillCompatibilityValidator {
  const SkillCompatibilityValidator(this.matrix);
  final CompatibilityMatrix matrix;

  MatchValidation validate(Team a, Team b) {
    final v = matrix.evaluate(a, b);
    final reason = switch (v) {
      Verdict.allowed => 'Allowed: ${a.key} vs ${b.key}',
      Verdict.needsApproval =>
        'Organizer approval needed: ${a.key} vs ${b.key}',
      Verdict.forbidden => !matrix.isTeamAllowed(a)
          ? 'Team ${a.key} is not allowed'
          : !matrix.isTeamAllowed(b)
              ? 'Team ${b.key} is not allowed'
              : 'Matchup ${a.key} vs ${b.key} is too unbalanced',
    };
    return MatchValidation(v, reason);
  }

  /// Enforces exactly two players per team, then validates skills.
  MatchValidation validatePlayers(
      List<SkillLevel> teamA, List<SkillLevel> teamB) {
    if (teamA.length != 2 || teamB.length != 2) {
      return const MatchValidation(
          Verdict.forbidden, 'A match needs exactly 2 players per team');
    }
    return validate(Team(teamA[0], teamA[1]), Team(teamB[0], teamB[1]));
  }
}
