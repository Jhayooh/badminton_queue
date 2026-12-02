import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../data/database_provider.dart';

final playerRepositoryProvider = FutureProvider<PlayerRepository>((ref) async {
  return PlayerRepository(await ref.watch(databaseProvider.future));
}, retry: (_, _) => null);

final playersProvider = StreamProvider.autoDispose<List<Player>>((ref) async* {
  final repository = await ref.watch(playerRepositoryProvider.future);
  yield* repository.watchPlayers();
}, retry: (_, _) => null);

final playerCommandsProvider = NotifierProvider<PlayerCommands, void>(
  PlayerCommands.new,
);

class PlayerCommands extends Notifier<void> {
  static const _uuid = Uuid();

  @override
  void build() {}

  Future<void> save({
    required String name,
    required int skillLevel,
    Player? existing,
  }) async {
    final repository = await ref.read(playerRepositoryProvider.future);
    final player = Player(
      id: existing?.id ?? _uuid.v4(),
      name: name.trim(),
      skillLevel: skillLevel,
      avatarPath: existing?.avatarPath,
    );
    final cmdId = _uuid.v4();
    if (existing == null) {
      await repository.createPlayer(cmdId: cmdId, player: player);
    } else {
      await repository.updatePlayer(cmdId: cmdId, player: player);
    }
  }

  Future<void> delete(String playerId) async {
    final repository = await ref.read(playerRepositoryProvider.future);
    await repository.deletePlayer(cmdId: _uuid.v4(), playerId: playerId);
  }
}
