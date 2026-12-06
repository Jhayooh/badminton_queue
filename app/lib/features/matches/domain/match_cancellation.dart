import 'dart:async';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../sessions/domain/session_providers.dart';
import 'live_matches_provider.dart';
import 'match_write.dart';

enum MatchCancellationStatus { pending, failed }

final matchCancellationProvider =
    NotifierProvider<MatchCancellation, Map<String, MatchCancellationStatus>>(
      MatchCancellation.new,
    );

class MatchCancellation extends Notifier<Map<String, MatchCancellationStatus>> {
  static const _uuid = Uuid();

  @override
  Map<String, MatchCancellationStatus> build() => const {};

  Future<void> cancel(String sessionId, String matchId) async {
    final snapshot = sessionStateProvider(sessionId);
    bool canCancel(SessionState? session) =>
        session?.matches.any(
          (match) =>
              match.id == matchId &&
              (match.isActive ||
                  match.status == MatchStatus.confirmed ||
                  match.status == MatchStatus.ready),
        ) ??
        false;

    if (!canCancel(ref.read(snapshot).asData?.value)) return;
    final writes = ref.read(matchWriteProvider.notifier);
    if (!writes.tryAcquire(matchId)) return;
    state = {...state, matchId: MatchCancellationStatus.pending};

    final observed = Completer<void>();
    final subscription = ref.listen(snapshot, (_, next) {
      if (!observed.isCompleted &&
          (next.hasError || (next is AsyncData && !canCancel(next.value)))) {
        observed.complete();
      }
    });
    var failed = false;
    try {
      final clock = ref.read(liveMatchClockProvider);
      final repository = await ref.read(sessionRepositoryProvider.future);
      await repository.cancelMatch(
        cmdId: _uuid.v4(),
        sessionId: sessionId,
        matchId: matchId,
        now: clock().toUtc(),
      );
      if (ref.mounted) await observed.future;
    } catch (_) {
      failed = true;
    } finally {
      subscription.close();
      if (ref.mounted) {
        state = failed
            ? {...state, matchId: MatchCancellationStatus.failed}
            : ({...state}..remove(matchId));
        writes.release(matchId);
      }
    }
  }
}
