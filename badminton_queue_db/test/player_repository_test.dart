import 'dart:async';
import 'dart:io';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  const player = Player(
    id: '00000000-0000-4000-8000-000000000001',
    name: 'Alex',
    avatarPath: 'avatars/alex.png',
    skillLevel: 1,
  );

  PlayerRepository openMemoryRepository() {
    final db = CourtQueueDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    return PlayerRepository(db);
  }

  test('watch queries reflect create, update, and delete', () async {
    final repository = openMemoryRepository();
    final list = StreamIterator(repository.watchPlayers());
    final single = StreamIterator(repository.watchPlayer(player.id));
    addTearDown(list.cancel);
    addTearDown(single.cancel);

    Future<void> expectProfiles(Player? expected) async {
      expect(await list.moveNext(), isTrue);
      expect(list.current, expected == null ? isEmpty : [expected]);
      expect(await single.moveNext(), isTrue);
      expect(single.current, expected);
    }

    await expectProfiles(null);
    final created = expectProfiles(player);
    await repository.createPlayer(cmdId: 'create', player: player);
    await created;

    final edited = Player(id: player.id, name: 'Al', skillLevel: 4);
    final updated = expectProfiles(edited);
    await repository.updatePlayer(cmdId: 'update', player: edited);
    await updated;

    final deleted = expectProfiles(null);
    await repository.deletePlayer(cmdId: 'delete', playerId: player.id);
    await deleted;
  });

  test('invalid skill rolls back each command and allows retry', () async {
    final repository = openMemoryRepository();
    final tooLow = player.copyWith(skillLevel: 0);
    await expectLater(
      repository.createPlayer(cmdId: 'create', player: tooLow),
      throwsRangeError,
    );
    expect(await repository.watchPlayer(player.id).first, isNull);
    await repository.createPlayer(cmdId: 'create', player: player);

    final tooHigh = player.copyWith(skillLevel: 5);
    await expectLater(
      repository.updatePlayer(cmdId: 'update', player: tooHigh),
      throwsRangeError,
    );
    expect(await repository.watchPlayer(player.id).first, player);
    final edited = player.copyWith(skillLevel: 3);
    await repository.updatePlayer(cmdId: 'update', player: edited);
    expect(await repository.watchPlayer(player.id).first, edited);
  });

  test('duplicate command IDs are no-ops across profile commands', () async {
    final repository = openMemoryRepository();
    await Future.wait([
      repository.createPlayer(cmdId: 'create', player: player),
      repository.createPlayer(cmdId: 'create', player: player),
    ]);
    final edited = player.copyWith(name: 'Al');
    await repository.updatePlayer(cmdId: 'update', player: edited);
    await repository.updatePlayer(cmdId: 'update', player: player);
    await repository.deletePlayer(cmdId: 'create', playerId: player.id);
    expect(await repository.watchPlayer(player.id).first, edited);
    await repository.deletePlayer(cmdId: 'delete', playerId: player.id);
    await repository.deletePlayer(cmdId: 'delete', playerId: player.id);
    await repository.createPlayer(cmdId: 'create', player: player);
    expect(await repository.watchPlayers().first, isEmpty);
  });

  test('a duplicate player insert leaves its command ID available', () async {
    final repository = openMemoryRepository();
    await repository.createPlayer(cmdId: 'create', player: player);

    final second = player.copyWith(id: '00000000-0000-4000-8000-000000000002');
    await expectLater(
      repository.createPlayer(cmdId: 'create-second', player: player),
      throwsA(isA<SqliteException>()),
    );
    expect(await repository.watchPlayers().first, [player]);

    await repository.createPlayer(cmdId: 'create-second', player: second);
    expect(await repository.watchPlayers().first, [player, second]);
  });

  test('missing profile commands can be retried after creation', () async {
    final repository = openMemoryRepository();
    final edited = player.copyWith(name: 'Al');

    await expectLater(
      repository.updatePlayer(cmdId: 'update', player: edited),
      throwsStateError,
    );
    await expectLater(
      repository.deletePlayer(cmdId: 'delete', playerId: player.id),
      throwsStateError,
    );

    await repository.createPlayer(cmdId: 'create', player: player);
    await repository.updatePlayer(cmdId: 'update', player: edited);
    expect(await repository.watchPlayer(player.id).first, edited);

    await repository.deletePlayer(cmdId: 'delete', playerId: player.id);
    expect(await repository.watchPlayer(player.id).first, isNull);
  });

  test(
    'migration preserves v1 profiles and command IDs survive reopening',
    () async {
      final directory = await Directory.systemTemp.createTemp('courtqueue_v1_');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/courtqueue.sqlite');
      final legacyFile = NativeDatabase(
        file,
        setup: (db) {
          db.execute('''
          CREATE TABLE players (
            id TEXT NOT NULL PRIMARY KEY,
            name TEXT NOT NULL,
            avatar_path TEXT,
            skill_level INTEGER NOT NULL,
            CHECK (skill_level BETWEEN 1 AND 4)
          );
          PRAGMA user_version = 1;
        ''');
          db.execute('INSERT INTO players VALUES (?, ?, ?, ?)', [
            player.id,
            player.name,
            player.avatarPath,
            player.skillLevel,
          ]);
        },
      );
      final migrated = CourtQueueDatabase(legacyFile);
      final migratedRepository = PlayerRepository(migrated);
      final edited = player.copyWith(name: 'Al');
      try {
        expect(await migratedRepository.watchPlayers().first, [player]);
        await migratedRepository.updatePlayer(cmdId: 'update', player: edited);
      } finally {
        await migrated.close();
      }

      final reopened = CourtQueueDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final reopenedRepository = PlayerRepository(reopened);
      await reopenedRepository.updatePlayer(cmdId: 'update', player: player);
      expect(await reopenedRepository.watchPlayers().first, [edited]);
    },
  );
}
