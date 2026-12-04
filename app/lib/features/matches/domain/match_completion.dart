import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../sessions/domain/session_providers.dart';
import 'live_matches_provider.dart';

final matchCompletionProvider = NotifierProvider<MatchCompletion, Set<String>>(
  MatchCompletion.new,
);

class MatchCompletion extends Notifier<Set<String>> {
  static const _uuid = Uuid();

  @override
  Set<String> build() => const {};

  Future<void> complete(String sessionId, String matchId) async {
    if (state.contains(matchId)) return;
    state = {...state, matchId};
    try {
      final clock = ref.read(liveMatchClockProvider);
      final repository = await ref.read(sessionRepositoryProvider.future);
      await repository.completeMatch(
        cmdId: _uuid.v4(),
        sessionId: sessionId,
        matchId: matchId,
        now: clock().toUtc(),
      );
    } finally {
      if (ref.mounted) state = {...state}..remove(matchId);
    }
  }
}
