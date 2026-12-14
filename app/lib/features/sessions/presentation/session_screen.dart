import 'package:badminton_queue_db/badminton_queue_db.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../expenses/presentation/draft_expenses_dialog.dart';
import '../../expenses/presentation/expense_estimate_dialog.dart';
import '../domain/session_providers.dart';
import 'session_courts.dart';
import 'session_dialog.dart';
import 'session_end.dart';
import 'session_roster.dart';
import 'session_statistics_dialog.dart';

class SessionScreen extends ConsumerWidget {
  const SessionScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider(id));
    return Scaffold(
      appBar: AppBar(title: Text(session.value?.name ?? 'Session')),
      body: session.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(sessionProvider(id)),
            child: const Text('Could not load session. Retry'),
          ),
        ),
        data: (row) {
          if (row == null) {
            return const Center(child: Text('Session not found.'));
          }
          final end = DateTime.fromMillisecondsSinceEpoch(row.plannedEndAt);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(
                title: const Text('Planned end'),
                subtitle: Text(formatSessionEnd(context, end)),
              ),
              ListTile(
                title: const Text('Default match duration'),
                subtitle: Text('${row.defaultMatchDurationMinutes} min'),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => context.pushNamed(
                      'sessionDashboard',
                      pathParameters: {'id': id},
                    ),
                    icon: const Icon(Icons.dashboard_outlined),
                    label: const Text('Dashboard'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => context.pushNamed(
                      'sessionLiveMatches',
                      pathParameters: {'id': id},
                    ),
                    icon: const Icon(Icons.timer_outlined),
                    label: const Text('Live matches'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => context.pushNamed(
                      'sessionQueue',
                      pathParameters: {'id': id},
                    ),
                    icon: const Icon(Icons.people_outline),
                    label: const Text('Queue'),
                  ),
                  OutlinedButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => SessionStatisticsDialog(sessionId: id),
                    ),
                    child: const Text('Statistics'),
                  ),
                  OutlinedButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => DraftExpensesDialog(sessionId: id),
                    ),
                    child: const Text('Draft expenses'),
                  ),
                  OutlinedButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => ExpenseEstimateDialog(sessionId: id),
                    ),
                    child: const Text('Expense estimate'),
                  ),
                  FilledButton.icon(
                    onPressed: () => showDialog<bool>(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => SessionDialog(existing: row),
                    ),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit session'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final deleted = await showDialog<bool>(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) =>
                            SessionDialog(existing: row, delete: true),
                      );
                      if (deleted == true && context.mounted) context.pop();
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete session'),
                  ),
                ],
              ),
              const Divider(height: 32),
              SessionRoster(sessionId: id, plannedEnd: end),
              const Divider(height: 32),
              SessionCourts(
                sessionId: id,
                canAdd: row.status != SessionStatus.ended,
              ),
            ],
          );
        },
      ),
    );
  }
}
