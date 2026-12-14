// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/session_providers.dart';
import '../domain/session_statistics_provider.dart';

class SessionStatisticsDialog extends ConsumerWidget {
  const SessionStatisticsDialog({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statistics = ref.watch(sessionStatisticsProvider(sessionId));
    return AlertDialog(
      title: const Text('Session statistics'),
      scrollable: true,
      content: statistics.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => TextButton(
          onPressed: () => ref.invalidate(sessionStateProvider(sessionId)),
          child: const Text('Could not load statistics. Retry'),
        ),
        data: (stats) {
          if (stats == null) return const Text('Session not found.');
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Completed matches: ${stats.completedMatches}'),
              Text(
                'Total played duration: ${_formatDuration(stats.playedDuration)}',
              ),
              if (stats.completedMatches == 0)
                const Text('No completed matches yet.'),
              for (final court in stats.byCourt)
                Text(
                  '${court.courtNumber == null ? 'Unassigned court' : 'Court ${court.courtNumber}'}: ${court.completedMatches}',
                ),
            ],
          );
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

String _formatDuration(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  final milliseconds = duration.inMilliseconds.remainder(1000);
  final fraction = milliseconds == 0
      ? ''
      : '.${milliseconds.toString().padLeft(3, '0')}';
  return '${duration.inHours}:$minutes:$seconds$fraction';
}
