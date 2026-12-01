import '../models/session_state.dart';
import '../rules/compatibility_matrix.dart';
import '../rules/skill_compatibility_validator.dart';
import '../models/skill.dart';
import '../scoring/fairness_scoring_engine.dart';
import 'scheduling_config.dart';

class Candidate {
  Candidate(this.teamA, this.teamB, this.verdict, this.cost, this.key);
  final List<PlayerInfo> teamA;
  final List<PlayerInfo> teamB;
  final Verdict verdict;
  final double cost;
  final String key;
}

/// Deterministic, never random: enumerates combinations from the top-K
/// priority players, hard-filters by skill rules, then scores.
class MatchupGenerator {
  MatchupGenerator(this.config)
      : _validator = SkillCompatibilityValidator(config.matrix);

  final SchedulingConfig config;
  final SkillCompatibilityValidator _validator;

  static const _splits = [
    [0, 1, 2, 3],
    [0, 2, 1, 3],
    [0, 3, 1, 2],
  ];

  /// Valid candidates, best first. [preferKey] gets the hysteresis bonus.
  List<Candidate> generate({
    required List<PlayerInfo> pool,
    required FairnessScoringEngine scoring,
    required DateTime matchEnd,
    String? preferKey,
  }) {
    if (pool.length < 4) return const [];
    final sorted = [...pool]..sort((a, b) {
        final c = scoring.priority(b).compareTo(scoring.priority(a));
        return c != 0 ? c : a.id.compareTo(b.id);
      });
    var out = _search(sorted.take(config.candidateWindow).toList(), scoring,
        matchEnd, preferKey);
    if (out.isEmpty && sorted.length > config.candidateWindow) {
      out = _search(sorted.take(16).toList(), scoring, matchEnd, preferKey);
    }
    return out;
  }

  List<Candidate> _search(List<PlayerInfo> w, FairnessScoringEngine scoring,
      DateTime matchEnd, String? preferKey) {
    final out = <Candidate>[];
    for (var i = 0; i < w.length; i++) {
      for (var j = i + 1; j < w.length; j++) {
        for (var k = j + 1; k < w.length; k++) {
          for (var l = k + 1; l < w.length; l++) {
            final g = [w[i], w[j], w[k], w[l]];
            for (final s in _splits) {
              final a = [g[s[0]], g[s[1]]];
              final b = [g[s[2]], g[s[3]]];
              final v = _validator
                  .validate(Team(a[0].skill, a[1].skill),
                      Team(b[0].skill, b[1].skill))
                  .verdict;
              if (v == Verdict.forbidden) continue;
              if (v == Verdict.needsApproval && !config.allowNeedsApproval) {
                continue;
              }
              final key = matchKey(
                  a.map((p) => p.id).toList(), b.map((p) => p.id).toList());
              var c = scoring.cost(a, b, v, matchEnd);
              if (key == preferKey) c -= config.weights.keepExisting;
              out.add(Candidate(a, b, v, c, key));
            }
          }
        }
      }
    }
    out.sort((x, y) {
      final c = x.cost.compareTo(y.cost);
      return c != 0 ? c : x.key.compareTo(y.key);
    });
    return out;
  }
}
