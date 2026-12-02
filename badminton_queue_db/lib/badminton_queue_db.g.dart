// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'badminton_queue_db.dart';

// ignore_for_file: type=lint
class $PlayersTable extends Players with TableInfo<$PlayersTable, Player> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarPathMeta = const VerificationMeta(
    'avatarPath',
  );
  @override
  late final GeneratedColumn<String> avatarPath = GeneratedColumn<String>(
    'avatar_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _skillLevelMeta = const VerificationMeta(
    'skillLevel',
  );
  @override
  late final GeneratedColumn<int> skillLevel = GeneratedColumn<int>(
    'skill_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, avatarPath, skillLevel];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'players';
  @override
  VerificationContext validateIntegrity(
    Insertable<Player> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('avatar_path')) {
      context.handle(
        _avatarPathMeta,
        avatarPath.isAcceptableOrUnknown(data['avatar_path']!, _avatarPathMeta),
      );
    }
    if (data.containsKey('skill_level')) {
      context.handle(
        _skillLevelMeta,
        skillLevel.isAcceptableOrUnknown(data['skill_level']!, _skillLevelMeta),
      );
    } else if (isInserting) {
      context.missing(_skillLevelMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Player map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Player(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      avatarPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_path'],
      ),
      skillLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}skill_level'],
      )!,
    );
  }

  @override
  $PlayersTable createAlias(String alias) {
    return $PlayersTable(attachedDatabase, alias);
  }
}

class Player extends DataClass implements Insertable<Player> {
  final String id;
  final String name;
  final String? avatarPath;
  final int skillLevel;
  const Player({
    required this.id,
    required this.name,
    this.avatarPath,
    required this.skillLevel,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || avatarPath != null) {
      map['avatar_path'] = Variable<String>(avatarPath);
    }
    map['skill_level'] = Variable<int>(skillLevel);
    return map;
  }

  PlayersCompanion toCompanion(bool nullToAbsent) {
    return PlayersCompanion(
      id: Value(id),
      name: Value(name),
      avatarPath: avatarPath == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarPath),
      skillLevel: Value(skillLevel),
    );
  }

  factory Player.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Player(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      avatarPath: serializer.fromJson<String?>(json['avatarPath']),
      skillLevel: serializer.fromJson<int>(json['skillLevel']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'avatarPath': serializer.toJson<String?>(avatarPath),
      'skillLevel': serializer.toJson<int>(skillLevel),
    };
  }

  Player copyWith({
    String? id,
    String? name,
    Value<String?> avatarPath = const Value.absent(),
    int? skillLevel,
  }) => Player(
    id: id ?? this.id,
    name: name ?? this.name,
    avatarPath: avatarPath.present ? avatarPath.value : this.avatarPath,
    skillLevel: skillLevel ?? this.skillLevel,
  );
  Player copyWithCompanion(PlayersCompanion data) {
    return Player(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      avatarPath: data.avatarPath.present
          ? data.avatarPath.value
          : this.avatarPath,
      skillLevel: data.skillLevel.present
          ? data.skillLevel.value
          : this.skillLevel,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Player(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('skillLevel: $skillLevel')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, avatarPath, skillLevel);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Player &&
          other.id == this.id &&
          other.name == this.name &&
          other.avatarPath == this.avatarPath &&
          other.skillLevel == this.skillLevel);
}

