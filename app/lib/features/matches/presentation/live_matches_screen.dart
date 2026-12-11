// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sessions/domain/session_providers.dart';
import '../domain/live_matches_provider.dart';
import '../domain/match_cancellation.dart';
import '../domain/match_completion.dart';
import '../domain/match_start.dart';
import '../domain/match_suggestion.dart';
import '../domain/match_write.dart';
import '../domain/manual_match.dart';
import 'manual_match_screen.dart';
import 'match_elapsed.dart';

class LiveMatchesScreen extends ConsumerWidget {
  const LiveMatchesScreen({super.key, required this.sessionId, this.courtId});

  final String sessionId;
  final String? courtId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courtId = this.courtId;
    final matches = courtId == null
        ? ref.watch(liveMatchesProvider(sessionId))
        : ref.watch(courtLiveMatchesProvider((sessionId, courtId)));
    final court = courtId == null
        ? null
        : ref
              .watch(sessionStateProvider(sessionId))
              .asData
              ?.value
              ?.courts
              .where((court) => court.id == courtId)
              .firstOrNull;
    final completing = ref.watch(matchCompletionProvider);
    final starting = ref.watch(matchStartProvider);
    final pausing = ref.watch(matchPauseProvider);
    final cancelling = ref.watch(matchCancellationProvider);
    final writing = ref.watch(matchWriteProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          courtId == null
              ? 'Live matches'
              : court == null
              ? 'Court details'
              : 'Court ${court.number}',
        ),
        actions: [
          if (courtId == null && matches.asData?.value != null)
            TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => ManualMatchScreen(sessionId: sessionId),
                ),
              ),
              child: const Text('Manual match'),
            ),
        ],
      ),
      body: matches.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(sessionStateProvider(sessionId)),
            child: const Text('Could not load live matches. Retry'),
          ),
        ),
        data: (rows) {
          if (rows == null) {
            return const Center(child: Text('Session not found.'));
          }
          if (courtId != null && court == null) {
            return const Center(child: Text('Court not found.'));
          }
          if (courtId == null && rows.isEmpty) {
            return const Center(child: Text('No live matches.'));
          }
          return ListView(
            children: [
              if (court != null)
                ListTile(
                  title: Text(
                    !court.isOperational
                        ? 'Unavailable'
                        : rows.any((match) => match.isActive)
                        ? 'Occupied'
                        : 'Available',
                  ),
                ),
              if (rows.isEmpty) const ListTile(title: Text('No live matches.')),
              for (final match in rows)
                ListTile(
                  key: ValueKey(match.id),
                  trailing: match.isSuggested
                      ? null
                      : TextButton(
                          onPressed: writing.contains(match.id)
                              ? null
                              : () => _confirmCancellation(context, ref, match),
                          child: Text(switch (cancelling[match.id]) {
                            MatchCancellationStatus.pending => 'Cancelling…',
                            MatchCancellationStatus.failed =>
                              'Retry cancellation',
                            null => 'Cancel match',
                          }),
                        ),
                  title: Text(
                    match.courtNumber == null
                        ? 'Court unavailable'
                        : 'Court ${match.courtNumber}',
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${match.teamA} vs ${match.teamB}'),
                      if (cancelling[match.id] ==
                          MatchCancellationStatus.failed)
                        const Text('Could not cancel match.'),
                      if (match.isSuggested)
                        _suggestionControls(
                          context,
                          ref,
                          match,
                          writing.contains(match.id),
                        )
                      else if (match.isConfirmed || match.isReady) ...[
                        Text(match.isReady ? 'Ready' : 'Confirmed'),
                        if (starting[match.id] == MatchStartStatus.failed)
                          const Text('Could not start match.'),
                        TextButton(
                          onPressed: writing.contains(match.id)
                              ? null
                              : () => ref
                                    .read(matchStartProvider.notifier)
                                    .start(sessionId, match.id),
                          child: Text(switch (starting[match.id]) {
                            MatchStartStatus.pending => 'Starting…',
                            MatchStartStatus.failed => 'Retry start',
                            null => 'Start match',
                          }),
                        ),
                      ] else ...[
                        Text(formatMatchElapsed(match.elapsed)),
                        Text(
                          [
                            if (match.isPaused) 'Paused',
                            if (match.isOvertime) 'Overtime',
                            if (!match.isPaused && !match.isOvertime) 'Playing',
                          ].join(' · '),
                        ),
                        if (pausing[match.id] == MatchPauseStatus.failed)
                          Text(
                            match.isPaused
                                ? 'Could not resume match. Try again.'
                                : 'Could not pause match. Try again.',
                          ),
                        TextButton(
                          onPressed: writing.contains(match.id)
                              ? null
                              : () => ref
                                    .read(matchPauseProvider.notifier)
                                    .setPaused(
                                      sessionId,
                                      match.id,
                                      pause: !match.isPaused,
                                    ),
                          child: Text(
                            match.isPaused ? 'Resume match' : 'Pause match',
                          ),
                        ),
                        TextButton(
                          onPressed: writing.contains(match.id)
                              ? null
                              : () => _confirmCompletion(context, ref, match),
                          child: Text(
                            completing.contains(match.id)
                                ? 'Completing…'
                                : 'Complete match',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _suggestionControls(
    BuildContext context,
    WidgetRef ref,
    LiveMatchRow match,
    bool writing,
  ) {
    final validation = match.suggestionPreview?.validation;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Suggested'),
        if (match.suggestionOptionsFailed)
          TextButton(
            onPressed: () => ref
                .read(manualMatchCommandsProvider.notifier)
                .retryOptions(sessionId),
            child: const Text('Could not check suggestion. Retry'),
          )
        else if (validation == null)
          const Text('Suggestion cannot be confirmed right now.')
        else if (validation.isForbidden || validation.needsApproval)
          Text(validation.reason),
        TextButton(
          onPressed: writing || validation == null || validation.isForbidden
              ? null
              : () => _confirmSuggestion(
                  context,
                  ref,
                  match,
                  needsApproval: validation.needsApproval,
                ),
          child: Text(
            writing
                ? 'Confirming…'
                : validation?.needsApproval == true
                ? 'Review suggestion'
                : 'Confirm suggestion',
          ),
        ),
      ],
    );
  }

  Future<void> _confirmSuggestion(
    BuildContext context,
    WidgetRef ref,
    LiveMatchRow match, {
    required bool needsApproval,
  }) async {
    var approved = false;
    if (needsApproval) {
      approved =
          await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('Approve this lineup?'),
              content: Text(
                'Court ${match.courtNumber}\n${match.teamA} vs ${match.teamB}\n'
                '${match.suggestionPreview!.validation.reason}',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Approve and confirm'),
                ),
              ],
            ),
          ) ==
          true;
      if (!approved || !context.mounted) return;
    }
    try {
      await ref
          .read(matchSuggestionProvider.notifier)
          .confirm(sessionId, match, approved: approved);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not confirm suggestion. Review the lineup and try again.',
          ),
        ),
      );
    }
  }

  Future<void> _confirmCancellation(
    BuildContext context,
    WidgetRef ref,
    LiveMatchRow match,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel this match?'),
        content: Text('${match.teamA} vs ${match.teamB}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep match'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm cancellation'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await ref
        .read(matchCancellationProvider.notifier)
        .cancel(sessionId, match.id);
  }

  Future<void> _confirmCompletion(
    BuildContext context,
    WidgetRef ref,
    LiveMatchRow match,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Complete this match?'),
        content: Text('${match.teamA} vs ${match.teamB}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Complete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      final message = await ref
          .read(matchCompletionProvider.notifier)
          .complete(sessionId, match.id);
      if (message != null && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not complete match. Try again.')),
      );
    }
  }
}
