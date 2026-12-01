import 'dart:math';

import '../models/session_state.dart';
import '../rules/compatibility_matrix.dart';
import '../scheduling/scheduling_config.dart';

/// Scores players and candidate matchups. Lower cost = better.
/// Averages are taken only over players still in the session.
class FairnessScoringEngine {
  FairnessScoringEngine._(this.now, this.config, this._avgGames, this._avgMinutes);

  factory FairnessScoringEngine(
      Iterable<PlayerInfo> sessionPlayers, DateTime now, SchedulingConfig config) {
    final list = sessionPlayers.toList();
    double avg(num Function(PlayerInfo) f) => list.isEmpty
        ? 0
        : list.fold<double>(0, (s, p) => s + f(p)) / list.length;
    return FairnessScoringEngine._(
        now, config, avg((p) => p.completedGames), avg((p) => p.playMinutes));
  }

  final DateTime now;
  final SchedulingConfig config;
  final double _avgGames;
  final double _avgMinutes;

  FairnessWeights get _w => config.weights;

  /// Higher = should play sooner.
  double priority(PlayerInfo p) {
    final deficit = (_avgGames - p.completedGames)
        .clamp(-config.catchUpCap, config.catchUpCap)
        .toDouble();
    final waited = p.waitingSince == null
        ? 0
        : min(now.difference(p.waitingSince!).inMinutes, config.waitCapMinutes);
    return _w.gamesDeficit * deficit +
        _w.waitTime * (waited / 10.0) -
        _w.consecutiveGames * p.consecutiveGames;
  }

  bool atRisk(PlayerInfo p, DateTime matchEnd) =>
      p.expectedDeparture != null && matchEnd.isAfter(p.expectedDeparture!);

  double cost(List<PlayerInfo> a, List<PlayerInfo> b, Verdict verdict,
      DateTime matchEnd) {
    final all = [...a, ...b];
    final sa = a[0].skill.score + a[1].skill.score;
    final sb = b[0].skill.score + b[1].skill.score;
    var c = _w.strengthImbalance * ((sa - sb).abs() / 6.0);
    if (verdict == Verdict.needsApproval) c += _w.needsApproval;
    c -= all.fold<double>(0, (s, p) => s + priority(p)) / 4;

    int tm(PlayerInfo x, PlayerInfo y) => min(x.teammateCounts[y.id] ?? 0, 3);
    int op(PlayerInfo x, PlayerInfo y) => min(x.opponentCounts[y.id] ?? 0, 3);
    c += _w.repeatTeammate * (tm(a[0], a[1]) + tm(b[0], b[1]));
    for (final x in a) {
      for (final y in b) {
        c += _w.repeatOpponent * op(x, y);
      }
    }
    c += _w.playMinutesGap *
        all.fold<double>(0, (s, p) => s + max(0, p.playMinutes - _avgMinutes)) /
        30 /
        4;
    c += _w.departureRisk * all.where((p) => atRisk(p, matchEnd)).length;
    return c;
  }
}
