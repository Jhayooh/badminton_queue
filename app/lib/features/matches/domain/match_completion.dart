import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../sessions/domain/session_providers.dart';
import 'live_matches_provider.dart';
import 'match_write.dart';

final matchCompletionProvider = NotifierProvider<MatchCompletion, Set<String>>(
  MatchCompletion.new,
);

enum MatchCompletionResult { alreadyPending, completed, refillFailed }

class MatchCompletion extends Notifier<Set<String>> {
  static const _uuid = Uuid();

  @override
  Set<String> build() => const {};

  Future<MatchCompletionResult> complete(
    String sessionId,
    String matchId,
  ) async {
    final writes = ref.read(matchWriteProvider.notifier);
    if (!writes.tryAcquire(matchId))
      return MatchCompletionResult.alreadyPending;
    state = {...state, matchId};
    try {
      final clock = ref.read(liveMatchClockProvider);
      final repository = await ref.read(sessionRepositoryProvider.future);
      final cmdId = _uuid.v4();
      final now = clock().toUtc();
      await repository.completeMatch(
        cmdId: cmdId,
        sessionId: sessionId,
        matchId: matchId,
        now: now,
      );
      try {
        await repository.refillFreedCourt(
          sessionId: sessionId,
          completionCmdId: cmdId,
          now: now,
        );
      } catch (_) {
        return MatchCompletionResult.refillFailed;
      }
      return MatchCompletionResult.completed;
    } finally {
      if (ref.mounted) {
        state = {...state}..remove(matchId);
        writes.release(matchId);
      }
    }
  }
}

enum MatchPauseStatus { pending, failed }

final matchPauseProvider =
    NotifierProvider<MatchPause, Map<String, MatchPauseStatus>>(MatchPause.new);

class MatchPause extends Notifier<Map<String, MatchPauseStatus>> {
  static const _uuid = Uuid();

  @override
  Map<String, MatchPauseStatus> build() => const {};

  Future<void> setPaused(
    String sessionId,
    String matchId, {
    required bool pause,
  }) async {
    final snapshot = sessionStateProvider(sessionId);
    final match = ref
        .read(snapshot)
        .asData
        ?.value
        ?.matches
        .where((match) => match.id == matchId && match.isActive)
        .firstOrNull;
    if (match == null || (match.pausedAt != null) == pause) return;

    final writes = ref.read(matchWriteProvider.notifier);
    if (!writes.tryAcquire(matchId)) return;
    state = {...state, matchId: MatchPauseStatus.pending};
    final observed = Completer<void>();
    final subscription = ref.listen(snapshot, (_, next) {
      final current = next.asData?.value?.matches
          .where((match) => match.id == matchId && match.isActive)
          .firstOrNull;
      if (!observed.isCompleted &&
          (next.hasError ||
              (next is AsyncData &&
                  (current == null || (current.pausedAt != null) == pause)))) {
        observed.complete();
      }
    });
    var failed = false;
    try {
      final clock = ref.read(liveMatchClockProvider);
      final repository = await ref.read(sessionRepositoryProvider.future);
      final command = pause ? repository.pauseMatch : repository.resumeMatch;
      await command(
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
            ? {...state, matchId: MatchPauseStatus.failed}
            : ({...state}..remove(matchId));
        writes.release(matchId);
      }
    }
  }
}
