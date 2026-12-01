import '../models/skill.dart';

enum Verdict { allowed, needsApproval, forbidden }

/// Unordered rule between two team types (keys like "1-3").
class MatchupRule {
  const MatchupRule(this.teamA, this.teamB, this.verdict);

  factory MatchupRule.fromJson(Map<String, dynamic> j) => MatchupRule(
      j['teamA'] as String,
      j['teamB'] as String,
      Verdict.values.byName(j['verdict'] as String));

  final String teamA;
  final String teamB;
  final Verdict verdict;

  bool matches(Team x, Team y) =>
      (x.key == teamA && y.key == teamB) || (x.key == teamB && y.key == teamA);

  Map<String, dynamic> toJson() =>
      {'teamA': teamA, 'teamB': teamB, 'verdict': verdict.name};
}

/// Configurable compatibility data. Stored as JSON in `scheduling_config`.
class CompatibilityMatrix {
  const CompatibilityMatrix({
    required this.allowedTeamTypes,
    required this.rules,
    this.maxStrengthDiff = 1,
    this.maxIntraTeamGap = 2,
  });

  /// Seed: same-type matchups allowed (PRD rules 1 and 2), (1,3) vs (2,2)
  /// explicit exception. Teams with a gap above [maxIntraTeamGap] (e.g.
  /// Beginner+Advanced) are forbidden. Any other matchup needs approval when
  /// strength differs by <= [maxStrengthDiff], else forbidden.
  factory CompatibilityMatrix.seed() {
    final types = <String>{};
    for (final x in SkillLevel.values) {
      for (final y in SkillLevel.values) {
        if (x.score <= y.score) types.add(Team(x, y).key);
      }
    }
    return CompatibilityMatrix(
      allowedTeamTypes: types,
      rules: [
        for (final t in types) MatchupRule(t, t, Verdict.allowed),
        const MatchupRule('1-3', '2-2', Verdict.allowed),
      ],
    );
  }

  factory CompatibilityMatrix.fromJson(Map<String, dynamic> j) =>
      CompatibilityMatrix(
        allowedTeamTypes:
            (j['allowedTeamTypes'] as List).cast<String>().toSet(),
        rules: (j['rules'] as List)
            .map((e) => MatchupRule.fromJson(e as Map<String, dynamic>))
            .toList(),
        maxStrengthDiff: j['maxStrengthDiff'] as int,
        maxIntraTeamGap: j['maxIntraTeamGap'] as int,
      );

  final Set<String> allowedTeamTypes;
  final List<MatchupRule> rules;
  final int maxStrengthDiff;
  final int maxIntraTeamGap;

  bool isTeamAllowed(Team t) =>
      allowedTeamTypes.contains(t.key) && t.gap <= maxIntraTeamGap;

  /// Equal strength totals alone never make a matchup valid.
  Verdict evaluate(Team x, Team y) {
    if (!isTeamAllowed(x) || !isTeamAllowed(y)) return Verdict.forbidden;
    for (final r in rules) {
      if (r.matches(x, y)) return r.verdict;
    }
    return (x.strength - y.strength).abs() <= maxStrengthDiff
        ? Verdict.needsApproval
        : Verdict.forbidden;
  }

  Map<String, dynamic> toJson() => {
        'allowedTeamTypes': allowedTeamTypes.toList()..sort(),
        'rules': rules.map((r) => r.toJson()).toList(),
        'maxStrengthDiff': maxStrengthDiff,
        'maxIntraTeamGap': maxIntraTeamGap,
      };
}
