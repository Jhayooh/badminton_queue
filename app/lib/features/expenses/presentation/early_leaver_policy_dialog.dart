import 'package:badminton_queue_db/badminton_queue_db.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/expense_input.dart';
import '../domain/expense_providers.dart';

class EarlyLeaverPolicyDialog extends ConsumerStatefulWidget {
  const EarlyLeaverPolicyDialog({
    super.key,
    required this.sessionId,
    required this.participant,
  });

  final String sessionId;
  final BillingParticipant participant;

  @override
  ConsumerState<EarlyLeaverPolicyDialog> createState() =>
      _EarlyLeaverPolicyDialogState();
}

class _EarlyLeaverPolicyDialogState
    extends ConsumerState<EarlyLeaverPolicyDialog> {
  final _form = GlobalKey<FormState>();
  late EarlyLeaverPolicy _policy = widget.participant.policy;
  late String _amount = widget.participant.customCentavos == null
      ? ''
      : formatExpenseInput(widget.participant.customCentavos!);
  bool _saving = false;
  bool _failed = false;

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await ref
          .read(expenseCommandsProvider.notifier)
          .setEarlyLeaverPolicy(
            widget.sessionId,
            widget.participant.membershipId,
            _policy,
            _policy == EarlyLeaverPolicy.custom
                ? parseExpenseCentavos(_amount)
                : null,
          );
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
      title: Text('Charge for ${widget.participant.playerName}'),
      scrollable: true,
      content: Form(
        key: _form,
        child: ListBody(
          children: [
            DropdownButtonFormField<EarlyLeaverPolicy>(
              initialValue: _policy,
              decoration: const InputDecoration(labelText: 'Charge policy'),
              items: [
                for (final policy in EarlyLeaverPolicy.values)
                  DropdownMenuItem(value: policy, child: Text(policy.label)),
              ],
              onChanged: _saving
                  ? null
                  : (policy) => setState(() => _policy = policy!),
            ),
            if (_policy == EarlyLeaverPolicy.custom)
              TextFormField(
                initialValue: _amount,
                enabled: !_saving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Amount in pesos'),
                onChanged: (value) => _amount = value,
                validator: (value) => parseExpenseCentavos(value ?? '') == null
                    ? 'Enter a peso amount with up to 2 decimals.'
                    : null,
              ),
            if (_failed) const Text('Could not save charge policy. Try again.'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Save charge policy'),
        ),
      ],
    ),
  );
}
