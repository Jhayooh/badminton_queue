// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/player_providers.dart';

class PlayerDialog extends ConsumerStatefulWidget {
  const PlayerDialog({super.key, this.existing, required this.delete})
    : assert(!delete || existing != null);

  final Player? existing;
  final bool delete;

  @override
  ConsumerState<PlayerDialog> createState() => _PlayerDialogState();
}

class _PlayerDialogState extends ConsumerState<PlayerDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late int? _skill = widget.existing?.skillLevel;
  bool _pending = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_pending || (!widget.delete && !_form.currentState!.validate())) return;
    setState(() {
      _pending = true;
      _error = null;
    });

    final commands = ref.read(playerCommandsProvider.notifier);
    try {
      if (widget.delete) {
        await commands.delete(widget.existing!.id);
      } else {
        await commands.save(
          name: _name.text,
          skillLevel: _skill!,
          existing: widget.existing,
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pending = false;
        _error = widget.delete
            ? 'Could not delete player.'
            : 'Could not save player.';
      });
      return;
    }

    if (!mounted) return;
    Navigator.of(context)
        .pop(widget.delete ? 'Player deleted.' : 'Player saved.');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_pending,
      child: AlertDialog(
        scrollable: true,
        title: Text(
          widget.delete
              ? 'Delete player?'
              : widget.existing == null
              ? 'Add player'
              : 'Edit player',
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
                      decoration: const InputDecoration(labelText: 'Name'),
                      enabled: !_pending,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter a player name.'
                          : null,
                    ),
                    DropdownButtonFormField<int>(
                      initialValue: _skill,
                      decoration: const InputDecoration(labelText: 'Skill'),
                      items: [
                        for (var level = 1; level <= 4; level++)
                          DropdownMenuItem(value: level, child: Text('$level')),
                      ],
                      onChanged: _pending ? null : (level) => _skill = level,
                      validator: (level) =>
                          level == null ? 'Select a skill level.' : null,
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
              _pending
                  ? (widget.delete ? 'Deleting…' : 'Saving…')
                  : (widget.delete ? 'Delete' : 'Save'),
            ),
          ),
        ],
      ),
    );
  }
}
