// Keep the Material API in the Flutter SDK for this scaffold.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/dashboard/presentation/session_dashboard_screen.dart';
import 'features/matches/presentation/live_matches_screen.dart';
import 'features/players/presentation/players_screen.dart';
import 'features/queue/presentation/queue_screen.dart';
import 'features/sessions/presentation/session_screen.dart';
import 'features/sessions/presentation/sessions_screen.dart';

void main() => runApp(const ProviderScope(child: CourtQueueApp()));

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const SessionsScreen(),
        routes: [
          GoRoute(
            path: 'sessions/:id',
            name: 'session',
            builder: (_, state) =>
                SessionScreen(id: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'dashboard',
                name: 'sessionDashboard',
                builder: (_, state) => SessionDashboardScreen(
                  sessionId: state.pathParameters['id']!,
                ),
              ),
              GoRoute(
                path: 'live-matches',
                name: 'sessionLiveMatches',
                builder: (_, state) =>
                    LiveMatchesScreen(sessionId: state.pathParameters['id']!),
              ),
              GoRoute(
                path: 'queue',
                name: 'sessionQueue',
                builder: (_, state) =>
                    QueueScreen(sessionId: state.pathParameters['id']!),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/players', builder: (_, _) => const PlayersScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class CourtQueueApp extends ConsumerWidget {
  const CourtQueueApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'CourtQueue',
      theme: ThemeData(useMaterial3: true),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
