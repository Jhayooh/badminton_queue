// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/planned_session_end.dart';
import '../domain/session_providers.dart';
import 'session_end.dart';

final sessionDialogClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

class SessionDialog extends ConsumerStatefulWidget {
  const SessionDialog({super.key, this.existing, this.delete = false})
    : assert(!delete || existing != null);

  final Session? existing;
  final bool delete;

  @override
  ConsumerState<SessionDialog> createState() => _SessionDialogState();
}

class _SessionDialogState extends ConsumerState<SessionDialog> {
  final _form = GlobalKey<FormState>();
  final _endField = GlobalKey<FormFieldState<DateTime>>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _duration = TextEditingController(
    text: '${widget.existing?.defaultMatchDurationMinutes ?? 15}',
  );
  late final _start = widget.existing == null
      ? ref.read(sessionDialogClockProvider)()
      : DateTime.fromMillisecondsSinceEpoch(widget.existing!.plannedStartAt);
  late final _initialEnd = widget.existing == null
      ? _start.add(const Duration(hours: 2))
      : DateTime.fromMillisecondsSinceEpoch(widget.existing!.plannedEndAt);
  bool _pending = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _duration.dispose();
    super.dispose();
  }

  Future<void> _pickEnd(FormFieldState<DateTime> field) async {
    final end = field.value!;
    var date = _start;
    if (widget.existing != null) {
      final selectedDate = await showDatePicker(
        context: context,
        initialDate: end,
        firstDate: DateTime(end.year - 100),
        lastDate: DateTime(end.year + 100, 12, 31),
      );
      if (selectedDate == null || !mounted || !field.mounted) return;
      date = selectedDate;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(end),
    );
    if (time == null || !field.mounted) return;
    final plannedEnd = widget.existing == null
        ? resolveNewSessionEnd(_start, hour: time.hour, minute: time.minute)
        : DateTime(date.year, date.month, date.day, time.hour, time.minute);
    field.didChange(plannedEnd);
    field.validate();
  }

  Future<void> _submit() async {
    if (_pending || (!widget.delete && !_form.currentState!.validate())) return;
    setState(() {
      _pending = true;
      _error = null;
    });

    final commands = ref.read(sessionCommandsProvider.notifier);
    try {
      if (widget.delete) {
        await commands.delete(widget.existing!.id);
      } else {
        await commands.save(
          name: _name.text,
          plannedStart: _start,
          plannedEnd: _endField.currentState!.value!,
          durationMinutes: int.parse(_duration.text.trim(), radix: 10),
          existing: widget.existing,
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pending = false;
        _error = widget.delete
            ? 'Could not delete session.'
            : 'Could not save session.';
      });
      return;
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_pending,
      child: AlertDialog(
        scrollable: true,
        title: Text(
          widget.delete
              ? 'Delete session?'
              : widget.existing == null
              ? 'Create session'
              : 'Edit session',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.delete)
              Text('Delete ${widget.existing!.name}?')
            else
              Form(
                key: _form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: _name,
                      enabled: !_pending,
                      decoration: const InputDecoration(
                        labelText: 'Session name',
                      ),
                      validator: (value) => value!.trim().isEmpty
                          ? 'Enter a session name.'
                          : null,
                    ),
                    FormField<DateTime>(
                      key: _endField,
                      initialValue: _initialEnd,
                      validator: (end) => end!.isAfter(_start)
                          ? null
                          : 'Planned end must be after the planned start.',
                      builder: (field) => InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Planned end',
                          errorText: field.errorText,
                        ),
                        child: TextButton(
                          onPressed: _pending ? null : () => _pickEnd(field),
                          child: Text(
                            widget.existing == null
                                ? formatNewSessionEnd(
                                    context,
                                    _start,
                                    field.value!,
                                  )
                                : formatSessionEnd(context, field.value!),
                          ),
                        ),
                      ),
                    ),
                    TextFormField(
                      controller: _duration,
                      enabled: !_pending,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Default match duration (minutes)',
                      ),
                      validator: (value) =>
                          (int.tryParse(value!.trim(), radix: 10) ?? 0) <= 0
                          ? 'Enter a positive whole number of minutes.'
                          : null,
                    ),
                  ],
                ),
              ),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _pending ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: _pending ? null : _submit,
            child: Text(
              widget.delete
                  ? (_pending ? 'Deleting…' : 'Delete')
                  : (_pending ? 'Saving…' : 'Save'),
            ),
          ),
        ],
      ),
    );
  }
}
