import 'dart:convert';

import 'package:badminton_queue/badminton_queue.dart';

String encodeSchedulingConfig(SchedulingConfig config) {
  final weights = config.weights;
  return jsonEncode({
    'matrix': config.matrix.toJson(),
    'weights': {
      'strengthImbalance': weights.strengthImbalance,
      'gamesDeficit': weights.gamesDeficit,
      'waitTime': weights.waitTime,
      'consecutiveGames': weights.consecutiveGames,
      'repeatTeammate': weights.repeatTeammate,
      'repeatOpponent': weights.repeatOpponent,
      'playMinutesGap': weights.playMinutesGap,
      'departureRisk': weights.departureRisk,
      'needsApproval': weights.needsApproval,
      'keepExisting': weights.keepExisting,
    },
    'lookahead': config.lookahead,
    'candidateWindow': config.candidateWindow,
    'beamWidth': config.beamWidth,
    'catchUpCap': config.catchUpCap,
    'waitCapMinutes': config.waitCapMinutes,
    'allowNeedsApproval': config.allowNeedsApproval,
  });
}

SchedulingConfig decodeSchedulingConfig(String source) {
  try {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final parsed = CompatibilityMatrix.fromJson(
      json['matrix'] as Map<String, dynamic>,
    );
    final teamKeys = {
      for (final a in SkillLevel.values)
        for (final b in SkillLevel.values) Team(a, b).key,
    };
    if (parsed.maxStrengthDiff < 0 ||
        parsed.maxIntraTeamGap < 0 ||
        !teamKeys.containsAll(parsed.allowedTeamTypes) ||
        parsed.rules.any(
          (rule) =>
              !teamKeys.contains(rule.teamA) || !teamKeys.contains(rule.teamB),
        )) {
      throw const FormatException('Invalid compatibility matrix');
    }
    final weights = json['weights'] as Map<String, dynamic>;
    return SchedulingConfig(
      matrix: CompatibilityMatrix(
        allowedTeamTypes: Set.unmodifiable(parsed.allowedTeamTypes),
        rules: List.unmodifiable(parsed.rules),
        maxStrengthDiff: parsed.maxStrengthDiff,
        maxIntraTeamGap: parsed.maxIntraTeamGap,
      ),
      weights: FairnessWeights(
        strengthImbalance: _nonNegativeNumber(weights, 'strengthImbalance'),
        gamesDeficit: _nonNegativeNumber(weights, 'gamesDeficit'),
        waitTime: _nonNegativeNumber(weights, 'waitTime'),
        consecutiveGames: _nonNegativeNumber(weights, 'consecutiveGames'),
        repeatTeammate: _nonNegativeNumber(weights, 'repeatTeammate'),
        repeatOpponent: _nonNegativeNumber(weights, 'repeatOpponent'),
        playMinutesGap: _nonNegativeNumber(weights, 'playMinutesGap'),
        departureRisk: _nonNegativeNumber(weights, 'departureRisk'),
        needsApproval: _nonNegativeNumber(weights, 'needsApproval'),
        keepExisting: _nonNegativeNumber(weights, 'keepExisting'),
      ),
      lookahead: _integer(json, 'lookahead', 0),
      candidateWindow: _integer(json, 'candidateWindow', 4),
      beamWidth: _integer(json, 'beamWidth', 1),
      catchUpCap: _nonNegativeNumber(json, 'catchUpCap'),
      waitCapMinutes: _integer(json, 'waitCapMinutes', 0),
      allowNeedsApproval: json['allowNeedsApproval'] as bool,
    );
  } on TypeError {
    throw const FormatException(
      'Missing or incorrectly typed scheduling field',
    );
  } on ArgumentError {
    throw const FormatException('Invalid compatibility verdict');
  }
}

double _nonNegativeNumber(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! num || !value.isFinite || value < 0) {
    throw FormatException('Invalid scheduling value for $key');
  }
  return value.toDouble();
}

int _integer(Map<String, dynamic> json, String key, int minimum) {
  final value = json[key];
  if (value is! int || value < minimum) {
    throw FormatException('Invalid scheduling value for $key');
  }
  return value;
}
