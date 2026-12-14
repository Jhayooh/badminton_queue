import 'package:badminton_queue_db/badminton_queue_db.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sessions/domain/session_providers.dart';
import '../domain/manual_match.dart';

class ManualMatchScreen extends ConsumerStatefulWidget {
  const ManualMatchScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<ManualMatchScreen> createState() => _ManualMatchScreenState();
}

class _ManualMatchScreenState extends ConsumerState<ManualMatchScreen> {
  final _slots = List<String?>.filled(4, null);
  String? _court;
  ManualMatchApproval? _approval;
  bool _saving = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final provider = manualMatchOptionsProvider(widget.sessionId);
    ref.listen(provider, (_, next) {
      if (_approval == null) return;
      final preview = next.asData?.value?.preview(_slots);
      if (preview?.lineup != _approval || !preview!.validation.needsApproval) {
        setState(() => _approval = null);
      }
    });
    final session = ref.watch(sessionProvider(widget.sessionId));
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: const Text('Manual match')),
        body: session.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: TextButton(
              onPressed: () =>
                  ref.invalidate(sessionProvider(widget.sessionId)),
              child: const Text('Could not load session. Retry'),
            ),
          ),
          data: (row) => switch (row?.status) {
            null => const Center(child: Text('Session not found.')),
            SessionStatus.planned => const Center(
              child: Text(
                'Start the session from session details to set up a manual match.',
              ),
            ),
            SessionStatus.ended => const Center(
              child: Text('This session has ended.'),
            ),
            SessionStatus.active => _buildOptions(ref.watch(provider)),
          },
        ),
      ),
    );
  }

  Widget _buildOptions(AsyncValue<ManualMatchOptions?> options) => options.when(
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (_, _) => Center(
      child: TextButton(
        onPressed: () => ref
            .read(manualMatchCommandsProvider.notifier)
            .retryOptions(widget.sessionId),
        child: const Text('Could not load match options. Retry'),
      ),
    ),
    data: (options) => options == null
        ? const Center(child: Text('Session not found.'))
        : _buildForm(options),
  );

  Widget _buildForm(ManualMatchOptions options) {
    final preview = options.preview(_slots);
    final approvalRequired = preview?.validation.needsApproval ?? false;
    final currentApproval = approvalRequired && _approval == preview?.lineup
        ? _approval
        : null;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Court'),
        DropdownButton<String>(
          key: const ValueKey('manual-match-court'),
          isExpanded: true,
          hint: const Text('Select court'),
          value: options.courts.containsKey(_court) ? _court : null,
          items: [
            for (final court in options.courts.entries)
              DropdownMenuItem(
                value: court.key,
                child: Text('Court ${court.value}'),
              ),
          ],
          onChanged: _saving ? null : (id) => setState(() => _court = id),
        ),
        if (options.courts.isEmpty)
          const Text('No operational courts. Add a court in session details.'),
        if (options.players.length < 4)
          const Text('Four available, unassigned players are required.'),
        for (var index = 0; index < _slots.length; index++)
          _playerDropdown(options, index),
        if (preview != null) Text(preview.validation.reason),
        if (approvalRequired)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('I approve this matchup'),
            value: currentApproval != null,
            onChanged: _saving
                ? null
                : (approved) => setState(() {
                    _approval = approved == true ? preview!.lineup : null;
                    _error = null;
                  }),
          ),
        if (_error case final error?) Text(error),
        FilledButton(
          onPressed:
              !_saving && options.canConfirm(_court, preview, currentApproval)
              ? () => _confirm(currentApproval)
              : null,
          child: Text(_saving ? 'Confirming…' : 'Confirm match'),
        ),
      ],
    );
  }

  Widget _playerDropdown(ManualMatchOptions options, int index) {
    final selected = _slots[index];
    final label = 'Team ${index < 2 ? 'A' : 'B'} · Player ${index % 2 + 1}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        DropdownButton<String>(
          key: ValueKey(label),
          isExpanded: true,
          hint: const Text('Select player'),
          value: options.players.containsKey(selected) ? selected : null,
          items: [
            const DropdownMenuItem(value: '', child: Text('Clear selection')),
            for (final player in options.players.entries)
              if (player.key == selected || !_slots.contains(player.key))
                DropdownMenuItem(
                  value: player.key,
                  child: Text(
                    '${player.value.name} (skill ${player.value.skill.score})',
                  ),
                ),
          ],
          onChanged: _saving
              ? null
              : (id) => setState(() {
                  _slots[index] = id == '' ? null : id;
                  _approval = null;
                }),
        ),
      ],
    );
  }

  Future<void> _confirm(ManualMatchApproval? approval) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(manualMatchCommandsProvider.notifier)
          .confirm(
            sessionId: widget.sessionId,
            courtId: _court!,
            slots: List.unmodifiable(_slots),
            approval: approval,
          );
      if (mounted) Navigator.of(context).pop(true);
    } on StaleManualMatchApproval catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _approval = null;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error =
            'Could not confirm match. Check your selections and try again.';
      });
    }
  }
}
