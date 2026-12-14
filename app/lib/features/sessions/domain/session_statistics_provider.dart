import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'session_providers.dart';

final sessionStatisticsProvider = Provider.autoDispose
    .family<AsyncValue<SessionStatistics?>, String>((ref, sessionId) {
      return ref.watch(sessionStateProvider(sessionId)).whenData((session) {
        if (session == null) return null;
        var completedMatches = 0;
        var playedMs = 0;
        final counts = <String?, int>{};
        for (final match in session.matches) {
          if (match.status != MatchStatus.completed) continue;
          completedMatches++;
          playedMs += match.playedDurationMs ?? 0;
          counts.update(match.courtId, (count) => count + 1, ifAbsent: () => 1);
        }
        final byCourt = <({int? courtNumber, int completedMatches})>[
          for (final court in session.courts)
            (
              courtNumber: court.number,
              completedMatches: counts.remove(court.id) ?? 0,
            ),
        ];
        if (counts.isNotEmpty) {
          byCourt.add((
            courtNumber: null,
            completedMatches: counts.values.fold(
              0,
              (sum, count) => sum + count,
            ),
          ));
        }
        return SessionStatistics(
          completedMatches: completedMatches,
          playedDuration: Duration(milliseconds: playedMs),
          byCourt: List.unmodifiable(byCourt),
        );
      });
    });

class SessionStatistics {
  const SessionStatistics({
    required this.completedMatches,
    required this.playedDuration,
    required this.byCourt,
  });

  final int completedMatches;
  final Duration playedDuration;
  final List<({int? courtNumber, int completedMatches})> byCourt;
}
