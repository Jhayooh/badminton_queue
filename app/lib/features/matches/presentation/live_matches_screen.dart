// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sessions/domain/session_providers.dart';
import '../domain/live_matches_provider.dart';

class LiveMatchesScreen extends ConsumerWidget {
  const LiveMatchesScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = ref.watch(liveMatchesProvider(sessionId));
    return Scaffold(
      appBar: AppBar(title: const Text('Live matches')),
      body: matches.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(sessionStateProvider(sessionId)),
            child: const Text('Could not load live matches. Retry'),
          ),
        ),
        data: (rows) {
          if (rows == null) {
            return const Center(child: Text('Session not found.'));
          }
          if (rows.isEmpty) {
            return const Center(child: Text('No live matches.'));
          }
          return ListView(
            children: [
              for (final match in rows)
                ListTile(
                  key: ValueKey(match.id),
                  title: Text(
                    match.courtNumber == null
                        ? 'Court unavailable'
                        : 'Court ${match.courtNumber}',
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${match.teamA} vs ${match.teamB}'),
                      Text(_formatElapsed(match.elapsed)),
                      Text(
                        [
                          if (match.isPaused) 'Paused',
                          if (match.isOvertime) 'Overtime',
                          if (!match.isPaused && !match.isOvertime) 'Playing',
                        ].join(' · '),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  String _formatElapsed(Duration? elapsed) {
    if (elapsed == null) return 'Elapsed time unavailable';
    final minutes = elapsed.inMinutes.toString().padLeft(2, '0');
    final seconds = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds elapsed';
  }
}
