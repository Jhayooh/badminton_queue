import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../sessions/domain/session_providers.dart';
import 'live_matches_provider.dart';

final manualMatchOptionsProvider = Provider.autoDispose
    .family<AsyncValue<ManualMatchOptions?>, String>((ref, sessionId) {
      return ref.watch(sessionStateProvider(sessionId)).whenData((session) {
        if (session == null) return null;
        final locked = {
          for (final match in session.matches)
            if (match.isLocked) ...match.playerIds,
        };
        return ManualMatchOptions(
          courts: Map.unmodifiable({
            for (final court in session.courts)
              if (court.isOperational) court.id: court.number,
          }),
          players: Map.unmodifiable({
            for (final player in session.players)
              if (player.isAvailable && !locked.contains(player.id))
                player.id: (name: player.name, skill: player.skill),
          }),
        );
      });
    });

class ManualMatchOptions {
  const ManualMatchOptions({required this.courts, required this.players});

  final Map<String, int> courts;
  final Map<String, ({String name, SkillLevel skill})> players;

  MatchValidation? preview(List<String?> slots) {
    if (slots.length != 4 ||
        slots.toSet().length != 4 ||
        !slots.every(players.containsKey)) {
      return null;
    }
    final skills = [for (final id in slots) players[id]!.skill];
    return validateManualMatch(skills.sublist(0, 2), skills.sublist(2));
  }

  bool canConfirm(String? court, MatchValidation? preview, String? approval) =>
      courts.containsKey(court) &&
      preview != null &&
      (preview.isAllowed ||
          (preview.needsApproval && approval == preview.reason));
}

final manualMatchCommandsProvider = NotifierProvider<ManualMatchCommands, void>(
  ManualMatchCommands.new,
);

class ManualMatchCommands extends Notifier<void> {
  static const _uuid = Uuid();

  @override
  void build() {}

  Future<void> confirm({
    required String sessionId,
    required String courtId,
    required List<String?> slots,
    required String? approval,
  }) async {
    final repository = await ref.read(sessionRepositoryProvider.future);
    final options = ref
        .read(manualMatchOptionsProvider(sessionId))
        .asData
        ?.value;
    final preview = options?.preview(slots);
    if (options == null || !options.canConfirm(courtId, preview, approval)) {
      throw StateError('The match selection is no longer eligible.');
    }
    final players = slots.cast<String>();
    await repository.confirmManualMatch(
      cmdId: _uuid.v4(),
      sessionId: sessionId,
      matchId: _uuid.v4(),
      courtId: courtId,
      teamA: players.sublist(0, 2),
      teamB: players.sublist(2),
      now: ref.read(liveMatchClockProvider)().toUtc(),
      organizerApproved: preview!.needsApproval,
    );
  }
}
