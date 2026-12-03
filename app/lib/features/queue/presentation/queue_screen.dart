// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sessions/domain/session_providers.dart';
import '../../sessions/presentation/session_end.dart';
import '../domain/waiting_queue_provider.dart';

class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(waitingQueueProvider(sessionId));
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Queue')),
      body: queue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(sessionStateProvider(sessionId)),
            child: const Text('Could not load queue. Retry'),
          ),
        ),
        data: (players) {
          if (players == null) {
            return const Center(child: Text('Session not found.'));
          }
          if (players.isEmpty) {
            return const Center(child: Text('No players waiting.'));
          }
          return ListView.builder(
            itemCount: players.length,
            itemBuilder: (context, index) {
              final player = players[index];
              final elapsed = player.elapsedWait(now);
              final attendance = player.attendance;
              final departure = player.expectedDeparture;
              return ListTile(
                key: ValueKey(player.id),
                title: Text(player.name),
                subtitle: Text(
                  [
                    'Skill ${player.skill} · ${attendance[0].toUpperCase()}${attendance.substring(1)}',
                    elapsed == null
                        ? 'Wait time unavailable'
                        : 'Waiting ${elapsed.inMinutes} min',
                    if (departure != null)
                      'Expected departure ${formatSessionEnd(context, departure)}',
                  ].join('\n'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
