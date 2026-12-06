import 'package:flutter_riverpod/flutter_riverpod.dart';

final matchWriteProvider = NotifierProvider<MatchWrite, Set<String>>(
  MatchWrite.new,
);

class MatchWrite extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  bool tryAcquire(String matchId) {
    if (state.contains(matchId)) return false;
    state = {...state, matchId};
    return true;
  }

  void release(String matchId) {
    state = {...state}..remove(matchId);
  }
}