class PlayersCompanion extends UpdateCompanion<Player> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> avatarPath;
  final Value<int> skillLevel;
  final Value<int> rowid;
  const PlayersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.skillLevel = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlayersCompanion.insert({
    required String id,
    required String name,
    this.avatarPath = const Value.absent(),
    required int skillLevel,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       skillLevel = Value(skillLevel);
  static Insertable<Player> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? avatarPath,
    Expression<int>? skillLevel,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (avatarPath != null) 'avatar_path': avatarPath,
      if (skillLevel != null) 'skill_level': skillLevel,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlayersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? avatarPath,
    Value<int>? skillLevel,
    Value<int>? rowid,
  }) {
    return PlayersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarPath: avatarPath ?? this.avatarPath,
      skillLevel: skillLevel ?? this.skillLevel,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (avatarPath.present) {
      map['avatar_path'] = Variable<String>(avatarPath.value);
    }
    if (skillLevel.present) {
      map['skill_level'] = Variable<int>(skillLevel.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('skillLevel: $skillLevel, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlayerProfileCommandsTable extends PlayerProfileCommands
    with TableInfo<$PlayerProfileCommandsTable, AppliedPlayerProfileCommand> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayerProfileCommandsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cmdIdMeta = const VerificationMeta('cmdId');
  @override
  late final GeneratedColumn<String> cmdId = GeneratedColumn<String>(
    'cmd_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [cmdId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'player_profile_commands';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppliedPlayerProfileCommand> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cmd_id')) {
      context.handle(
        _cmdIdMeta,
        cmdId.isAcceptableOrUnknown(data['cmd_id']!, _cmdIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cmdIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cmdId};
  @override
  AppliedPlayerProfileCommand map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppliedPlayerProfileCommand(
      cmdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cmd_id'],
      )!,
    );
  }

  @override
  $PlayerProfileCommandsTable createAlias(String alias) {
    return $PlayerProfileCommandsTable(attachedDatabase, alias);
  }
}

class AppliedPlayerProfileCommand extends DataClass
    implements Insertable<AppliedPlayerProfileCommand> {
  final String cmdId;
  const AppliedPlayerProfileCommand({required this.cmdId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cmd_id'] = Variable<String>(cmdId);
    return map;
  }

  PlayerProfileCommandsCompanion toCompanion(bool nullToAbsent) {
    return PlayerProfileCommandsCompanion(cmdId: Value(cmdId));
  }

  factory AppliedPlayerProfileCommand.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppliedPlayerProfileCommand(
      cmdId: serializer.fromJson<String>(json['cmdId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'cmdId': serializer.toJson<String>(cmdId)};
  }

  AppliedPlayerProfileCommand copyWith({String? cmdId}) =>
      AppliedPlayerProfileCommand(cmdId: cmdId ?? this.cmdId);
  AppliedPlayerProfileCommand copyWithCompanion(
    PlayerProfileCommandsCompanion data,
  ) {
    return AppliedPlayerProfileCommand(
      cmdId: data.cmdId.present ? data.cmdId.value : this.cmdId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppliedPlayerProfileCommand(')
          ..write('cmdId: $cmdId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => cmdId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppliedPlayerProfileCommand && other.cmdId == this.cmdId);
}

class PlayerProfileCommandsCompanion
    extends UpdateCompanion<AppliedPlayerProfileCommand> {
  final Value<String> cmdId;
  final Value<int> rowid;
  const PlayerProfileCommandsCompanion({
    this.cmdId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlayerProfileCommandsCompanion.insert({
    required String cmdId,
    this.rowid = const Value.absent(),
  }) : cmdId = Value(cmdId);
  static Insertable<AppliedPlayerProfileCommand> custom({
    Expression<String>? cmdId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cmdId != null) 'cmd_id': cmdId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlayerProfileCommandsCompanion copyWith({
    Value<String>? cmdId,
    Value<int>? rowid,
  }) {
    return PlayerProfileCommandsCompanion(
      cmdId: cmdId ?? this.cmdId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cmdId.present) {
      map['cmd_id'] = Variable<String>(cmdId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayerProfileCommandsCompanion(')
          ..write('cmdId: $cmdId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$CourtQueueDatabase extends GeneratedDatabase {
  _$CourtQueueDatabase(QueryExecutor e) : super(e);
  $CourtQueueDatabaseManager get managers => $CourtQueueDatabaseManager(this);
  late final $PlayersTable players = $PlayersTable(this);
  late final $PlayerProfileCommandsTable playerProfileCommands =
      $PlayerProfileCommandsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    players,
    playerProfileCommands,
  ];
}

typedef $$PlayersTableCreateCompanionBuilder =
    PlayersCompanion Function({
      required String id,
      required String name,
      Value<String?> avatarPath,
      required int skillLevel,
      Value<int> rowid,
    });
typedef $$PlayersTableUpdateCompanionBuilder =
    PlayersCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> avatarPath,
      Value<int> skillLevel,
      Value<int> rowid,
    });

class $$PlayersTableFilterComposer
    extends Composer<_$CourtQueueDatabase, $PlayersTable> {
  $$PlayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get skillLevel => $composableBuilder(
    column: $table.skillLevel,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlayersTableOrderingComposer
    extends Composer<_$CourtQueueDatabase, $PlayersTable> {
  $$PlayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get skillLevel => $composableBuilder(
    column: $table.skillLevel,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayersTableAnnotationComposer
    extends Composer<_$CourtQueueDatabase, $PlayersTable> {
  $$PlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get skillLevel => $composableBuilder(
    column: $table.skillLevel,
    builder: (column) => column,
  );
}

class $$PlayersTableTableManager
    extends
        RootTableManager<
          _$CourtQueueDatabase,
          $PlayersTable,
          Player,
          $$PlayersTableFilterComposer,
          $$PlayersTableOrderingComposer,
          $$PlayersTableAnnotationComposer,
          $$PlayersTableCreateCompanionBuilder,
          $$PlayersTableUpdateCompanionBuilder,
          (Player, BaseReferences<_$CourtQueueDatabase, $PlayersTable, Player>),
          Player,
          PrefetchHooks Function()
        > {
  $$PlayersTableTableManager(_$CourtQueueDatabase db, $PlayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<int> skillLevel = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlayersCompanion(
                id: id,
                name: name,
                avatarPath: avatarPath,
                skillLevel: skillLevel,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> avatarPath = const Value.absent(),
                required int skillLevel,
                Value<int> rowid = const Value.absent(),
              }) => PlayersCompanion.insert(
                id: id,
                name: name,
                avatarPath: avatarPath,
                skillLevel: skillLevel,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayersTable, Player>(table),
                  BaseReferences<_$CourtQueueDatabase, $PlayersTable, Player>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$CourtQueueDatabase,
      $PlayersTable,
      Player,
      $$PlayersTableFilterComposer,
      $$PlayersTableOrderingComposer,
      $$PlayersTableAnnotationComposer,
      $$PlayersTableCreateCompanionBuilder,
      $$PlayersTableUpdateCompanionBuilder,
      (Player, BaseReferences<_$CourtQueueDatabase, $PlayersTable, Player>),
      Player,
      PrefetchHooks Function()
    >;
typedef $$PlayerProfileCommandsTableCreateCompanionBuilder =
    PlayerProfileCommandsCompanion Function({
      required String cmdId,
      Value<int> rowid,
    });
typedef $$PlayerProfileCommandsTableUpdateCompanionBuilder =
    PlayerProfileCommandsCompanion Function({
      Value<String> cmdId,
      Value<int> rowid,
    });

class $$PlayerProfileCommandsTableFilterComposer
    extends Composer<_$CourtQueueDatabase, $PlayerProfileCommandsTable> {
  $$PlayerProfileCommandsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cmdId => $composableBuilder(
    column: $table.cmdId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlayerProfileCommandsTableOrderingComposer
    extends Composer<_$CourtQueueDatabase, $PlayerProfileCommandsTable> {
  $$PlayerProfileCommandsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cmdId => $composableBuilder(
    column: $table.cmdId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayerProfileCommandsTableAnnotationComposer
    extends Composer<_$CourtQueueDatabase, $PlayerProfileCommandsTable> {
  $$PlayerProfileCommandsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cmdId =>
      $composableBuilder(column: $table.cmdId, builder: (column) => column);
}

class $$PlayerProfileCommandsTableTableManager
    extends
        RootTableManager<
          _$CourtQueueDatabase,
          $PlayerProfileCommandsTable,
          AppliedPlayerProfileCommand,
          $$PlayerProfileCommandsTableFilterComposer,
          $$PlayerProfileCommandsTableOrderingComposer,
          $$PlayerProfileCommandsTableAnnotationComposer,
          $$PlayerProfileCommandsTableCreateCompanionBuilder,
          $$PlayerProfileCommandsTableUpdateCompanionBuilder,
          (
            AppliedPlayerProfileCommand,
            BaseReferences<
              _$CourtQueueDatabase,
              $PlayerProfileCommandsTable,
              AppliedPlayerProfileCommand
            >,
          ),
          AppliedPlayerProfileCommand,
          PrefetchHooks Function()
        > {
  $$PlayerProfileCommandsTableTableManager(
    _$CourtQueueDatabase db,
    $PlayerProfileCommandsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayerProfileCommandsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PlayerProfileCommandsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PlayerProfileCommandsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> cmdId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlayerProfileCommandsCompanion(cmdId: cmdId, rowid: rowid),
          createCompanionCallback:
              ({
                required String cmdId,
                Value<int> rowid = const Value.absent(),
              }) => PlayerProfileCommandsCompanion.insert(
                cmdId: cmdId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PlayerProfileCommandsTable,
                    AppliedPlayerProfileCommand
                  >(table),
                  BaseReferences<
                    _$CourtQueueDatabase,
                    $PlayerProfileCommandsTable,
                    AppliedPlayerProfileCommand
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlayerProfileCommandsTableProcessedTableManager =
    ProcessedTableManager<
      _$CourtQueueDatabase,
      $PlayerProfileCommandsTable,
      AppliedPlayerProfileCommand,
      $$PlayerProfileCommandsTableFilterComposer,
      $$PlayerProfileCommandsTableOrderingComposer,
      $$PlayerProfileCommandsTableAnnotationComposer,
      $$PlayerProfileCommandsTableCreateCompanionBuilder,
      $$PlayerProfileCommandsTableUpdateCompanionBuilder,
      (
        AppliedPlayerProfileCommand,
        BaseReferences<
          _$CourtQueueDatabase,
          $PlayerProfileCommandsTable,
          AppliedPlayerProfileCommand
        >,
      ),
      AppliedPlayerProfileCommand,
      PrefetchHooks Function()
    >;

class $CourtQueueDatabaseManager {
  final _$CourtQueueDatabase _db;
  $CourtQueueDatabaseManager(this._db);
  $$PlayersTableTableManager get players =>
      $$PlayersTableTableManager(_db, _db.players);
  $$PlayerProfileCommandsTableTableManager get playerProfileCommands =>
      $$PlayerProfileCommandsTableTableManager(_db, _db.playerProfileCommands);
}
