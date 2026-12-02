// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/player_providers.dart';
import 'player_dialog.dart';

class PlayersScreen extends ConsumerWidget {
  const PlayersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(playersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Players')),
      body: players.when(
        data: (profiles) => profiles.isEmpty
            ? const Center(child: Text('No players yet.'))
            : ListView.builder(
                itemCount: profiles.length,
                itemBuilder: (context, index) {
                  final player = profiles[index];
                  return ListTile(
                    key: ValueKey(player.id),
                    title: Text(player.name),
                    subtitle: Text('Skill ${player.skillLevel}'),
                    onTap: () => _openDialog(context, existing: player),
                    trailing: IconButton(
                      tooltip: 'Delete ${player.name}',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () =>
                          _openDialog(context, existing: player, delete: true),
                    ),
                  );
                },
              ),
        error: (_, _) => const Center(child: Text('Could not load players.')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
      floatingActionButton: players.hasValue
          ? FloatingActionButton.extended(
              onPressed: () => _openDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add player'),
            )
          : null,
    );
  }

  Future<void> _openDialog(
    BuildContext context, {
    Player? existing,
    bool delete = false,
  }) async {
    final message = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PlayerDialog(existing: existing, delete: delete),
    );
    if (!context.mounted || message == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
