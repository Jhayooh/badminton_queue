import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../sessions/domain/session_providers.dart';

final reorderSuggestionsProvider = NotifierProvider<ReorderSuggestions, void>(
  ReorderSuggestions.new,
);

class ReorderSuggestions extends Notifier<void> {
  static const _uuid = Uuid();

  @override
  void build() {}

  Future<bool> move({
    required String sessionId,
    required String courtId,
    required int version,
    required List<String> displayedIds,
    required int from,
    required int to,
  }) async {
    final orderedIds = List.of(displayedIds);
    orderedIds.insert(to, orderedIds.removeAt(from));
    final snapshot = sessionStateProvider(sessionId);
    final observed = Completer<bool>();
    final subscription = ref.listen(snapshot, (_, next) {
      if (observed.isCompleted) return;
      if (next.hasError) {
        observed.complete(false);
      } else if (next.asData case AsyncData(:final value)) {
        if (value == null || value.version > version) {
          observed.complete(value != null);
        }
      }
    }, fireImmediately: true);

    try {
      final repository = await ref.read(sessionRepositoryProvider.future);
      await repository.reorderCourtSuggestions(
        cmdId: _uuid.v4(),
        sessionId: sessionId,
        courtId: courtId,
        sessionVersion: version,
        orderedMatchIds: orderedIds,
        now: DateTime.now().toUtc(),
      );
      if (ref.mounted && await observed.future) return true;
    } catch (_) {
      // Refresh after a rejected transaction, including a stale version.
    } finally {
      subscription.close();
    }
    if (ref.mounted) ref.invalidate(snapshot);
    return false;
  }
}
