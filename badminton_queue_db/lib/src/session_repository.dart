import 'package:badminton_queue/badminton_queue.dart';
import 'package:drift/drift.dart';

import '../badminton_queue_db.dart' hide SessionState;
import 'applied_commands.dart';

class SessionRepository {
  const SessionRepository(this._db);

  final CourtQueueDatabase _db;

  Stream<List<Session>> watchSessions() =>
      (_db.select(_db.sessions)
            ..where((row) => row.deletedAt.isNull())
            ..orderBy([
              (row) => OrderingTerm.desc(row.plannedStartAt),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .watch();

  Stream<Session?> watchSession(String sessionId) =>
      _session(sessionId).watchSingleOrNull();

  /// Watches one consistent snapshot across session, attendance and profiles.
  /// Missing and soft-deleted sessions emit null. Roster order is by membership
  /// ID, which is also the engine's player identity within the session.
  ///
  /// This projection supplies the roster. Courts, matches and game history
  /// still use the engine's empty and zero defaults.
  Stream<SessionState?> watchSessionState(String sessionId) {
    final sessions = _db.sessions;
    final members = _db.playerSessions;
    final players = _db.players;
    final query = _session(sessionId).join([
      leftOuterJoin(
        members,
        members.sessionId.equalsExp(sessions.id) & members.removedAt.isNull(),
      ),
      leftOuterJoin(players, players.id.equalsExp(members.playerId)),
    ])..orderBy([OrderingTerm.asc(members.id)]);

    return query.watch().map((rows) {
      if (rows.isEmpty) return null;
      final session = rows.first.readTable(sessions);
      return SessionState(
        players: List.unmodifiable([
          for (final row in rows)
            if (row.readTableOrNull(members) case final member?)
              _mapPlayer(member, row.readTable(players)),
        ]),
        courts: const [],
        defaultMatchDuration: Duration(
          minutes: session.defaultMatchDurationMinutes,
        ),
      );
    });
  }

  PlayerInfo _mapPlayer(PlayerSession member, Player player) => PlayerInfo(
    id: member.id,
    name: player.name,
    skill: SkillLevel.fromScore(player.skillLevel),
    status: switch (member.status) {
      AttendanceStatus.expected => PlayerStatus.expected,
      AttendanceStatus.present => PlayerStatus.present,
      AttendanceStatus.waiting => PlayerStatus.waiting,
      AttendanceStatus.playing => PlayerStatus.playing,
      AttendanceStatus.onBreak => PlayerStatus.temporarilyUnavailable,
      AttendanceStatus.departed => PlayerStatus.departed,
    },
    waitingSince: _utcTime(member.waitingSince),
    expectedDeparture: _utcTime(member.expectedDepartureAt),
  );

  DateTime? _utcTime(int? milliseconds) => milliseconds == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);

  /// Reads retained memberships, including those of a deleted session.
  /// Set [includeRemoved] to include players removed from the roster.
  Stream<List<PlayerSession>> watchRoster(
    String sessionId, {
    bool includeRemoved = false,
  }) {
    final query = _db.select(_db.playerSessions)
      ..where((row) {
        final inSession = row.sessionId.equals(sessionId);
        return includeRemoved ? inSession : inSession & row.removedAt.isNull();
      })
      ..orderBy([(row) => OrderingTerm.asc(row.id)]);
    return query.watch();
  }

  Future<void> createSession({
    required String cmdId,
    required String sessionId,
    required SessionDetails details,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.createSession,
    now,
    () async {
      await _db
          .into(_db.sessions)
          .insert(_details(details).copyWith(id: Value(sessionId)));
    },
  );

  Future<void> updateSession({
    required String cmdId,
    required String sessionId,
    required SessionDetails details,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.updateSession,
    now,
    () async {
      await _writeSession(sessionId, _details(details));
    },
  );

  Future<void> deleteSession({
    required String cmdId,
    required String sessionId,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.deleteSession,
    now,
    () async {
      await _writeSession(
        sessionId,
        SessionsCompanion(deletedAt: Value(now.millisecondsSinceEpoch)),
      );
    },
  );

  /// Restores a removed membership with its original ID and attendance history.
  Future<void> addPlayer({
    required String cmdId,
    required String sessionId,
    required String membershipId,
    required String playerId,
    required DateTime now,
    DateTime? expectedArrivalAt,
    DateTime? expectedDepartureAt,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.addPlayer,
    now,
    () async {
      final memberships = _db.playerSessions;
      final existing =
          await (_db.select(memberships)..where(
                (row) =>
                    row.sessionId.equals(sessionId) &
                    row.playerId.equals(playerId),
              ))
              .getSingleOrNull();
      final timing = _expectedTimes(expectedArrivalAt, expectedDepartureAt);
      if (existing == null) {
        await _db
            .into(memberships)
            .insert(
              timing.copyWith(
                id: Value(membershipId),
                sessionId: Value(sessionId),
                playerId: Value(playerId),
                status: const Value(AttendanceStatus.expected),
              ),
            );
      } else {
        if (existing.removedAt == null) {
          throw StateError('Player $playerId is already on the roster');
        }
        await _writeMember(
          sessionId,
          existing.id,
          timing.copyWith(
            status: const Value(AttendanceStatus.expected),
            removedAt: const Value(null),
            waitingSince: const Value(null),
          ),
        );
      }
    },
  );

  Future<void> updateExpectedTimes({
    required String cmdId,
    required String sessionId,
    required String membershipId,
    required DateTime now,
    DateTime? expectedArrivalAt,
    DateTime? expectedDepartureAt,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.updateExpectedTimes,
    now,
    () async {
      await _requireMember(sessionId, membershipId);
      await _writeMember(
        sessionId,
        membershipId,
        _expectedTimes(expectedArrivalAt, expectedDepartureAt),
      );
    },
  );

  /// Sets or clears expected departure while preserving the stored arrival.
  Future<void> updateExpectedDeparture({
    required String cmdId,
    required String sessionId,
    required String membershipId,
    required DateTime? expectedDepartureAt,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.updateExpectedTimes,
    now,
    () async {
      await _requireMember(sessionId, membershipId);
      await _writeMember(
        sessionId,
        membershipId,
        PlayerSessionsCompanion(
          expectedDepartureAt: Value(
            expectedDepartureAt?.millisecondsSinceEpoch,
          ),
        ),
      );
    },
  );

  Future<void> setPlayerStatus({
    required String cmdId,
    required String sessionId,
    required String membershipId,
    required AttendanceStatus status,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.setPlayerStatus,
    now,
    () async {
      final member = await _requireMember(sessionId, membershipId);
      final at = now.millisecondsSinceEpoch;
      await _writeMember(
        sessionId,
        membershipId,
        PlayerSessionsCompanion(
          status: Value(status),
          everPresent: Value(member.everPresent || status.isPresent),
          actualArrivalAt: Value(
            member.actualArrivalAt ?? (status.isPresent ? at : null),
          ),
          actualDepartureAt:
              status == AttendanceStatus.departed &&
                  member.status != AttendanceStatus.departed
              ? Value(at)
              : const Value.absent(),
          waitingSince: Value(
            status.isWaiting ? member.waitingSince ?? at : null,
          ),
        ),
      );
    },
  );

  Future<void> removePlayer({
    required String cmdId,
    required String sessionId,
    required String membershipId,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.removePlayer,
    now,
    () async {
      await _requireMember(sessionId, membershipId);
      await _writeMember(
        sessionId,
        membershipId,
        PlayerSessionsCompanion(
          removedAt: Value(now.millisecondsSinceEpoch),
          waitingSince: const Value(null),
        ),
      );
    },
  );

  /// Starts a previously confirmed doubles match using its stored assignments.
  Future<void> startMatch({
    required String cmdId,
    required String sessionId,
    required String matchId,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.startMatch,
    now,
    () async {
      if (!now.isUtc) {
        throw ArgumentError.value(now, 'now', 'Must be UTC');
      }

      final matches = _db.matches;
      final match =
          await (_db.select(matches)..where(
                (row) =>
                    row.id.equals(matchId) & row.sessionId.equals(sessionId),
              ))
              .getSingleOrNull();
      if (match == null ||
          (match.status != MatchStatus.confirmed &&
              match.status != MatchStatus.ready)) {
        throw StateError('Match $matchId must be confirmed or ready');
      }

      final courtId = match.courtId;
      final court = courtId == null
          ? null
          : await (_db.select(_db.courts)..where(
                  (row) =>
                      row.id.equals(courtId) & row.sessionId.equals(sessionId),
                ))
                .getSingleOrNull();
      if (court == null || !court.isOperational) {
        throw StateError('Match $matchId requires an operational court');
      }

      final assignments = _db.matchPlayers;
      final roster = await (_db.select(
        assignments,
      )..where((row) => row.matchId.equals(matchId))).get();
      // The assignment primary key guarantees distinct members within a match.
      if (roster.length != 4 ||
          roster.where((assignment) => assignment.team == MatchTeam.a).length !=
              2) {
        throw StateError('Match $matchId requires two teams of two');
      }
      final memberIds = roster.map((assignment) => assignment.playerSessionId);
      final members = _db.playerSessions;
      final eligible =
          await (_db.select(members)..where(
                (row) =>
                    row.id.isIn(memberIds) &
                    row.sessionId.equals(sessionId) &
                    row.removedAt.isNull(),
              ))
              .get();
      if (eligible.length != 4 ||
          eligible.any((member) => !member.status.isWaiting)) {
        throw StateError(
          'Match $matchId requires four present or waiting players',
        );
      }

      await (_db.update(matches)..where((row) => row.id.equals(matchId))).write(
        MatchesCompanion(
          status: const Value(MatchStatus.inProgress),
          actualStartAt: Value(now.millisecondsSinceEpoch),
        ),
      );
      await (_db.update(assignments)
            ..where((row) => row.matchId.equals(matchId)))
          .write(const MatchPlayersCompanion(isLocked: Value(true)));
      await (_db.update(members)..where((row) => row.id.isIn(memberIds))).write(
        const PlayerSessionsCompanion(
          status: Value(AttendanceStatus.playing),
          waitingSince: Value(null),
        ),
      );
    },
  );

  /// Completes a live doubles match. The completion event carries the match
  /// ID and end time; its retained match row identifies the freed court.
  Future<void> completeMatch({
    required String cmdId,
    required String sessionId,
    required String matchId,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.completeMatch,
    now,
    () async {
      if (!now.isUtc) {
        throw ArgumentError.value(now, 'now', 'Must be UTC');
      }

      final matches = _db.matches;
      final matchQuery = _db.select(matches)
        ..where(
          (row) => row.id.equals(matchId) & row.sessionId.equals(sessionId),
        );
      final match = await matchQuery.getSingleOrNull();
      if (match == null || match.status != MatchStatus.inProgress) {
        throw StateError('Match $matchId must be in progress');
      }

      final end = now.millisecondsSinceEpoch;
      final start = match.actualStartAt;
      final playUntil = match.pausedAt ?? end;
      final paused = match.pausedTotalMs;
      if (start == null ||
          match.actualEndAt != null ||
          playUntil < start ||
          playUntil > end ||
          paused < 0 ||
          paused > playUntil - start) {
        throw StateError('Match $matchId has invalid completion timestamps');
      }

      final assignments = _db.matchPlayers;
      final roster = await (_db.select(
        assignments,
      )..where((row) => row.matchId.equals(matchId))).get();
      if (roster.length != 4 ||
          roster.where((row) => row.team == MatchTeam.a).length != 2 ||
          roster.any((row) => !row.isLocked)) {
        throw StateError('Match $matchId requires two locked teams of two');
      }
      final memberIds = roster.map((row) => row.playerSessionId);
      final members = _db.playerSessions;
      final inMatch =
          members.id.isIn(memberIds) & members.sessionId.equals(sessionId);
      if ((await (_db.select(members)..where((_) => inMatch)).get()).length !=
          4) {
        throw StateError(
          'Match $matchId requires four members of session $sessionId',
        );
      }

      await (_db.update(matches)..where((row) => row.id.equals(matchId))).write(
        MatchesCompanion(
          status: const Value(MatchStatus.completed),
          actualEndAt: Value(end),
          playedDurationMs: Value(playUntil - start - paused),
          pausedAt: const Value(null),
          pausedTotalMs: Value(paused + (end - playUntil)),
        ),
      );
      await _db.batch((batch) {
        batch.insertAll(_db.playerGameHistory, [
          for (final assignment in roster)
            PlayerGameHistoryCompanion.insert(
              matchId: matchId,
              playerSessionId: assignment.playerSessionId,
              team: assignment.team,
            ),
        ]);
      });
      await (_db.update(assignments)
            ..where((row) => row.matchId.equals(matchId)))
          .write(const MatchPlayersCompanion(isLocked: Value(false)));
      // Preserve attendance changes recorded while the match was in progress.
      await (_db.update(members)..where(
            (row) => inMatch & row.status.equalsValue(AttendanceStatus.playing),
          ))
          .write(
            PlayerSessionsCompanion(
              status: const Value(AttendanceStatus.waiting),
              waitingSince: Value(end),
            ),
          );
    },
    eventMatchId: matchId,
  );

  SimpleSelectStatement<$SessionsTable, Session> _session(String id) =>
      _db.select(_db.sessions)
        ..where((row) => row.id.equals(id) & row.deletedAt.isNull());

  Future<void> _writeSession(String id, SessionsCompanion changes) async {
    await (_db.update(
      _db.sessions,
    )..where((row) => row.id.equals(id))).write(changes);
  }

  Future<PlayerSession> _requireMember(String sessionId, String id) async {
    final row =
        await (_db.select(_db.playerSessions)..where(
              (row) =>
                  row.sessionId.equals(sessionId) &
                  row.id.equals(id) &
                  row.removedAt.isNull(),
            ))
            .getSingleOrNull();
    if (row == null) {
      throw StateError('Membership $id is missing from session $sessionId');
    }
    return row;
  }

  Future<void> _writeMember(
    String sessionId,
    String id,
    PlayerSessionsCompanion changes,
  ) async {
    await (_db.update(_db.playerSessions)
          ..where((row) => row.sessionId.equals(sessionId) & row.id.equals(id)))
        .write(changes);
  }

  Future<void> _runCommand(
    String cmdId,
    String sessionId,
    SessionCommandKind kind,
    DateTime now,
    Future<void> Function() action, {
    String? eventMatchId,
  }) => _db.transaction(() async {
    if (!await claimCommand(_db, cmdId)) return;

    if (kind != SessionCommandKind.createSession) {
      final session = await _session(sessionId).getSingleOrNull();
      if (session == null) {
        throw StateError('Session $sessionId does not exist');
      }
      if (kind == SessionCommandKind.startMatch &&
          session.status != SessionStatus.active) {
        throw StateError('Session $sessionId is not active');
      }
      await action();
      await _writeSession(
        sessionId,
        SessionsCompanion(version: Value(session.version + 1)),
      );
    } else {
      await action();
    }

    await _db
        .into(_db.sessionEvents)
        .insert(
          SessionEventsCompanion.insert(
            cmdId: cmdId,
            sessionId: sessionId,
            kind: kind,
            occurredAt: now.millisecondsSinceEpoch,
            matchId: Value.absentIfNull(eventMatchId),
          ),
        );
  });

  SessionsCompanion _details(SessionDetails details) => SessionsCompanion(
    name: Value(details.name),
    status: Value(details.status),
    plannedStartAt: Value(details.plannedStartAt.millisecondsSinceEpoch),
    plannedEndAt: Value(details.plannedEndAt.millisecondsSinceEpoch),
    actualStartAt: Value(details.actualStartAt?.millisecondsSinceEpoch),
    actualEndAt: Value(details.actualEndAt?.millisecondsSinceEpoch),
    defaultMatchDurationMinutes: Value(details.defaultMatchDurationMinutes),
  );

  PlayerSessionsCompanion _expectedTimes(
    DateTime? arrival,
    DateTime? departure,
  ) => PlayerSessionsCompanion(
    expectedArrivalAt: Value(arrival?.millisecondsSinceEpoch),
    expectedDepartureAt: Value(departure?.millisecondsSinceEpoch),
  );
}
