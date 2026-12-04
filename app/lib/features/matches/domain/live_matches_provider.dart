import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sessions/domain/session_providers.dart';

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

final liveMatchesProvider = Provider.autoDispose
    .family<AsyncValue<List<LiveMatchRow>?>, String>((ref, sessionId) {
      final snapshot = ref.watch(sessionStateProvider(sessionId));
      return snapshot.whenData((session) {
        if (session == null) return null;
        final active = session.matches
            .where((match) => match.isActive)
            .toList();
        if (active.isEmpty) return const [];

        final clock = ref.watch(liveMatchClockProvider);
        final now =
            ref.watch(_liveMatchNowProvider).value ??
            (_appIsForeground(WidgetsBinding.instance.lifecycleState)
                ? clock().toUtc()
                : null);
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
              for (final match in active)
                LiveMatchRow(
                  id: match.id,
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
  });

  final String id;
  final int? courtNumber;
  final String teamA;
  final String teamB;
  final Duration? elapsed;
  final bool isPaused;
  final Duration expectedDuration;

  bool get isOvertime => (elapsed?.compareTo(expectedDuration) ?? -1) >= 0;
}
