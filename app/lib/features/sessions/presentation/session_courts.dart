import 'package:badminton_queue_db/badminton_queue_db.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/session_providers.dart';

class SessionCourts extends ConsumerWidget {
  const SessionCourts({
    super.key,
    required this.sessionId,
    required this.canAdd,
  });

  final String sessionId;
  final bool canAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = sessionStateProvider(sessionId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Courts', style: Theme.of(context).textTheme.titleLarge),
            if (canAdd)
              OutlinedButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => _AddCourtDialog(sessionId: sessionId),
                ),
                child: const Text('Add court'),
              ),
          ],
        ),
        ref
            .watch(provider)
            .when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => TextButton(
                onPressed: () => ref.invalidate(provider),
                child: const Text('Could not load courts. Retry'),
              ),
              data: (state) {
                if (state == null || state.courts.isEmpty) {
                  return const Text('No courts yet.');
                }
                return Column(
                  children: [
                    for (final court in state.courts)
                      ListTile(
                        title: Text('Court ${court.number}'),
                        subtitle: Text(
                          court.isOperational ? 'Operational' : 'Unavailable',
                        ),
                      ),
                  ],
                );
              },
            ),
      ],
    );
  }
}

class _AddCourtDialog extends ConsumerStatefulWidget {
  const _AddCourtDialog({required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<_AddCourtDialog> createState() => _AddCourtDialogState();
}

class _AddCourtDialogState extends ConsumerState<_AddCourtDialog> {
  final _number = TextEditingController();
  bool _pending = false;
  String? _error;

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_pending) return;
    final number = int.tryParse(_number.text.trim(), radix: 10);
    if (number == null || number <= 0) {
      setState(() => _error = 'Enter a positive whole number.');
      return;
    }
    setState(() {
      _pending = true;
      _error = null;
    });
    try {
      await ref
          .read(sessionCommandsProvider.notifier)
          .addCourt(widget.sessionId, number);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _pending = false;
        _error = error is DuplicateCourtNumberException
            ? 'Court ${error.number} already exists in this session.'
            : 'Could not add court. Try again.';
      });
      return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_pending,
      child: AlertDialog(
        title: const Text('Add court'),
        content: TextField(
          controller: _number,
          enabled: !_pending,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Court number',
            errorText: _error,
          ),
          onSubmitted: (_) => _submit(),
        ),
        actions: [
          TextButton(
            onPressed: _pending ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: _pending ? null : _submit,
            child: Text(_pending ? 'Adding…' : 'Add'),
          ),
        ],
      ),
    );
  }
}
