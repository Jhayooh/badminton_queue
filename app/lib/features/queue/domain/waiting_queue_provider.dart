import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sessions/domain/session_providers.dart';

final waitingQueueProvider = Provider.autoDispose
    .family<AsyncValue<List<WaitingPlayer>?>, String>((ref, sessionId) {
      return ref.watch(sessionStateProvider(sessionId)).whenData((session) {
        if (session == null) return null;
        final players =
            session.players.where((player) => player.isAvailable).toList()
              ..sort((a, b) {
                final aStart = a.waitingSince;
                final bStart = b.waitingSince;
                if (aStart == null && bStart != null) return 1;
                if (aStart != null && bStart == null) return -1;
                final byStart = aStart == null ? 0 : aStart.compareTo(bStart!);
                return byStart == 0 ? a.id.compareTo(b.id) : byStart;
              });
        return List<WaitingPlayer>.unmodifiable(
          players.map(
            (player) => WaitingPlayer(
              id: player.id,
              name: player.name,
              skill: player.skill.score,
              attendance: player.status.name,
              waitingSince: player.waitingSince,
              expectedDeparture: player.expectedDeparture,
            ),
          ),
        );
      });
    });

class WaitingPlayer {
  const WaitingPlayer({
    required this.id,
    required this.name,
    required this.skill,
    required this.attendance,
    required this.waitingSince,
    required this.expectedDeparture,
  });

  final String id;
  final String name;
  final int skill;
  final String attendance;
  final DateTime? waitingSince;
  final DateTime? expectedDeparture;

  Duration? elapsedWait(DateTime now) {
    final start = waitingSince;
    if (start == null) return null;
    final elapsed = now.difference(start);
    return elapsed.isNegative ? Duration.zero : elapsed;
  }
}
