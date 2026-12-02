import 'package:badminton_queue_db/badminton_queue_db.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../players/domain/player_providers.dart';
import '../domain/session_providers.dart';
import 'session_end.dart';

class SessionRoster extends ConsumerStatefulWidget {
  const SessionRoster({
    super.key,
    required this.sessionId,
    required this.plannedEnd,
  });

  final String sessionId;
  final DateTime plannedEnd;

  @override
  ConsumerState<SessionRoster> createState() => _SessionRosterState();
}

enum _RosterAction {
  arrive('Record arrival', AttendanceStatus.present),
  takeBreak('Start break', AttendanceStatus.onBreak),
  returnFromBreak('Return from break', AttendanceStatus.waiting),
  depart('Record departure', AttendanceStatus.departed),
  editDeparture('Edit expected departure'),
  clearDeparture('Clear expected departure');

  const _RosterAction(this.label, [this.status]);

  final String label;
  final AttendanceStatus? status;
}

class _SessionRosterState extends ConsumerState<SessionRoster> {
  bool _pending = false;

  Future<void> _write(
    Future<void> Function(SessionCommands) action,
    String error,
  ) async {
    if (_pending) return;
    setState(() => _pending = true);
    try {
      await action(ref.read(sessionCommandsProvider.notifier));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error)));
      }
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  Future<void> _pickPlayer(List<Player> available) async {
    final player = await showDialog<Player>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Add player'),
        children: [
          for (final player in available)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(player),
              child: Text('${player.name} · Level ${player.skillLevel}'),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
    if (player == null || !mounted) return;
    await _write(
      (commands) => commands.addPlayer(widget.sessionId, player.id),
      'Could not add player.',
    );
  }

  Future<void> _perform(PlayerSession member, _RosterAction action) async {
    if (action.status case final status?) {
      await _write(
        (commands) => commands.setAttendance(member, status),
        'Could not update attendance.',
      );
      return;
    }

    DateTime? departure;
    if (action == _RosterAction.editDeparture) {
      final initial = _departure(member) ?? widget.plannedEnd;
      final date = await showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: DateTime(initial.year - 100),
        lastDate: DateTime(initial.year + 100, 12, 31),
      );
      if (date == null || !mounted) return;
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(initial),
      );
      if (time == null || !mounted) return;
      departure = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    }

    await _write(
      (commands) => commands.setExpectedDeparture(member, departure),
      'Could not update expected departure.',
    );
  }

  DateTime? _departure(PlayerSession member) =>
      member.expectedDepartureAt == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(member.expectedDepartureAt!);

  Widget _memberTile(PlayerSession member, Player? profile) {
    final name = profile?.name ?? 'Player';
    final (status, actions) = switch (member.status) {
      AttendanceStatus.expected => ('Expected', [_RosterAction.arrive]),
      AttendanceStatus.present => (
        'Present',
        [_RosterAction.takeBreak, _RosterAction.depart],
      ),
      AttendanceStatus.waiting => (
        'Waiting',
        [_RosterAction.takeBreak, _RosterAction.depart],
      ),
      AttendanceStatus.onBreak => (
        'On break',
        [_RosterAction.returnFromBreak, _RosterAction.depart],
      ),
      AttendanceStatus.departed => ('Departed', [_RosterAction.arrive]),
      AttendanceStatus.playing => ('Playing', <_RosterAction>[]),
    };
    final departure = _departure(member);
    return ListTile(
      title: Text(name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(status),
          if (departure != null)
            Text(
              'Expected departure · ${formatSessionEnd(context, departure)}',
            ),
        ],
      ),
      trailing: PopupMenuButton<_RosterAction>(
        enabled: !_pending,
        tooltip: 'Roster actions for $name',
        onSelected: (action) => _perform(member, action),
        itemBuilder: (_) => [
          for (final action in [
            ...actions,
            _RosterAction.editDeparture,
            if (departure != null) _RosterAction.clearDeparture,
          ])
            PopupMenuItem(value: action, child: Text(action.label)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roster = rosterProvider(widget.sessionId);
    final members = ref.watch(roster);
    final players = ref.watch(playersProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Roster', style: Theme.of(context).textTheme.titleLarge),
        members.when(
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => TextButton(
            onPressed: () => ref.invalidate(roster),
            child: const Text('Could not load roster. Retry'),
          ),
          data: (members) => players.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => TextButton(
              onPressed: () => ref.invalidate(playersProvider),
              child: const Text('Could not load players. Retry'),
            ),
            data: (players) {
              final profiles = {
                for (final player in players) player.id: player,
              };
              final byPlayer = {
                for (final member in members) member.playerId: member,
              };
              final available = players
                  .where((player) => !byPlayer.containsKey(player.id))
                  .toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (available.isNotEmpty)
                    FilledButton.tonalIcon(
                      onPressed: _pending ? null : () => _pickPlayer(available),
                      icon: const Icon(Icons.person_add_outlined),
                      label: const Text('Add player'),
                    ),
                  if (members.isEmpty)
                    Text(
                      players.isEmpty
                          ? 'Create a player profile to add someone to the roster.'
                          : 'No players on the roster.',
                    ),
                  for (final player in players)
                    if (byPlayer[player.id] case final member?)
                      _memberTile(member, player),
                  for (final member in members)
                    if (!profiles.containsKey(member.playerId))
                      _memberTile(member, null),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
