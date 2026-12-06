import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../sessions/domain/session_providers.dart';
import 'live_matches_provider.dart';

final _schedulingConfigProvider = StreamProvider.autoDispose
    .family<SchedulingConfigSnapshot?, String>((ref, sessionId) async* {
      final repository = await ref.watch(sessionRepositoryProvider.future);
      yield* repository.watchSchedulingConfigSnapshot(sessionId);
    }, retry: (_, _) => null);

final manualMatchOptionsProvider = Provider.autoDispose
    .family<AsyncValue<ManualMatchOptions?>, String>((ref, sessionId) {
      final session = ref.watch(sessionStateProvider(sessionId));
      final config = ref.watch(_schedulingConfigProvider(sessionId));
      if (session case AsyncError(:final error, :final stackTrace)) {
        return AsyncError(error, stackTrace);
      }
      if (session is! AsyncData<SessionState?>) return const AsyncLoading();
      return config.whenData((snapshot) {
        final state = session.value;
        if (state == null || snapshot == null) return null;
        final locked = {
          for (final match in state.matches)
            if (match.isLocked) ...match.playerIds,
        };
        return ManualMatchOptions(
          matrix: snapshot.config.matrix,
          compatibilityRevision: snapshot.compatibilityRevision,
          courts: Map.unmodifiable({
            for (final court in state.courts)
              if (court.isOperational) court.id: court.number,
          }),
          players: Map.unmodifiable({
            for (final player in state.players)
              if (player.isAvailable && !locked.contains(player.id))
                player.id: (name: player.name, skill: player.skill),
          }),
        );
      });
    });

typedef ManualMatchPreview = ({
  MatchValidation validation,
  ManualMatchApproval lineup,
});

class ManualMatchOptions {
  const ManualMatchOptions({
    required this.courts,
    required this.players,
    required this.matrix,
    required this.compatibilityRevision,
  });

  final CompatibilityMatrix matrix;
  final int compatibilityRevision;
  final Map<String, int> courts;
  final Map<String, ({String name, SkillLevel skill})> players;

  ManualMatchPreview? preview(List<String?> slots) {
    if (slots.length != 4 ||
        slots.toSet().length != 4 ||
        !slots.every(players.containsKey)) {
      return null;
    }
    ManualMatchPlayer player(String id) =>
        (membershipId: id, skill: players[id]!.skill);
    final lineup = (
      teamA: (player(slots[0]!), player(slots[1]!)),
      teamB: (player(slots[2]!), player(slots[3]!)),
      compatibilityRevision: compatibilityRevision,
    );
    return (
      lineup: lineup,
      validation: validateManualMatch(
        [lineup.teamA.$1.skill, lineup.teamA.$2.skill],
        [lineup.teamB.$1.skill, lineup.teamB.$2.skill],
        matrix: matrix,
      ),
    );
  }

  bool canConfirm(
    String? court,
    ManualMatchPreview? preview,
    ManualMatchApproval? approval,
  ) =>
      courts.containsKey(court) &&
      preview != null &&
      (preview.validation.isAllowed ||
          (preview.validation.needsApproval && approval == preview.lineup));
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
    required ManualMatchApproval? approval,
  }) async {
    final repository = await ref.read(sessionRepositoryProvider.future);
    final options = ref
        .read(manualMatchOptionsProvider(sessionId))
        .asData
        ?.value;
    final preview = options?.preview(slots);
    if (approval != null &&
        (approval != preview?.lineup || !preview!.validation.needsApproval)) {
      throw StaleManualMatchApproval();
    }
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
      approval: approval,
    );
  }

  void retryOptions(String sessionId) {
    ref.invalidate(sessionStateProvider(sessionId));
    ref.invalidate(_schedulingConfigProvider(sessionId));
  }
}
