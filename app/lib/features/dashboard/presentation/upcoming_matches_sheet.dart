import 'package:badminton_queue_db/badminton_queue_db.dart' show MatchStatus;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/reorder_suggestions.dart';
import '../domain/session_dashboard_provider.dart';

typedef _SuggestionMove = ({
  String courtId,
  int version,
  List<String> ids,
  int from,
});

class UpcomingMatchesSheet extends ConsumerStatefulWidget {
  const UpcomingMatchesSheet({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<UpcomingMatchesSheet> createState() =>
      _UpcomingMatchesSheetState();
}

class _UpcomingMatchesSheetState extends ConsumerState<UpcomingMatchesSheet> {
  bool _saving = false;
  bool _failed = false;

  Future<void> _move(_SuggestionMove move, int to) async {
    if (_saving || move.from == to || to < 0 || to >= move.ids.length) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    final success = await ref
        .read(reorderSuggestionsProvider.notifier)
        .move(
          sessionId: widget.sessionId,
          courtId: move.courtId,
          version: move.version,
          displayedIds: move.ids,
          from: move.from,
          to: to,
        );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _failed = !success;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = ref.watch(sessionDashboardProvider(widget.sessionId));
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('Upcoming matches'),
            trailing: IconButton(
              tooltip: 'Close upcoming matches',
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
            ),
          ),
          if (_failed)
            Semantics(
              liveRegion: true,
              child: const ListTile(
                title: Text('Could not reorder suggestions. Please try again.'),
              ),
            ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: dashboard.when(
                loading: () => const [
                  Center(child: CircularProgressIndicator()),
                ],
                error: (_, _) => const [
                  ListTile(title: Text('Could not load upcoming matches.')),
                ],
                data: (data) {
                  if (data == null) {
                    return const [ListTile(title: Text('Session not found.'))];
                  }
                  final courts = data.courts.where(
                    (court) => court.upcomingMatches.isNotEmpty,
                  );
                  if (courts.isEmpty) {
                    return const [
                      ListTile(title: Text('No upcoming matches.')),
                    ];
                  }
                  return [
                    for (final court in courts)
                      ..._courtRows(
                        court,
                        data.version,
                        enabled: !_saving && !dashboard.isLoading,
                      ),
                  ];
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Iterable<Widget> _courtRows(
    CourtDashboard court,
    int version, {
    required bool enabled,
  }) sync* {
    yield ListTile(title: Text('Court ${court.number}'));
    final ids = [
      for (final match in court.upcomingMatches)
        if (match.canReorder) match.id,
    ];
    for (final match in court.upcomingMatches) {
      final index = ids.indexOf(match.id);
      final move = (courtId: court.id, version: version, ids: ids, from: index);
      final canDrag = enabled && ids.length > 1;
      final title = '${match.teamA} vs ${match.teamB}';
      final tile = ListTile(
        key: ValueKey(match.id),
        title: Text(title),
        subtitle: Text(switch (match.status) {
          MatchStatus.suggested => 'Suggested',
          MatchStatus.confirmed => 'Confirmed',
          MatchStatus.ready => 'Ready',
          _ => 'Unavailable',
        }),
        trailing: index < 0
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Move up',
                    onPressed: enabled && index > 0
                        ? () => _move(move, index - 1)
                        : null,
                    icon: const Icon(Icons.arrow_upward),
                  ),
                  IconButton(
                    tooltip: 'Move down',
                    onPressed: enabled && index < ids.length - 1
                        ? () => _move(move, index + 1)
                        : null,
                    icon: const Icon(Icons.arrow_downward),
                  ),
                  if (canDrag)
                    LongPressDraggable<_SuggestionMove>(
                      data: move,
                      axis: Axis.vertical,
                      hitTestBehavior: HitTestBehavior.opaque,
                      maxSimultaneousDrags: 1,
                      feedback: Material(
                        key: const ValueKey('suggestion-drag-feedback'),
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 240),
                            child: Text(title),
                          ),
                        ),
                      ),
                      child: const SizedBox(
                        width: 48,
                        height: 48,
                        child: Tooltip(
                          message: 'Drag to reorder',
                          triggerMode: TooltipTriggerMode.manual,
                          child: Icon(Icons.drag_handle),
                        ),
                      ),
                    ),
                ],
              ),
      );
      if (index < 0) {
        yield tile;
      } else {
        yield DragTarget<_SuggestionMove>(
          key: ValueKey('reorder-target-${match.id}'),
          onWillAcceptWithDetails: (details) {
            final source = details.data;
            return canDrag &&
                source.courtId == court.id &&
                source.ids[source.from] != match.id &&
                source.ids.contains(match.id);
          },
          onAcceptWithDetails: (details) {
            final source = details.data;
            _move(source, source.ids.indexOf(match.id));
          },
          builder: (context, candidates, rejected) => Material(
            color: candidates.isEmpty
                ? Colors.transparent
                : Theme.of(context).colorScheme.secondaryContainer,
            child: tile,
          ),
        );
      }
    }
  }
}
