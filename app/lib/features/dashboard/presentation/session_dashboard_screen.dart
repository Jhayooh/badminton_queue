import 'package:flutter/foundation.dart' show listEquals;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../matches/presentation/live_matches_screen.dart';
import '../../matches/presentation/match_elapsed.dart';
import '../../queue/domain/waiting_queue_provider.dart';
import '../../queue/presentation/waiting_player_tile.dart';
import '../../sessions/domain/session_providers.dart';
import '../domain/session_dashboard_provider.dart';
import 'upcoming_matches_sheet.dart';

class SessionDashboardScreen extends ConsumerWidget {
  const SessionDashboardScreen({super.key, required this.sessionId});

  static const _twoPaneMinWidth = 840.0;

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(sessionDashboardProvider(sessionId));
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _twoPaneMinWidth;
        return _buildDashboard(context, ref, dashboard, isWide: isWide);
      },
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<SessionDashboard?> dashboard, {
    required bool isWide,
  }) {
    final showUpcomingInPane = isWide && dashboard.asData?.value != null;
    void showUpcoming() => showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => UpcomingMatchesSheet(sessionId: sessionId),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Session dashboard'),
        actions: [
          if (!showUpcomingInPane)
            IconButton(
              tooltip: 'Show upcoming matches',
              icon: const Icon(Icons.event_note),
              onPressed: showUpcoming,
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
            primary: false,
            shrinkWrap: !isWide,
            children: [
              if (!isWide && data.courts.isEmpty) ...[
                const ListTile(title: Text('No courts configured.')),
                const Divider(),
              ],
              if (isWide)
                ListTile(
                  leading: const Icon(Icons.event_note),
                  title: const Text('Show upcoming matches'),
                  onTap: showUpcoming,
                ),
              _WaitingPlayerStrip(players: data.waitingPlayers),
            ],
          );
          if (!isWide && data.courts.isEmpty) return waiting;
          // Keep the pager mounted when the layout changes direction.
          return Flex(
            direction: isWide ? Axis.horizontal : Axis.vertical,
            children: [
              Expanded(
                flex: isWide ? 1 : 2,
                child: data.courts.isEmpty
                    ? const Center(child: Text('No courts configured.'))
                    : _CourtPager(
                        key: ValueKey(sessionId),
                        courts: data.courts,
                        isCompact: !isWide,
                        onOpenCourt: (court) =>
                            Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (_) => LiveMatchesScreen(
                                  sessionId: sessionId,
                                  courtId: court.id,
                                ),
                              ),
                            ),
                      ),
              ),
              if (isWide) const VerticalDivider() else const Divider(),
              Flexible(
                fit: isWide ? FlexFit.tight : FlexFit.loose,
                child: waiting,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WaitingPlayerStrip extends StatelessWidget {
  const _WaitingPlayerStrip({required this.players});

  final List<WaitingPlayer> players;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Column(
      children: [
        ListTile(
          title: Semantics(header: true, child: const Text('Waiting players')),
        ),
        if (players.isEmpty)
          const ListTile(title: Text('No players waiting.'))
        else
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              primary: false,
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final player in players)
                    SizedBox(
                      key: ValueKey(player.id),
                      width: constraints.maxWidth.clamp(0.0, 240.0),
                      child: Card(
                        child: WaitingPlayerTile(player: player, now: now),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _CourtPager extends StatefulWidget {
  const _CourtPager({
    super.key,
    required this.courts,
    required this.isCompact,
    required this.onOpenCourt,
  });

  final List<CourtDashboard> courts;
  final bool isCompact;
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
  Widget build(BuildContext context) => LayoutBuilder(builder: _buildPager);

  Widget _buildPager(BuildContext context, BoxConstraints constraints) {
    final courts = widget.courts;
    // Leave room for the scrollable court summary when height is limited.
    final useIconForDetails =
        widget.isCompact &&
        constraints.maxHeight < 3 * kMinInteractiveDimension;
    void openDetails() => widget.onOpenCourt(courts[_index]);

    return Column(
      children: [
        if (courts.length > 1 || useIconForDetails)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (courts.length > 1) ...[
                IconButton(
                  tooltip: 'Previous court',
                  onPressed: _index > 0 ? () => _goToPage(_index - 1) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Flexible(
                  child: Semantics(
                    liveRegion: true,
                    child: Text('${_index + 1} of ${courts.length}'),
                  ),
                ),
                IconButton(
                  tooltip: 'Next court',
                  onPressed: _index < courts.length - 1
                      ? () => _goToPage(_index + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
              if (useIconForDetails)
                IconButton(
                  tooltip: 'Court details',
                  onPressed: openDetails,
                  icon: const Icon(Icons.info_outline),
                ),
            ],
          ),
        if (!useIconForDetails)
          TextButton(
            onPressed: openDetails,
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
