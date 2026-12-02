import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/data/database_provider.dart';
import 'package:court_queue/features/players/domain/player_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a SQLite delete rejection rolls back the profile command', () async {
    final database = CourtQueueDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer.test(
      overrides: [databaseProvider.overrideWith((ref) => database)],
    );
    final commands = container.read(playerCommandsProvider.notifier);
    final repository = await container.read(playerRepositoryProvider.future);
    const original = Player(
      id: 'alex',
      name: 'Alex',
      skillLevel: 2,
      avatarPath: '/avatars/alex.png',
    );
    await repository.createPlayer(cmdId: 'seed', player: original);
    await commands.save(name: ' Avery ', skillLevel: 4, existing: original);
    final edited = original.copyWith(name: 'Avery', skillLevel: 4);
    expect(await repository.watchPlayer(original.id).first, edited);

    await database.customStatement('''
      CREATE TRIGGER reject_player_delete BEFORE DELETE ON players
      BEGIN
        SELECT RAISE(ABORT, 'Profile is referenced');
      END
    ''');
    await expectLater(
      commands.delete(original.id),
      throwsA(isA<SqliteException>()),
    );
    expect(await repository.watchPlayers().first, [edited]);
    expect(
      await database.select(database.playerProfileCommands).get(),
      hasLength(2),
    );

    await database.customStatement('DROP TRIGGER reject_player_delete');
    await commands.delete(original.id);
    expect(await repository.watchPlayers().first, isEmpty);
  });
}
