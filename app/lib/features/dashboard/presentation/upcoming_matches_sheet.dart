import 'package:badminton_queue_db/badminton_queue_db.dart' show MatchStatus;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/session_dashboard_provider.dart';

class UpcomingMatchesSheet extends ConsumerWidget {
  const UpcomingMatchesSheet({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(sessionDashboardProvider(sessionId));
    return SafeArea(
      top: false,
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            title: const Text('Upcoming matches'),
            trailing: IconButton(
              tooltip: 'Close upcoming matches',
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
            ),
          ),
          ...dashboard.when(
            loading: () => const [Center(child: CircularProgressIndicator())],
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
                return const [ListTile(title: Text('No upcoming matches.'))];
              }
              return [
                for (final court in courts) ...[
                  ListTile(title: Text('Court ${court.number}')),
                  for (final match in court.upcomingMatches)
                    ListTile(
                      key: ValueKey(match.id),
                      title: Text('${match.teamA} vs ${match.teamB}'),
                      subtitle: Text(switch (match.status) {
                        MatchStatus.suggested => 'Suggested',
                        MatchStatus.confirmed => 'Confirmed',
                        MatchStatus.ready => 'Ready',
                        _ => 'Unavailable',
                      }),
                    ),
                ],
              ];
            },
          ),
        ],
      ),
    );
  }
}
