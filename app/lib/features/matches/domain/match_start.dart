import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../sessions/domain/session_providers.dart';
import 'live_matches_provider.dart';
import 'match_write.dart';

enum MatchStartStatus { pending, failed }

final matchStartProvider =
    NotifierProvider<MatchStart, Map<String, MatchStartStatus>>(MatchStart.new);

class MatchStart extends Notifier<Map<String, MatchStartStatus>> {
  static const _uuid = Uuid();

  @override
  Map<String, MatchStartStatus> build() => const {};

  Future<void> start(String sessionId, String matchId) async {
    final writes = ref.read(matchWriteProvider.notifier);
    if (!writes.tryAcquire(matchId)) return;
    state = {...state, matchId: MatchStartStatus.pending};
    var failed = false;
    try {
      final clock = ref.read(liveMatchClockProvider);
      final repository = await ref.read(sessionRepositoryProvider.future);
      await repository.startMatch(
        cmdId: _uuid.v4(),
        sessionId: sessionId,
        matchId: matchId,
        now: clock().toUtc(),
      );
    } catch (_) {
      failed = true;
    } finally {
      if (ref.mounted) {
        state = failed
            ? {...state, matchId: MatchStartStatus.failed}
            : ({...state}..remove(matchId));
        writes.release(matchId);
      }
    }
  }
}
