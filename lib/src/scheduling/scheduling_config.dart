import '../rules/compatibility_matrix.dart';

class FairnessWeights {
  const FairnessWeights({
    this.strengthImbalance = 3,
    this.gamesDeficit = 2,
    this.waitTime = 1,
    this.consecutiveGames = 1.5,
    this.repeatTeammate = 1,
    this.repeatOpponent = 0.5,
    this.playMinutesGap = 0.3,
    this.departureRisk = 2,
    this.needsApproval = 4,
    this.keepExisting = 1,
  });

  final double strengthImbalance;
  final double gamesDeficit;
  final double waitTime;
  final double consecutiveGames;
  final double repeatTeammate;
  final double repeatOpponent;
  final double playMinutesGap;
  final double departureRisk;

  /// Penalty for matchups that need organizer approval.
  final double needsApproval;

  /// Hysteresis: cost bonus for keeping an existing suggestion.
  final double keepExisting;
}

class SchedulingConfig {
  const SchedulingConfig({
    required this.matrix,
    this.weights = const FairnessWeights(),
    this.lookahead = 2,
    this.candidateWindow = 10,
    this.beamWidth = 3,
    this.catchUpCap = 3,
    this.waitCapMinutes = 30,
    this.allowNeedsApproval = true,
  });

  factory SchedulingConfig.seed() =>
      SchedulingConfig(matrix: CompatibilityMatrix.seed());

  final CompatibilityMatrix matrix;
  final FairnessWeights weights;

  /// Open suggestion slots per court.
  final int lookahead;

  /// Top-K players (by priority) searched for combinations.
  final int candidateWindow;
  final int beamWidth;

  /// Max games-deficit credit, so late arrivers get priority without
  /// monopolizing courts.
  final double catchUpCap;
  final int waitCapMinutes;
  final bool allowNeedsApproval;
}
