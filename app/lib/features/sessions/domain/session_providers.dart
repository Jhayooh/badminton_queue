import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../data/database_provider.dart';

final sessionRepositoryProvider = FutureProvider<SessionRepository>((
  ref,
) async {
  return SessionRepository(await ref.watch(databaseProvider.future));
}, retry: (_, _) => null);

final sessionsProvider = StreamProvider.autoDispose<List<Session>>((
  ref,
) async* {
  final repository = await ref.watch(sessionRepositoryProvider.future);
  yield* repository.watchSessions();
}, retry: (_, _) => null);

final sessionProvider = StreamProvider.autoDispose.family<Session?, String>((
  ref,
  id,
) async* {
  final repository = await ref.watch(sessionRepositoryProvider.future);
  yield* repository.watchSession(id);
}, retry: (_, _) => null);

final sessionStateProvider = StreamProvider.autoDispose
    .family<SessionState?, String>((ref, id) async* {
      final repository = await ref.watch(sessionRepositoryProvider.future);
      yield* repository.watchSessionState(id);
    }, retry: (_, _) => null);

final rosterProvider = StreamProvider.autoDispose
    .family<List<PlayerSession>, String>((ref, sessionId) async* {
      final repository = await ref.watch(sessionRepositoryProvider.future);
      yield* repository.watchRoster(sessionId);
    }, retry: (_, _) => null);

final sessionCommandsProvider = NotifierProvider<SessionCommands, void>(
  SessionCommands.new,
);

class SessionCommands extends Notifier<void> {
  static const _uuid = Uuid();

  @override
  void build() {}

  Future<void> save({
    required String name,
    required DateTime plannedStart,
    required DateTime plannedEnd,
    required int durationMinutes,
    Session? existing,
  }) async {
    final repository = await ref.read(sessionRepositoryProvider.future);
    final now = DateTime.now().toUtc();
    final details = SessionDetails(
      name: name.trim(),
      plannedStartAt: plannedStart.toUtc(),
      plannedEndAt: plannedEnd.toUtc(),
      defaultMatchDurationMinutes: durationMinutes,
      status: existing?.status ?? SessionStatus.planned,
      actualStartAt: _utcTime(existing?.actualStartAt),
      actualEndAt: _utcTime(existing?.actualEndAt),
    );
    final cmdId = _uuid.v4();
    if (existing == null) {
      await repository.createSession(
        cmdId: cmdId,
        sessionId: _uuid.v4(),
        details: details,
        now: now,
      );
    } else {
      await repository.updateSession(
        cmdId: cmdId,
        sessionId: existing.id,
        details: details,
        now: now,
      );
    }
  }

  Future<void> delete(String id) async {
    final repository = await ref.read(sessionRepositoryProvider.future);
    await repository.deleteSession(
      cmdId: _uuid.v4(),
      sessionId: id,
      now: DateTime.now().toUtc(),
    );
  }

  Future<void> addCourt(String sessionId, int number) async {
    final repository = await ref.read(sessionRepositoryProvider.future);
    await repository.addCourt(
      cmdId: _uuid.v4(),
      sessionId: sessionId,
      courtId: _uuid.v4(),
      number: number,
      now: DateTime.now().toUtc(),
    );
  }

  Future<void> addPlayer(String sessionId, String playerId) async {
    final repository = await ref.read(sessionRepositoryProvider.future);
    await repository.addPlayer(
      cmdId: _uuid.v4(),
      sessionId: sessionId,
      membershipId: _uuid.v4(),
      playerId: playerId,
      now: DateTime.now().toUtc(),
    );
  }

  Future<void> setAttendance(
    PlayerSession member,
    AttendanceStatus status,
  ) async {
    final repository = await ref.read(sessionRepositoryProvider.future);
    await repository.setPlayerStatus(
      cmdId: _uuid.v4(),
      sessionId: member.sessionId,
      membershipId: member.id,
      status: status,
      now: DateTime.now().toUtc(),
    );
  }

  Future<void> setExpectedDeparture(
    PlayerSession member,
    DateTime? departure,
  ) async {
    final repository = await ref.read(sessionRepositoryProvider.future);
    await repository.updateExpectedDeparture(
      cmdId: _uuid.v4(),
      sessionId: member.sessionId,
      membershipId: member.id,
      expectedDepartureAt: departure?.toUtc(),
      now: DateTime.now().toUtc(),
    );
  }

  DateTime? _utcTime(int? milliseconds) => milliseconds == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);
}
