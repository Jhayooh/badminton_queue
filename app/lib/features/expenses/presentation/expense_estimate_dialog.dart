import 'package:badminton_queue_db/badminton_queue_db.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/expense_input.dart';
import '../domain/expense_providers.dart';
import 'early_leaver_policy_dialog.dart';
import 'record_payment_dialog.dart';

class ExpenseEstimateDialog extends ConsumerWidget {
  const ExpenseEstimateDialog({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotProvider = finalizedBillingProvider(sessionId);
    final billing = ref.watch(snapshotProvider);
    return billing.when(
      skipLoadingOnRefresh: false,
      loading: () =>
          _dialog(context, const Center(child: CircularProgressIndicator())),
      error: (_, _) => _dialog(
        context,
        TextButton(
          onPressed: () => ref.invalidate(snapshotProvider),
          child: const Text('Could not load saved billing. Retry'),
        ),
      ),
      data: (snapshot) => snapshot == null
          ? _estimateDialog(context, ref)
          : _dialog(
              context,
              _snapshotContent(context, ref, snapshot),
              title: 'Finalized billing',
            ),
    );
  }

  Widget _estimateDialog(BuildContext context, WidgetRef ref) {
    final provider = expenseEstimateProvider(sessionId);
    final estimateState = ref.watch(provider);
    final estimate = estimateState.asData?.value;
    return _dialog(
      context,
      estimateState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => error is ExpenseEstimateOutOfRange
            ? ListBody(
                children: [
                  ..._billingCountControls(
                    context,
                    error.automaticCount,
                    error.billingCountOverride,
                  ),
                  const Text('The expense total exceeds the supported amount.'),
                ],
              )
            : TextButton(
                onPressed: () => ref.invalidate(provider),
                child: const Text('Could not load expense estimate. Retry'),
              ),
        data: (estimate) {
          if (estimate == null) return const Text('Session unavailable.');
          final difference = describeBillingDifference(
            estimate.adjustmentDifference,
          );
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
                else
                  Text('Billing participants: ${estimate.shares.length}'),
              ],
              for (final participant in estimate.billingParticipants)
                ..._policyControls(context, participant),
              if (difference != null) Text(difference),
              if (billingFinalizationBlocker(estimate) case final blocker?)
                Text(blocker),
            ],
          );
        },
      ),
      finalize: estimate != null && billingFinalizationBlocker(estimate) == null
          ? () => showDialog<void>(
              context: context,
              barrierDismissible: false,
              builder: (_) => _FinalizeBillingDialog(sessionId: sessionId),
            )
          : null,
      showFinalize: estimate != null,
    );
  }

  Widget _snapshotContent(
    BuildContext context,
    WidgetRef ref,
    FinalizedBilling snapshot,
  ) => ListBody(
    children: [
      Text('Court rental: ${formatPeso(snapshot.courtTotal)}'),
      Text('Shuttlecocks: ${formatPeso(snapshot.shuttleTotal)}'),
      Text('Total: ${formatPeso(snapshot.expenseTotal)}'),
      Text('Billing participants: ${snapshot.billingCount}'),
      if (snapshot.billingCountOverride case final override?)
        Text('Billing count override: $override'),
      Text('Total due: ${formatBillingTotal(snapshot.adjustedTotalCentavos)}'),
      if (snapshot.shortfallCentavos > BigInt.zero)
        Text('Shortfall: ${formatBillingTotal(snapshot.shortfallCentavos)}'),
      if (snapshot.surplusCentavos > BigInt.zero)
        Text('Surplus: ${formatBillingTotal(snapshot.surplusCentavos)}'),
      const Divider(),
      ref
          .watch(paymentSummaryProvider(sessionId))
          .when(
            skipLoadingOnRefresh: false,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => TextButton(
              onPressed: () =>
                  ref.invalidate(paymentSummaryProvider(sessionId)),
              child: const Text('Could not load payment balances. Retry'),
            ),
            data: (summary) => ListBody(
              children: [
                Text('Collected: ${formatBillingTotal(summary.collected)}'),
                Text('Outstanding: ${formatBillingTotal(summary.outstanding)}'),
                for (final balance in summary.balances) ...[
                  const Divider(),
                  Text(balance.due.playerName),
                  Text('Due: ${formatPeso(balance.due.adjustedCentavos)}'),
                  Text('Paid: ${formatPeso(balance.paidCentavos)}'),
                  Text('Remaining: ${formatPeso(balance.outstandingCentavos)}'),
                  Text(switch (balance.status) {
                    PaymentStatus.unpaid => 'Unpaid',
                    PaymentStatus.partial => 'Partially paid',
                    PaymentStatus.paid => 'Paid',
                  }),
                  if (balance.outstandingCentavos > 0)
                    TextButton(
                      onPressed: () => showDialog<void>(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => RecordPaymentDialog(
                          sessionId: sessionId,
                          balance: balance,
                        ),
                      ),
                      child: Text(
                        'Record payment for ${balance.due.playerName}',
                      ),
                    ),
                ],
              ],
            ),
          ),
    ],
  );

  Widget _dialog(
    BuildContext context,
    Widget content, {
    String title = 'Expense estimate',
    bool showFinalize = false,
    VoidCallback? finalize,
  }) => AlertDialog(
    title: Text(title),
    scrollable: true,
    content: content,
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Close'),
      ),
      if (showFinalize)
        FilledButton(
          onPressed: finalize,
          child: const Text('Finalize billing'),
        ),
    ],
  );

  List<Widget> _policyControls(
    BuildContext context,
    BillingParticipant participant,
  ) {
    final base = participant.baseCentavos;
    final adjusted = participant.adjustedCentavos;
    final custom = participant.customCentavos;
    return [
      const Divider(),
      Text(
        base == null
            ? participant.playerName
            : '${participant.playerName}: ${formatPeso(base)}',
      ),
      Text(
        custom == null
            ? participant.policy.label
            : '${participant.policy.label}: ${formatPeso(custom)}',
      ),
      if (adjusted != null && participant.policy != EarlyLeaverPolicy.full)
        Text('Adjusted charge: ${formatPeso(adjusted)}'),
      TextButton(
        onPressed: () => showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => EarlyLeaverPolicyDialog(
            sessionId: sessionId,
            participant: participant,
          ),
        ),
        child: Text('Edit charge for ${participant.playerName}'),
      ),
    ];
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

class _FinalizeBillingDialog extends ConsumerStatefulWidget {
  const _FinalizeBillingDialog({required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<_FinalizeBillingDialog> createState() =>
      _FinalizeBillingDialogState();
}

class _FinalizeBillingDialogState
    extends ConsumerState<_FinalizeBillingDialog> {
  bool _saving = false;
  bool _failed = false;

  Future<void> _submit() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await ref
          .read(expenseCommandsProvider.notifier)
          .finalizeBilling(widget.sessionId);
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
      title: const Text('Finalize billing?'),
      content: Text(
        _failed
            ? 'Could not finalize billing. Retry, or cancel to check the estimate.'
            : 'Save the current expenses and individual dues as a permanent snapshot?',
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(
            _saving
                ? 'Finalizing…'
                : (_failed ? 'Retry' : 'Confirm finalization'),
          ),
        ),
      ],
    ),
  );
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
