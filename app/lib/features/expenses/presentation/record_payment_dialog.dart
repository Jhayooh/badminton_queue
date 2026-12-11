import 'package:badminton_queue_db/badminton_queue_db.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../domain/expense_input.dart';
import '../domain/expense_providers.dart';

class RecordPaymentDialog extends ConsumerStatefulWidget {
  const RecordPaymentDialog({
    super.key,
    required this.sessionId,
    required this.balance,
  });

  final String sessionId;
  final PaymentBalance balance;

  @override
  ConsumerState<RecordPaymentDialog> createState() =>
      _RecordPaymentDialogState();
}

class _RecordPaymentDialogState extends ConsumerState<RecordPaymentDialog> {
  final _form = GlobalKey<FormState>();
  late String _input = formatExpenseInput(widget.balance.outstandingCentavos);
  int? _attemptedAmount;
  late String _commandId;
  bool _saving = false;
  bool _failed = false;

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    final amount = parseExpenseCentavos(_input)!;
    if (_attemptedAmount != amount) {
      _attemptedAmount = amount;
      _commandId = const Uuid().v4();
    }
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await ref
          .read(expenseCommandsProvider.notifier)
          .recordPayment(
            cmdId: _commandId,
            sessionId: widget.sessionId,
            membershipId: widget.balance.due.membershipId,
            amountCentavos: amount,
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
      title: Text('Record payment for ${widget.balance.due.playerName}'),
      scrollable: true,
      content: Form(
        key: _form,
        child: ListBody(
          children: [
            Text(
              'Remaining: ${formatPeso(widget.balance.outstandingCentavos)}',
            ),
            TextFormField(
              initialValue: _input,
              enabled: !_saving,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Amount in pesos'),
              onChanged: (value) => _input = value,
              validator: (value) => validatePaymentAmount(
                value ?? '',
                widget.balance.outstandingCentavos,
              ),
            ),
            if (_failed) const Text('Could not record payment. Try again.'),
          ],
        ),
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
                ? 'Saving…'
                : _failed
                ? 'Retry'
                : 'Record payment',
          ),
        ),
      ],
    ),
  );
}
