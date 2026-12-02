import 'package:drift/drift.dart';

import '../badminton_queue_db.dart';

class PlayerRepository {
  const PlayerRepository(this._db);

  final CourtQueueDatabase _db;

  Stream<List<Player>> watchPlayers() {
    return (_db.select(_db.players)..orderBy([
          (table) => OrderingTerm.asc(table.name),
          (table) => OrderingTerm.asc(table.id),
        ]))
        .watch();
  }

  Stream<Player?> watchPlayer(String id) => _playerById(id).watchSingleOrNull();

  Future<void> createPlayer({required String cmdId, required Player player}) =>
      _runCommand(cmdId, () async {
        _validateSkill(player.skillLevel);
        await _db.into(_db.players).insert(player);
      });

  /// Replaces the profile, including clearing its avatar when it is null.
  Future<void> updatePlayer({required String cmdId, required Player player}) =>
      _runCommand(cmdId, () async {
        _validateSkill(player.skillLevel);
        final updated = await _db.update(_db.players).replace(player);
        if (!updated) throw StateError('Player ${player.id} does not exist');
      });

  Future<void> deletePlayer({
    required String cmdId,
    required String playerId,
  }) => _runCommand(cmdId, () async {
    final deleted = await (_db.delete(
      _db.players,
    )..where((row) => row.id.equals(playerId))).go();
    if (deleted == 0) throw StateError('Player $playerId does not exist');
  });

  SimpleSelectStatement<$PlayersTable, Player> _playerById(String id) =>
      _db.select(_db.players)..where((row) => row.id.equals(id));

  Future<void> _runCommand(String cmdId, Future<void> Function() action) =>
      _db.transaction(() async {
        final applied = await _db
            .into(_db.playerProfileCommands)
            .insertReturningOrNull(
              PlayerProfileCommandsCompanion.insert(cmdId: cmdId),
              mode: InsertMode.insertOrIgnore,
            );
        if (applied != null) await action();
      });

  void _validateSkill(int skillLevel) {
    RangeError.checkValueInInterval(skillLevel, 1, 4, 'skillLevel');
  }
}
