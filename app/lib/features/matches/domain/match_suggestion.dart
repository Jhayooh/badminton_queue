import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../sessions/domain/session_providers.dart';
import 'live_matches_provider.dart';
import 'match_write.dart';

final matchSuggestionProvider = NotifierProvider<MatchSuggestion, void>(
  MatchSuggestion.new,
);

class MatchSuggestion extends Notifier<void> {
  static const _uuid = Uuid();

  @override
  void build() {}

  Future<void> confirm(
    String sessionId,
    LiveMatchRow match, {
    required bool approved,
  }) async {
    final preview = match.suggestionPreview;
    final courtId = match.courtId;
    if (!match.isSuggested || preview == null || courtId == null) return;
    final writes = ref.read(matchWriteProvider.notifier);
    if (!writes.tryAcquire(match.id)) return;
    try {
      final clock = ref.read(liveMatchClockProvider);
      final repository = await ref.read(sessionRepositoryProvider.future);
      await repository.confirmSuggestion(
        cmdId: _uuid.v4(),
        sessionId: sessionId,
        matchId: match.id,
        courtId: courtId,
        reviewedLineup: preview.lineup,
        approved: approved,
        now: clock().toUtc(),
      );
    } finally {
      if (ref.mounted) writes.release(match.id);
    }
  }
}
