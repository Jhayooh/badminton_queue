// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../matches/presentation/match_elapsed.dart';
import '../domain/session_dashboard_provider.dart';

/// Material court presentation driven by the dashboard's court view model.
class CourtFallback extends StatelessWidget {
  const CourtFallback({super.key, required this.court});

  final CourtDashboard court;

  @override
  Widget build(BuildContext context) {
    final active = court.activeMatch;
    final upcoming = court.upcomingMatches.where(
      (match) => !match.isAutomaticSuggestion,
    );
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
        if (upcoming.isEmpty)
          const ListTile(title: Text('No upcoming matches.')),
        for (final match in upcoming)
          ListTile(title: Text('${match.teamA} vs ${match.teamB}')),
      ],
    );
  }
}
