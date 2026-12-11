// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../matches/presentation/match_elapsed.dart';
import '../../sessions/domain/session_providers.dart';
import '../domain/session_dashboard_provider.dart';

class SessionDashboardScreen extends ConsumerWidget {
  const SessionDashboardScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(sessionDashboardProvider(sessionId));
    return Scaffold(
      appBar: AppBar(title: const Text('Session dashboard')),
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
          return ListView(
            children: [
              if (data.courts.isEmpty)
                const ListTile(title: Text('No courts configured.')),
              for (final court in data.courts) _CourtSummary(court: court),
              const Divider(),
              const ListTile(title: Text('Waiting players')),
              if (data.waitingPlayers.isEmpty)
                const ListTile(title: Text('No players waiting.')),
              for (final player in data.waitingPlayers)
                ListTile(title: Text(player.name)),
            ],
          );
        },
      ),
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
