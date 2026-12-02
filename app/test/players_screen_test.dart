import 'dart:async';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:court_queue/features/players/domain/player_providers.dart';
import 'package:court_queue/main.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _alex = Player(
  id: 'alex',
  name: 'Alex',
  skillLevel: 2,
  avatarPath: '/avatars/alex.png',
);

class _PlayerRepository implements PlayerRepository {
  _PlayerRepository(this.players);

  List<Player> players;
  final updates = StreamController<List<Player>>();
  Future<void>? pendingWrite;
  final commandIds = <String>[];

  @override
  Stream<List<Player>> watchPlayers() async* {
    yield players;
    yield* updates.stream;
  }

  @override
  Stream<Player?> watchPlayer(String id) => throw UnimplementedError();

  @override
  Future<void> createPlayer({required String cmdId, required Player player}) =>
      _write(cmdId, () => [...players, player]);

  @override
  Future<void> updatePlayer({required String cmdId, required Player player}) =>
      _write(
        cmdId,
        () => [
          for (final current in players)
            if (current.id == player.id) player else current,
        ],
      );

  @override
  Future<void> deletePlayer({
    required String cmdId,
    required String playerId,
  }) => _write(
    cmdId,
    () => [
      for (final player in players)
        if (player.id != playerId) player,
    ],
  );

  Future<void> _write(String cmdId, List<Player> Function() change) async {
    commandIds.add(cmdId);
    await pendingWrite;
    players = change();
    updates.add(players);
  }
}

Future<_PlayerRepository> _openPlayers(
  WidgetTester tester, {
  List<Player> players = const [_alex],
}) async {
  final repository = _PlayerRepository(players);
  addTearDown(() => unawaited(repository.updates.close()));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [playerRepositoryProvider.overrideWith((ref) => repository)],
      child: const CourtQueueApp(),
    ),
  );
  await tester.tap(find.byTooltip('Players'));
  await tester.pumpAndSettle();
  return repository;
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

Future<void> _selectSkill(WidgetTester tester, int level) async {
  await tester.tap(find.byType(DropdownButtonFormField<int>));
  await tester.pumpAndSettle();
  await _tap(tester, '$level');
}

void main() {
  testWidgets('shows stored profiles and follows repository updates', (
    tester,
  ) async {
    final repository = await _openPlayers(tester);
    expect(find.widgetWithText(AppBar, 'Players'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Alex'), findsOneWidget);
    expect(find.text('Skill 2'), findsOneWidget);
    repository.updates.add([]);
    await tester.pumpAndSettle();
    expect(find.text('No players yet.'), findsOneWidget);
  });

  testWidgets('validates the form and shows success after create commits', (
    tester,
  ) async {
    final repository = await _openPlayers(tester, players: []);
    await _tap(tester, 'Add player');
    await tester.enterText(find.byType(TextFormField), '  ');
    await _tap(tester, 'Save');
    expect(find.text('Enter a player name.'), findsOneWidget);
    expect(find.text('Select a skill level.'), findsOneWidget);
    expect(repository.commandIds, isEmpty);

    await tester.enterText(find.byType(TextFormField), '  Bea  ');
    await _selectSkill(tester, 4);
    final commit = Completer<void>();
    repository.pendingWrite = commit.future;
    await _tap(tester, 'Save');
    expect(find.text('Player saved.'), findsNothing);
    expect(find.widgetWithText(ListTile, 'Bea'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Saving…'), findsOneWidget);
    commit.complete();
    await tester.pumpAndSettle();

    expect(find.text('Player saved.'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Bea'), findsOneWidget);
    expect(find.text('Skill 4'), findsOneWidget);
    expect(repository.players.single.id, isNot(repository.commandIds.single));
  });

  testWidgets('edits a profile and preserves its avatar', (tester) async {
    final repository = await _openPlayers(tester);
    await _tap(tester, 'Alex');
    expect(find.text('2'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Avery');
    await _selectSkill(tester, 1);
    final commit = Completer<void>();
    repository.pendingWrite = commit.future;
    await _tap(tester, 'Save');
    expect(find.text('Player saved.'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Saving…'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Alex'), findsOneWidget);
    expect(repository.players.single, _alex);

    commit.complete();
    await tester.pumpAndSettle();
    expect(find.text('Player saved.'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Avery'), findsOneWidget);
    expect(find.text('Skill 1'), findsOneWidget);
    expect(repository.players.single.id, _alex.id);
    expect(repository.players.single.avatarPath, _alex.avatarPath);
  });

  testWidgets(
    'delete requires confirmation and removes the committed profile',
    (tester) async {
      final repository = await _openPlayers(tester);
      await tester.tap(find.byTooltip('Delete Alex'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Alex?'), findsOneWidget);
      await _tap(tester, 'Cancel');
      expect(repository.commandIds, isEmpty);
      expect(find.widgetWithText(ListTile, 'Alex'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete Alex'));
      await tester.pumpAndSettle();
      final commit = Completer<void>();
      repository.pendingWrite = commit.future;
      await _tap(tester, 'Delete');
      expect(find.text('Player deleted.'), findsNothing);
      expect(find.widgetWithText(ListTile, 'Alex'), findsOneWidget);
      final pending = find.widgetWithText(FilledButton, 'Deleting…');
      expect(tester.widget<FilledButton>(pending).onPressed, isNull);
      expect(repository.commandIds, hasLength(1));

      commit.complete();
      await tester.pumpAndSettle();
      expect(find.text('Player deleted.'), findsOneWidget);
      expect(find.text('No players yet.'), findsOneWidget);
    },
  );

  testWidgets('failed create and edit retain form input and show no success', (
    tester,
  ) async {
    final repository = await _openPlayers(tester);
    await _tap(tester, 'Add player');
    await tester.enterText(find.byType(TextFormField), 'Bea');
    await _selectSkill(tester, 3);
    for (final name in ['Bea', 'Avery']) {
      if (name == 'Avery') {
        await _tap(tester, 'Alex');
        await tester.enterText(find.byType(TextFormField), name);
      }
      final commit = Completer<void>();
      repository.pendingWrite = commit.future;
      await _tap(tester, 'Save');
      commit.completeError(StateError('Write rejected'));
      await tester.pumpAndSettle();
      expect(find.text('Could not save player.'), findsOneWidget);
      expect(find.text('Player saved.'), findsNothing);
      expect(find.text(name), findsOneWidget);
      expect(repository.players.single, _alex);
      await _tap(tester, 'Cancel');
    }
    expect(repository.commandIds.toSet(), hasLength(2));
  });

  testWidgets('a rejected delete leaves the player visible', (tester) async {
    final repository = await _openPlayers(tester);
    final commit = Completer<void>();
    repository.pendingWrite = commit.future;
    await tester.tap(find.byTooltip('Delete Alex'));
    await tester.pumpAndSettle();
    await _tap(tester, 'Delete');
    commit.completeError(StateError('Delete rejected'));
    await tester.pumpAndSettle();
    expect(find.text('Could not delete player.'), findsOneWidget);
    expect(find.text('Player deleted.'), findsNothing);
    await _tap(tester, 'Cancel');
    expect(find.widgetWithText(ListTile, 'Alex'), findsOneWidget);
    expect(repository.players.single, _alex);
  });
}
