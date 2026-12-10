import 'package:badminton_queue_db/badminton_queue_db.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/expense_providers.dart';

class ExpenseEstimateDialog extends ConsumerWidget {
  const ExpenseEstimateDialog({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = expenseEstimateProvider(sessionId);
    return AlertDialog(
      title: const Text('Expense estimate'),
      scrollable: true,
      content: ref
          .watch(provider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => error is ExpenseEstimateOutOfRange
                ? const Text('The expense total exceeds the supported amount.')
                : TextButton(
                    onPressed: () => ref.invalidate(provider),
                    child: const Text('Could not load expense estimate. Retry'),
                  ),
            data: (estimate) {
              if (estimate == null)
                return const Text('No draft expenses saved.');
              return ListBody(
                children: [
                  Text('Court rental: ${formatPeso(estimate.courtTotal)}'),
                  Text('Shuttlecocks: ${formatPeso(estimate.shuttleTotal)}'),
                  Text('Total: ${formatPeso(estimate.total)}'),
                  const Divider(),
                  if (estimate.shares.isEmpty)
                    const Text('No players have been present yet.')
                  else ...[
                    Text('Billing participants: ${estimate.shares.length}'),
                    for (final share in estimate.shares)
                      Text(
                        '${share.playerName}: ${formatPeso(share.centavos)}',
                      ),
                  ],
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
