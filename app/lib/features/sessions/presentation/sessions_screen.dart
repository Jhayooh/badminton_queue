// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/session_providers.dart';
import 'session_dialog.dart';
import 'session_end.dart';

class SessionsScreen extends ConsumerWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sessions'),
        actions: [
          IconButton(
            onPressed: () => context.push('/players'),
            tooltip: 'Players',
            icon: const Icon(Icons.people_outline),
          ),
        ],
      ),
      body: sessions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(sessionsProvider),
            child: const Text('Could not load sessions. Retry'),
          ),
        ),
        data: (rows) => rows.isEmpty
            ? const Center(child: Text('No sessions yet.'))
            : ListView.builder(
                itemCount: rows.length,
                itemBuilder: (context, index) {
                  final session = rows[index];
                  return ListTile(
                    title: Text(session.name),
                    subtitle: Text(
                      formatSessionEnd(
                        context,
                        DateTime.fromMillisecondsSinceEpoch(
                          session.plannedEndAt,
                        ),
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.pushNamed(
                      'session',
                      pathParameters: {'id': session.id},
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => const SessionDialog(),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Create session'),
      ),
    );
  }
}
