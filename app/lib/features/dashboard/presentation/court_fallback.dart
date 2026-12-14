// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../matches/presentation/match_elapsed.dart';
import '../domain/session_dashboard_provider.dart';

/// Material court presentation driven by the dashboard's court view model.
class CourtFallback extends StatelessWidget {
  const CourtFallback({super.key, required this.court, this.viewAction});

  final CourtDashboard court;
  final Widget? viewAction;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '2D court view',
    child: CourtSummary(court: court, viewAction: viewAction),
  );
}

class CourtSummary extends StatelessWidget {
  const CourtSummary({
    super.key,
    required this.court,
    this.viewAction,
    this.illustration,
  });

  final CourtDashboard court;
  final Widget? viewAction;
  final Widget? illustration;

  @override
  Widget build(BuildContext context) {
    final active = court.activeMatch;
    final upcoming = court.upcomingMatches.where(
      (match) => !match.isAutomaticSuggestion,
    );
    return Column(
      children: [
        ListTile(
          leading: Icon(
            court.isAvailable
                ? Icons.check_circle_outline
                : court.isOperational
                ? Icons.sports_tennis
                : Icons.block,
          ),
          title: Semantics(
            header: true,
            child: Text(
              'Court ${court.number}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          trailing: viewAction,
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
            leading: Icon(
              active.isPaused
                  ? Icons.pause_circle_outline
                  : Icons.play_circle_outline,
            ),
            trailing: active.isOvertime ? const Icon(Icons.schedule) : null,
            title: Text('${active.teamA} vs ${active.teamB}'),
            subtitle: Text(
              [
                formatMatchElapsed(active.elapsed),
                if (active.isPaused) 'Paused',
                if (active.isOvertime) 'Overtime',
              ].join(' · '),
              style: const TextStyle(
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        if (illustration != null) illustration!,
        const ListTile(title: Text('Upcoming matches')),
        if (upcoming.isEmpty)
          const ListTile(title: Text('No upcoming matches.')),
        for (final match in upcoming)
          ListTile(title: Text('${match.teamA} vs ${match.teamB}')),
      ],
    );
  }
}
