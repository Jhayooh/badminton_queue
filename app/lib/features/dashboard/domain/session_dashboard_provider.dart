import 'package:badminton_queue_db/badminton_queue_db.dart' show MatchStatus;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../matches/domain/live_matches_provider.dart';
import '../../queue/domain/waiting_queue_provider.dart';
import '../../sessions/domain/session_providers.dart';

/// Loading and errors follow the session stream. Null means no such session.
final sessionDashboardProvider = Provider.autoDispose
    .family<AsyncValue<SessionDashboard?>, String>((ref, sessionId) {
      return ref.watch(sessionStateProvider(sessionId)).whenData((session) {
        if (session == null) return null;

        final courts = session.courts.toList()
          ..sort((a, b) {
            final byNumber = a.number.compareTo(b.number);
            return byNumber == 0 ? a.id.compareTo(b.id) : byNumber;
          });
        final waitingPlayers = ref.watch(waitingQueueProvider(sessionId));
        final liveMatches = session.matches.any((match) => match.isActive)
            ? ref.watch(liveMatchesProvider(sessionId)).requireValue!
            : const <LiveMatchRow>[];
        final activeByCourt = {
          for (final row in liveMatches)
            if (!row.isConfirmed && !row.isSuggested) row.courtId: row,
        };
        final names = {
          for (final player in session.players) player.id: player.name,
        };
        final activeMatches = {
          for (final match in session.matches)
            if (match.isActive) match.id: match,
        };
        List<CourtPlayer> roster(List<String> ids) => List.unmodifiable([
          for (final id in ids) (id: id, name: names[id] ?? 'Unknown player'),
        ]);

        String teamNames(List<String> ids) => ids.isEmpty
            ? 'Unavailable'
            : ids.map((id) => names[id] ?? 'Unknown player').join(' & ');

        final upcoming =
            session.matches
                .where((match) => match.isOpen && !match.isActive)
                .toList()
              ..sort((a, b) {
                final byPosition = a.queuePosition.compareTo(b.queuePosition);
                return byPosition == 0 ? a.id.compareTo(b.id) : byPosition;
              });
        final upcomingByCourt = <String, List<UpcomingCourtMatch>>{};
        for (final match in upcoming) {
          if (match.courtId case final courtId?) {
            upcomingByCourt
                .putIfAbsent(courtId, () => [])
                .add(
                  UpcomingCourtMatch(
                    id: match.id,
                    teamA: teamNames(match.teamA),
                    teamB: teamNames(match.teamB),
                    status: match.status,
                    canReorder:
                        match.isAutoSuggestion && !match.hasLockedAssignments,
                    isAutomaticSuggestion: match.isAutoSuggestion,
                  ),
                );
          }
        }

        return SessionDashboard(
          version: session.version,
          courts: List.unmodifiable([
            for (final court in courts)
              CourtDashboard(
                id: court.id,
                number: court.number,
                isOperational: court.isOperational,
                activeMatch: activeByCourt[court.id],
                teamAPlayers: roster(
                  activeMatches[activeByCourt[court.id]?.id]?.teamA ?? const [],
                ),
                teamBPlayers: roster(
                  activeMatches[activeByCourt[court.id]?.id]?.teamB ?? const [],
                ),
                upcomingMatches: List.unmodifiable(
                  upcomingByCourt[court.id] ?? const [],
                ),
              ),
          ]),
          waitingPlayers: waitingPlayers.requireValue!,
        );
      });
    });

class SessionDashboard {
  const SessionDashboard({
    required this.courts,
    required this.waitingPlayers,
    this.version = 0,
  });

  final int version;
  final List<CourtDashboard> courts;
  final List<WaitingPlayer> waitingPlayers;
}

typedef CourtPlayer = ({String id, String name});

class CourtDashboard {
  const CourtDashboard({
    required this.id,
    required this.number,
    required this.isOperational,
    required this.activeMatch,
    required this.upcomingMatches,
    this.teamAPlayers = const [],
    this.teamBPlayers = const [],
  });

  final String id;
  final int number;
  final bool isOperational;
  final LiveMatchRow? activeMatch;
  final List<UpcomingCourtMatch> upcomingMatches;
  final List<CourtPlayer> teamAPlayers;
  final List<CourtPlayer> teamBPlayers;

  bool get isAvailable => isOperational && activeMatch == null;
}

class UpcomingCourtMatch {
  const UpcomingCourtMatch({
    required this.id,
    required this.teamA,
    required this.teamB,
    required this.status,
    this.canReorder = false,
    this.isAutomaticSuggestion = false,
  });

  final String id;
  final String teamA;
  final String teamB;
  final MatchStatus status;
  final bool canReorder;
  final bool isAutomaticSuggestion;
}
