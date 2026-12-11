import 'package:flutter/foundation.dart' show listEquals;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../matches/presentation/live_matches_screen.dart';
import '../../matches/presentation/match_elapsed.dart';
import '../../sessions/domain/session_providers.dart';
import '../domain/session_dashboard_provider.dart';
import 'upcoming_matches_sheet.dart';

class SessionDashboardScreen extends ConsumerWidget {
  const SessionDashboardScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(sessionDashboardProvider(sessionId));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Session dashboard'),
        actions: [
          IconButton(
            tooltip: 'Show upcoming matches',
            icon: const Icon(Icons.event_note),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              useSafeArea: true,
              isScrollControlled: true,
              builder: (_) => UpcomingMatchesSheet(sessionId: sessionId),
            ),
          ),
        ],
      ),
      body: dashboard.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(sessionStateProvider(sessionId)),
            child: const Text('Could not load dashboard. Retry'),
          ),
        ),
        data: (data) {
          if (data == null) {
            return const Center(child: Text('Session not found.'));
          }
          final waiting = ListView(
            shrinkWrap: true,
            children: [
              if (data.courts.isEmpty) ...[
                const ListTile(title: Text('No courts configured.')),
                const Divider(),
              ],
              const ListTile(title: Text('Waiting players')),
              if (data.waitingPlayers.isEmpty)
                const ListTile(title: Text('No players waiting.')),
              for (final player in data.waitingPlayers)
                ListTile(title: Text(player.name)),
            ],
          );
          if (data.courts.isEmpty) return waiting;
          return Column(
            children: [
              Expanded(
                flex: 2,
                child: _CourtPager(
                  key: ValueKey(sessionId),
                  courts: data.courts,
                  onOpenCourt: (court) => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => LiveMatchesScreen(
                        sessionId: sessionId,
                        courtId: court.id,
                      ),
                    ),
                  ),
                ),
              ),
              const Divider(),
              Flexible(child: waiting),
            ],
          );
        },
      ),
    );
  }
}

class _CourtPager extends StatefulWidget {
  const _CourtPager({
    super.key,
    required this.courts,
    required this.onOpenCourt,
  });

  final List<CourtDashboard> courts;
  final ValueChanged<CourtDashboard> onOpenCourt;

  @override
  State<_CourtPager> createState() => _CourtPagerState();
}

class _CourtPagerState extends State<_CourtPager> {
  var _index = 0;
  var _controller = PageController(keepPage: false);

  @override
  void didUpdateWidget(covariant _CourtPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldIds = oldWidget.courts.map((court) => court.id).toList();
    final ids = widget.courts.map((court) => court.id).toList();
    if (listEquals(oldIds, ids)) return;

    final retainedIndex = ids.indexOf(oldIds[_index]);
    _index = retainedIndex < 0
        ? _index.clamp(0, ids.length - 1)
        : retainedIndex;
    _controller.dispose();
    _controller = PageController(initialPage: _index, keepPage: false);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final courts = widget.courts;
    return Column(
      children: [
        if (courts.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: 'Previous court',
                onPressed: _index > 0 ? () => _goToPage(_index - 1) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Semantics(
                liveRegion: true,
                child: Text('${_index + 1} of ${courts.length}'),
              ),
              IconButton(
                tooltip: 'Next court',
                onPressed: _index < courts.length - 1
                    ? () => _goToPage(_index + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        TextButton(
          onPressed: () => widget.onOpenCourt(courts[_index]),
          child: const Text('Court details'),
        ),
        Expanded(
          child: PageView.builder(
            key: ObjectKey(_controller),
            controller: _controller,
            itemCount: courts.length,
            onPageChanged: (index) => setState(() => _index = index),
            itemBuilder: (context, index) => SingleChildScrollView(
              primary: false,
              child: _CourtSummary(court: courts[index]),
            ),
          ),
        ),
      ],
    );
  }
}

class _CourtSummary extends StatelessWidget {
  const _CourtSummary({required this.court});

  final CourtDashboard court;

  @override
  Widget build(BuildContext context) {
    final active = court.activeMatch;
    return Column(
      children: [
        ListTile(
          title: Text('Court ${court.number}'),
          subtitle: Text(
            court.isAvailable
                ? 'Available'
                : court.isOperational
                ? 'Occupied'
                : 'Unavailable',
          ),
        ),
        if (active != null)
          ListTile(
            title: Text('${active.teamA} vs ${active.teamB}'),
            subtitle: Text(
              [
                formatMatchElapsed(active.elapsed),
                if (active.isPaused) 'Paused',
                if (active.isOvertime) 'Overtime',
              ].join(' · '),
            ),
          ),
        const ListTile(title: Text('Upcoming matches')),
        if (court.upcomingMatches.isEmpty)
          const ListTile(title: Text('No upcoming matches.')),
        for (final match in court.upcomingMatches)
          ListTile(title: Text('${match.teamA} vs ${match.teamB}')),
      ],
    );
  }
}
