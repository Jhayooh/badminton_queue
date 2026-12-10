import 'package:badminton_queue_db/badminton_queue_db.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sessions/domain/session_providers.dart';
import '../domain/expense_input.dart';
import '../domain/expense_providers.dart';

class DraftExpensesDialog extends ConsumerWidget {
  const DraftExpensesDialog({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draftProvider = draftExpensesProvider(sessionId);
    final stateProvider = sessionStateProvider(sessionId);
    final draft = ref.watch(draftProvider);
    final session = ref.watch(stateProvider);
    final state = session.value;
    if (draft.hasError || session.hasError) {
      return AlertDialog(
        title: const Text('Draft expenses'),
        content: const Text('Could not load draft expenses.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (draft.hasError) ref.invalidate(draftProvider);
              if (session.hasError) ref.invalidate(stateProvider);
            },
            child: const Text('Retry'),
          ),
        ],
      );
    }
    if (draft.hasValue && state != null) {
      return _ExpenseForm(
        sessionId: sessionId,
        draft: draft.value,
        courts: {for (final court in state.courts) court.id: court.number},
      );
    }
    return AlertDialog(
      title: const Text('Draft expenses'),
      content: session.hasValue && state == null
          ? const Text('Session not found.')
          : const LinearProgressIndicator(),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}

enum _RentalMode { combined, perCourt }

class _ExpenseForm extends ConsumerStatefulWidget {
  const _ExpenseForm({
    required this.sessionId,
    required this.draft,
    required this.courts,
  });

  final String sessionId;
  final DraftExpenses? draft;
  final Map<String, int> courts;

  @override
  ConsumerState<_ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends ConsumerState<_ExpenseForm> {
  final _form = GlobalKey<FormState>();
  late _RentalMode _mode;
  late String _combined;
  late Map<String, String> _rentals;
  late String _price;
  late String _quantity;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final draft = widget.draft;
    _mode = draft != null && draft.combinedRentalCentavos == null
        ? _RentalMode.perCourt
        : _RentalMode.combined;
    _combined = formatExpenseInput(draft?.combinedRentalCentavos ?? 0);
    _rentals = {
      for (final entry
          in (draft?.courtRentalCentavos ?? const <String, int>{}).entries)
        entry.key: formatExpenseInput(entry.value),
    };
    _price = formatExpenseInput(draft?.shuttleUnitPriceCentavos ?? 0);
    _quantity = (draft?.shuttleQuantity ?? 0).toString();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(expenseCommandsProvider.notifier)
          .save(
            sessionId: widget.sessionId,
            combinedRental: _mode == _RentalMode.combined ? _combined : null,
            courtRentals: _rentals,
            shuttlePrice: _price,
            shuttleCount: _quantity,
          );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Could not save draft expenses. Try again.';
      });
      return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  Widget _amountField({
    required String keyName,
    required String label,
    required String value,
    required ValueChanged<String> onChanged,
    bool optional = false,
  }) => TextFormField(
    key: ValueKey(keyName),
    initialValue: value,
    enabled: !_saving,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: label, prefixText: '₱ '),
    onChanged: onChanged,
    validator: (value) {
      final text = value ?? '';
      if (optional && text.trim().isEmpty) return null;
      return parseExpenseCentavos(text) == null
          ? 'Enter a peso amount with up to 2 decimals.'
          : null;
    },
  );

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        scrollable: true,
        title: const Text('Draft expenses'),
        content: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButton<_RentalMode>(
                value: _mode,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(
                    value: _RentalMode.combined,
                    child: Text('Combined rental'),
                  ),
                  DropdownMenuItem(
                    value: _RentalMode.perCourt,
                    child: Text('Per-court rental'),
                  ),
                ],
                onChanged: _saving
                    ? null
                    : (mode) => setState(() => _mode = mode!),
              ),
              if (_mode == _RentalMode.combined)
                _amountField(
                  keyName: 'combined',
                  label: 'Combined rental amount',
                  value: _combined,
                  onChanged: (value) => _combined = value,
                )
              else if (widget.courts.isEmpty)
                const Text('No courts yet.')
              else
                for (final court in widget.courts.entries)
                  _amountField(
                    keyName: 'court-${court.key}',
                    label: 'Court ${court.value} rental amount',
                    value: _rentals[court.key] ?? '',
                    onChanged: (value) => _rentals[court.key] = value,
                    optional: true,
                  ),
              _amountField(
                keyName: 'shuttle-price',
                label: 'Shuttlecock unit price',
                value: _price,
                onChanged: (value) => _price = value,
              ),
              TextFormField(
                key: const ValueKey('quantity'),
                initialValue: _quantity,
                enabled: !_saving,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Shuttlecock quantity',
                ),
                onChanged: (value) => _quantity = value,
                validator: (value) => parseShuttleQuantity(value ?? '') == null
                    ? 'Enter a nonnegative whole number.'
                    : null,
              ),
              if (_error case final error?) Text(error),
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
            child: Text(_saving ? 'Saving…' : 'Save'),
          ),
        ],
      ),
    );
  }
}
