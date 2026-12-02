import 'package:drift/drift.dart';

export 'src/player_repository.dart';

part 'badminton_queue_db.g.dart';

class Players extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get avatarPath => text().nullable()();
  IntColumn get skillLevel => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (skill_level BETWEEN 1 AND 4)'];
}

@DataClassName('AppliedPlayerProfileCommand')
class PlayerProfileCommands extends Table {
  TextColumn get cmdId => text()();

  @override
  Set<Column<Object>> get primaryKey => {cmdId};
}

@DriftDatabase(tables: [Players, PlayerProfileCommands])
class CourtQueueDatabase extends _$CourtQueueDatabase {
  CourtQueueDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(playerProfileCommands);
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
    },
  );
}
