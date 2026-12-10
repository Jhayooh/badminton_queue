import 'package:badminton_queue_db/badminton_queue_db.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/expense_input.dart';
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
                ? ListBody(
                    children: [
                      ..._billingCountControls(
                        context,
                        error.automaticCount,
                        error.billingCountOverride,
                      ),
                      const Text(
                        'The expense total exceeds the supported amount.',
                      ),
                    ],
                  )
                : TextButton(
                    onPressed: () => ref.invalidate(provider),
                    child: const Text('Could not load expense estimate. Retry'),
                  ),
            data: (estimate) {
              if (estimate == null) return const Text('Session unavailable.');
              return ListBody(
                children: [
                  ..._billingCountControls(
                    context,
                    estimate.automaticCount,
                    estimate.billingCountOverride,
                  ),
                  const Divider(),
                  if (!estimate.hasDraft)
                    const Text('No draft expenses saved.')
                  else ...[
                    Text('Court rental: ${formatPeso(estimate.courtTotal)}'),
                    Text('Shuttlecocks: ${formatPeso(estimate.shuttleTotal)}'),
                    Text('Total: ${formatPeso(estimate.total)}'),
                    const Divider(),
                    if (estimate.anonymousShares.isNotEmpty) ...[
                      for (final share in estimate.anonymousShares)
                        Text('${share.count} × ${formatPeso(share.centavos)}'),
                      const Text(
                        'Shares are unassigned because the counts differ.',
                      ),
                    ] else if (estimate.shares.isEmpty)
                      const Text('No players have been present yet.')
                    else ...[
                      Text('Billing participants: ${estimate.shares.length}'),
                      for (final share in estimate.shares)
                        Text(
                          '${share.playerName}: ${formatPeso(share.centavos)}',
                        ),
                    ],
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

  List<Widget> _billingCountControls(
    BuildContext context,
    int automaticCount,
    int? override,
  ) => [
    Text('Automatic billing count: $automaticCount'),
    if (override != null) Text('Billing count override: $override'),
    TextButton(
      onPressed: () => showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) =>
            _BillingCountDialog(sessionId: sessionId, initialCount: override),
      ),
      child: const Text('Edit billing count'),
    ),
  ];
}

class _BillingCountDialog extends ConsumerStatefulWidget {
  const _BillingCountDialog({
    required this.sessionId,
    required this.initialCount,
  });

  final String sessionId;
  final int? initialCount;

  @override
  ConsumerState<_BillingCountDialog> createState() =>
      _BillingCountDialogState();
}

class _BillingCountDialogState extends ConsumerState<_BillingCountDialog> {
  final _form = GlobalKey<FormState>();
  late String _input = widget.initialCount?.toString() ?? '';
  bool _saving = false;
  bool _failed = false;

  Future<void> _save(int? count) async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await ref
          .read(expenseCommandsProvider.notifier)
          .setBillingCountOverride(widget.sessionId, count);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
      return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      title: const Text('Edit billing count'),
      scrollable: true,
      content: Form(
        key: _form,
        child: ListBody(
          children: [
            TextFormField(
              initialValue: _input,
              enabled: !_saving,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Billing count'),
              onChanged: (value) => _input = value,
              validator: (value) => parseBillingCount(value ?? '') == null
                  ? 'Enter a positive whole number.'
                  : null,
            ),
            if (_failed)
              const Text('Could not update billing count. Try again.'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        if (widget.initialCount != null)
          TextButton(
            onPressed: _saving ? null : () => _save(null),
            child: const Text('Use automatic count'),
          ),
        FilledButton(
          onPressed: _saving
              ? null
              : () {
                  if (_form.currentState!.validate())
                    _save(parseBillingCount(_input));
                },
          child: const Text('Save override'),
        ),
      ],
    ),
  );
}
