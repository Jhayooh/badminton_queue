import 'dart:io';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/data/database_provider.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('feature providers share an overridable in-memory database', () async {
    final database = CourtQueueDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer.test(
      overrides: [databaseProvider.overrideWith((ref) => database)],
    );
    final featureProvider = FutureProvider(
      (ref) => ref.watch(databaseProvider.future),
    );

    expect(await container.read(featureProvider.future), same(database));
    expect(await container.read(databaseProvider.future), same(database));
  });

  test(
    'scope disposal closes the database and reopening retains data',
    () async {
      final directory = await Directory.systemTemp.createTemp('court_queue');
      addTearDown(() => directory.delete(recursive: true));
      final directoryOverride = databaseDirectoryProvider.overrideWith(
        (ref) => directory,
      );
      final first = ProviderContainer.test(overrides: [directoryOverride]);
      final database = await first.read(databaseProvider.future);
      expect(await first.read(databaseProvider.future), same(database));
      await database
          .into(database.players)
          .insert(
            PlayersCompanion.insert(id: 'alex', name: 'Alex', skillLevel: 1),
          );
      first.dispose();
      await Future<void>.delayed(Duration.zero);
      await expectLater(
        database.select(database.players).get(),
        throwsStateError,
      );

      final second = ProviderContainer.test(overrides: [directoryOverride]);
      final reopened = await second.read(databaseProvider.future);
      final player = await reopened.select(reopened.players).getSingle();
      expect(player.name, 'Alex');
      second.dispose();
      await Future<void>.delayed(Duration.zero);
    },
  );

  test('a SQLite opening failure becomes a provider error', () async {
    final directory = await Directory.systemTemp.createTemp('court_queue');
    addTearDown(() => directory.delete(recursive: true));
    await Directory.fromUri(directory.uri.resolve('court_queue.sqlite'))
        .create();
    final container = ProviderContainer.test(
      overrides: [databaseDirectoryProvider.overrideWith((ref) => directory)],
    );

    await expectLater(container.read(databaseProvider.future), throwsException);
    expect(container.read(databaseProvider).hasError, isTrue);
  });

  test('a directory lookup failure reaches database consumers', () async {
    final failure = StateError('Application support directory unavailable');
    final container = ProviderContainer.test(
      overrides: [
        databaseDirectoryProvider.overrideWith((ref) async => throw failure),
      ],
    );

    await expectLater(
      container.read(databaseProvider.future),
      throwsA(same(failure)),
    );
    expect(container.read(databaseProvider).error, same(failure));
  });

  test('a failed SQLite open preserves an unreadable database file', () async {
    final directory = await Directory.systemTemp.createTemp('court_queue');
    addTearDown(() => directory.delete(recursive: true));
    final file = File.fromUri(directory.uri.resolve('court_queue.sqlite'));
    final originalBytes = List<int>.filled(512, 65);
    await file.writeAsBytes(originalBytes);
    final container = ProviderContainer.test(
      overrides: [databaseDirectoryProvider.overrideWith((ref) => directory)],
    );

    await expectLater(container.read(databaseProvider.future), throwsException);
    expect(container.read(databaseProvider).hasError, isTrue);
    expect(await file.readAsBytes(), originalBytes);
  });
}
