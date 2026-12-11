import 'dart:async';

import 'package:badminton_queue_db/badminton_queue_db.dart';
// ignore: deprecated_member_use
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sessions/domain/session_providers.dart';
import 'manual_match.dart';

final liveMatchClockProvider = Provider<DateTime Function()>(
  (ref) =>
      () => DateTime.now().toUtc(),
);

bool _appIsForeground(AppLifecycleState? state) =>
    state == null ||
    state == AppLifecycleState.resumed ||
    state == AppLifecycleState.inactive;

final _liveMatchNowProvider = StreamProvider.autoDispose<DateTime>((ref) {
  final clock = ref.watch(liveMatchClockProvider);
  final binding = WidgetsBinding.instance;
  final samples = StreamController<DateTime>();
  Timer? timer;

  void stop() {
    timer?.cancel();
    timer = null;
  }

  void updateSampling() {
    if (!_appIsForeground(binding.lifecycleState) ||
        !samples.hasListener ||
        samples.isPaused) {
      stop();
      return;
    }
    if (timer != null) return;
    samples.add(clock().toUtc());
    timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => samples.add(clock().toUtc()),
    );
  }

  final lifecycle = AppLifecycleListener(
    binding: binding,
    onStateChange: (_) => updateSampling(),
  );
  samples
    ..onListen = updateSampling
    ..onPause = stop
    ..onResume = updateSampling
    ..onCancel = stop;
  ref.onDispose(() {
    stop();
    lifecycle.dispose();
    unawaited(samples.close());
  });
  return samples.stream;
});

final _liveMatchSnapshotTimeProvider = Provider.autoDispose
    .family<DateTime?, String>((ref, sessionId) {
      final session = ref.watch(sessionStateProvider(sessionId)).asData?.value;
      if (session?.matches.any((match) => match.isActive) != true ||
          !_appIsForeground(WidgetsBinding.instance.lifecycleState)) {
        return null;
      }
      return ref.watch(liveMatchClockProvider)().toUtc();
    });

final liveMatchesProvider = Provider.autoDispose
    .family<AsyncValue<List<LiveMatchRow>?>, String>(
      (ref, sessionId) => ref.watch(_liveMatchesProvider((sessionId, null))),
    );

final courtLiveMatchesProvider = Provider.autoDispose
    .family<AsyncValue<List<LiveMatchRow>?>, (String, String)>(
      (ref, key) => ref.watch(_liveMatchesProvider(key)),
    );

final _liveMatchesProvider = Provider.autoDispose
    .family<AsyncValue<List<LiveMatchRow>?>, (String, String?)>((ref, key) {
      final (sessionId, courtId) = key;
      final snapshot = ref.watch(sessionStateProvider(sessionId));
      return snapshot.whenData((session) {
        if (session == null) return null;
        final visible = session.matches
            .where((match) => courtId == null || match.courtId == courtId)
            .where(
              (match) =>
                  (courtId != null && match.status == MatchStatus.ready) ||
                  match.isActive ||
                  (match.status == MatchStatus.confirmed &&
                      (courtId != null ||
                          match.origin == MatchOrigin.manual ||
                          (match.courtId != null &&
                              match.teamA.length == 2 &&
                              match.teamB.length == 2))) ||
                  match.isAutoSuggestion,
            )
            .toList();
        if (visible.isEmpty) return const [];
        final suggestionOptions = visible.any((match) => match.isAutoSuggestion)
            ? ref.watch(manualMatchOptionsProvider(sessionId))
            : null;
        final options = suggestionOptions?.asData?.value;

        DateTime? now;
        if (visible.any((match) => match.isActive)) {
          final tick = ref.watch(_liveMatchNowProvider).value;
          final snapshotTime = ref.watch(
            _liveMatchSnapshotTimeProvider(sessionId),
          );
          // A committed resume can arrive before the next timer sample.
          now = tick == null || (snapshotTime?.isAfter(tick) ?? false)
              ? snapshotTime
              : tick;
        }
        final courtNumbers = {
          for (final court in session.courts) court.id: court.number,
        };
        final names = {
          for (final player in session.players) player.id: player.name,
        };
        String teamNames(List<String> ids) => ids.isEmpty
            ? 'Unavailable'
            : ids.map((id) => names[id] ?? 'Unknown player').join(' & ');

        final rows =
            [
              for (final match in visible)
                LiveMatchRow(
                  id: match.id,
                  isConfirmed: match.status == MatchStatus.confirmed,
                  isReady: match.status == MatchStatus.ready,
                  isSuggested: match.isAutoSuggestion,
                  courtId: match.courtId,
                  suggestionPreview:
                      match.isAutoSuggestion &&
                          options != null &&
                          options.courts.containsKey(match.courtId) &&
                          match.teamA.length == 2 &&
                          match.teamB.length == 2
                      ? options.preview(match.playerIds)
                      : null,
                  suggestionOptionsFailed: suggestionOptions?.hasError ?? false,
                  courtNumber: courtNumbers[match.courtId],
                  teamA: teamNames(match.teamA),
                  teamB: teamNames(match.teamB),
                  elapsed: _elapsed(
                    match.actualStart,
                    match.pausedAt ?? now,
                    match.pausedTotalMs,
                  ),
                  isPaused: match.pausedAt != null,
                  expectedDuration: Duration(
                    seconds: match.expectedDurationSec,
                  ),
                ),
            ]..sort((a, b) {
              final courtOrder = (a.courtNumber ?? 0).compareTo(
                b.courtNumber ?? 0,
              );
              return courtOrder == 0 ? a.id.compareTo(b.id) : courtOrder;
            });
        return List.unmodifiable(rows);
      });
    });

Duration? _elapsed(DateTime? start, DateTime? end, int pausedTotalMs) {
  if (start == null || end == null) return null;
  final elapsed = end.difference(start) - Duration(milliseconds: pausedTotalMs);
  return elapsed.isNegative ? Duration.zero : elapsed;
}

class LiveMatchRow {
  const LiveMatchRow({
    required this.id,
    required this.courtNumber,
    required this.teamA,
    required this.teamB,
    required this.elapsed,
    required this.isPaused,
    required this.expectedDuration,
    this.isConfirmed = false,
    this.isSuggested = false,
    this.isReady = false,
    this.courtId,
    this.suggestionPreview,
    this.suggestionOptionsFailed = false,
  });

  final String id;
  final int? courtNumber;
  final String teamA;
  final String teamB;
  final Duration? elapsed;
  final bool isPaused;
  final Duration expectedDuration;
  final bool isConfirmed;
  final bool isSuggested;
  final bool isReady;

  bool get isActive => !isConfirmed && !isReady && !isSuggested;
  final String? courtId;
  final ManualMatchPreview? suggestionPreview;
  final bool suggestionOptionsFailed;

  bool get isOvertime => (elapsed?.compareTo(expectedDuration) ?? -1) >= 0;
}
