import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:drift/drift.dart' show Value;

Future<void> seedDashboardCourtsAndMatches(CourtQueueDatabase database) {
  return database.transaction(() async {
    for (final (id, number, operational) in [
      ('a-court', 2, true),
      ('z-court', 1, true),
      ('closed', 3, false),
    ]) {
      await database
          .into(database.courts)
          .insert(
            CourtsCompanion.insert(
              id: id,
              sessionId: 'session',
              number: number,
              isOperational: Value(operational),
            ),
          );
    }
    for (final (id, court, position, status, origin) in [
      ('z', 'z-court', 5, MatchStatus.confirmed, MatchOrigin.confirmed),
      ('other', 'a-court', 0, MatchStatus.ready, MatchOrigin.manual),
      ('a', 'z-court', 5, MatchStatus.ready, MatchOrigin.manual),
      ('start', 'z-court', 1, MatchStatus.confirmed, MatchOrigin.confirmed),
      ('suggested', 'z-court', 0, MatchStatus.suggested, MatchOrigin.auto),
      ('cancelled', 'z-court', 0, MatchStatus.cancelled, MatchOrigin.manual),
      ('unassigned', null, 0, MatchStatus.confirmed, MatchOrigin.manual),
    ]) {
      await database
          .into(database.matches)
          .insert(
            MatchesCompanion.insert(
              id: id,
              sessionId: 'session',
              courtId: Value(court),
              queuePosition: Value(position),
              status: status,
              origin: origin,
              expectedDurationSec: 900,
            ),
          );
    }
    for (var i = 0; i < 4; i++) {
      await database
          .into(database.players)
          .insert(
            PlayersCompanion.insert(
              id: 'player-$i',
              name: 'Player $i',
              skillLevel: 2,
            ),
          );
      await database
          .into(database.playerSessions)
          .insert(
            PlayerSessionsCompanion.insert(
              id: 'member-$i',
              sessionId: 'session',
              playerId: 'player-$i',
              status: AttendanceStatus.waiting,
            ),
          );
      await database
          .into(database.matchPlayers)
          .insert(
            MatchPlayersCompanion.insert(
              matchId: 'start',
              playerSessionId: 'member-$i',
              team: i < 2 ? MatchTeam.a : MatchTeam.b,
            ),
          );
    }
  });
}
