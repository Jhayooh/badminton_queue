// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'badminton_queue_db.dart';

// ignore_for_file: type=lint
class $AppliedCommandsTable extends AppliedCommands
    with TableInfo<$AppliedCommandsTable, AppliedCommand> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppliedCommandsTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'applied_commands';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppliedCommand> instance, {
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
  AppliedCommand map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppliedCommand(
      cmdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cmd_id'],
      )!,
    );
  }

  @override
  $AppliedCommandsTable createAlias(String alias) {
    return $AppliedCommandsTable(attachedDatabase, alias);
  }
}

class AppliedCommand extends DataClass implements Insertable<AppliedCommand> {
  final String cmdId;
  const AppliedCommand({required this.cmdId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cmd_id'] = Variable<String>(cmdId);
    return map;
  }

  AppliedCommandsCompanion toCompanion(bool nullToAbsent) {
    return AppliedCommandsCompanion(cmdId: Value(cmdId));
  }

  factory AppliedCommand.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppliedCommand(cmdId: serializer.fromJson<String>(json['cmdId']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'cmdId': serializer.toJson<String>(cmdId)};
  }

  AppliedCommand copyWith({String? cmdId}) =>
      AppliedCommand(cmdId: cmdId ?? this.cmdId);
  AppliedCommand copyWithCompanion(AppliedCommandsCompanion data) {
    return AppliedCommand(
      cmdId: data.cmdId.present ? data.cmdId.value : this.cmdId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppliedCommand(')
          ..write('cmdId: $cmdId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => cmdId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppliedCommand && other.cmdId == this.cmdId);
}

class AppliedCommandsCompanion extends UpdateCompanion<AppliedCommand> {
  final Value<String> cmdId;
  final Value<int> rowid;
  const AppliedCommandsCompanion({
    this.cmdId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppliedCommandsCompanion.insert({
    required String cmdId,
    this.rowid = const Value.absent(),
  }) : cmdId = Value(cmdId);
  static Insertable<AppliedCommand> custom({
    Expression<String>? cmdId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cmdId != null) 'cmd_id': cmdId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppliedCommandsCompanion copyWith({Value<String>? cmdId, Value<int>? rowid}) {
    return AppliedCommandsCompanion(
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
    return (StringBuffer('AppliedCommandsCompanion(')
          ..write('cmdId: $cmdId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions with TableInfo<$SessionsTable, Session> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<SessionStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SessionStatus>($SessionsTable.$converterstatus);
  static const VerificationMeta _plannedStartAtMeta = const VerificationMeta(
    'plannedStartAt',
  );
  @override
  late final GeneratedColumn<int> plannedStartAt = GeneratedColumn<int>(
    'planned_start_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plannedEndAtMeta = const VerificationMeta(
    'plannedEndAt',
  );
  @override
  late final GeneratedColumn<int> plannedEndAt = GeneratedColumn<int>(
    'planned_end_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualStartAtMeta = const VerificationMeta(
    'actualStartAt',
  );
  @override
  late final GeneratedColumn<int> actualStartAt = GeneratedColumn<int>(
    'actual_start_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualEndAtMeta = const VerificationMeta(
    'actualEndAt',
  );
  @override
  late final GeneratedColumn<int> actualEndAt = GeneratedColumn<int>(
    'actual_end_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultMatchDurationMinutesMeta =
      const VerificationMeta('defaultMatchDurationMinutes');
  @override
  late final GeneratedColumn<int> defaultMatchDurationMinutes =
      GeneratedColumn<int>(
        'default_match_duration_minutes',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _billingCountOverrideMeta =
      const VerificationMeta('billingCountOverride');
  @override
  late final GeneratedColumn<int> billingCountOverride = GeneratedColumn<int>(
    'billing_count_override',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NULL CHECK (billing_count_override > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    status,
    plannedStartAt,
    plannedEndAt,
    actualStartAt,
    actualEndAt,
    defaultMatchDurationMinutes,
    version,
    deletedAt,
    billingCountOverride,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Session> instance, {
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
    if (data.containsKey('planned_start_at')) {
      context.handle(
        _plannedStartAtMeta,
        plannedStartAt.isAcceptableOrUnknown(
          data['planned_start_at']!,
          _plannedStartAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_plannedStartAtMeta);
    }
    if (data.containsKey('planned_end_at')) {
      context.handle(
        _plannedEndAtMeta,
        plannedEndAt.isAcceptableOrUnknown(
          data['planned_end_at']!,
          _plannedEndAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_plannedEndAtMeta);
    }
    if (data.containsKey('actual_start_at')) {
      context.handle(
        _actualStartAtMeta,
        actualStartAt.isAcceptableOrUnknown(
          data['actual_start_at']!,
          _actualStartAtMeta,
        ),
      );
    }
    if (data.containsKey('actual_end_at')) {
      context.handle(
        _actualEndAtMeta,
        actualEndAt.isAcceptableOrUnknown(
          data['actual_end_at']!,
          _actualEndAtMeta,
        ),
      );
    }
    if (data.containsKey('default_match_duration_minutes')) {
      context.handle(
        _defaultMatchDurationMinutesMeta,
        defaultMatchDurationMinutes.isAcceptableOrUnknown(
          data['default_match_duration_minutes']!,
          _defaultMatchDurationMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultMatchDurationMinutesMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('billing_count_override')) {
      context.handle(
        _billingCountOverrideMeta,
        billingCountOverride.isAcceptableOrUnknown(
          data['billing_count_override']!,
          _billingCountOverrideMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Session map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Session(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      status: $SessionsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      plannedStartAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned_start_at'],
      )!,
      plannedEndAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned_end_at'],
      )!,
      actualStartAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_start_at'],
      ),
      actualEndAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_end_at'],
      ),
      defaultMatchDurationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_match_duration_minutes'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      billingCountOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}billing_count_override'],
      ),
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SessionStatus, String, String> $converterstatus =
      const EnumNameConverter<SessionStatus>(SessionStatus.values);
}

class Session extends DataClass implements Insertable<Session> {
  final String id;
  final String name;
  final SessionStatus status;
  final int plannedStartAt;
  final int plannedEndAt;
  final int? actualStartAt;
  final int? actualEndAt;
  final int defaultMatchDurationMinutes;
  final int version;
  final int? deletedAt;
  final int? billingCountOverride;
  const Session({
    required this.id,
    required this.name,
    required this.status,
    required this.plannedStartAt,
    required this.plannedEndAt,
    this.actualStartAt,
    this.actualEndAt,
    required this.defaultMatchDurationMinutes,
    required this.version,
    this.deletedAt,
    this.billingCountOverride,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    {
      map['status'] = Variable<String>(
        $SessionsTable.$converterstatus.toSql(status),
      );
    }
    map['planned_start_at'] = Variable<int>(plannedStartAt);
    map['planned_end_at'] = Variable<int>(plannedEndAt);
    if (!nullToAbsent || actualStartAt != null) {
      map['actual_start_at'] = Variable<int>(actualStartAt);
    }
    if (!nullToAbsent || actualEndAt != null) {
      map['actual_end_at'] = Variable<int>(actualEndAt);
    }
    map['default_match_duration_minutes'] = Variable<int>(
      defaultMatchDurationMinutes,
    );
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    if (!nullToAbsent || billingCountOverride != null) {
      map['billing_count_override'] = Variable<int>(billingCountOverride);
    }
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      name: Value(name),
      status: Value(status),
      plannedStartAt: Value(plannedStartAt),
      plannedEndAt: Value(plannedEndAt),
      actualStartAt: actualStartAt == null && nullToAbsent
          ? const Value.absent()
          : Value(actualStartAt),
      actualEndAt: actualEndAt == null && nullToAbsent
          ? const Value.absent()
          : Value(actualEndAt),
      defaultMatchDurationMinutes: Value(defaultMatchDurationMinutes),
      version: Value(version),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      billingCountOverride: billingCountOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(billingCountOverride),
    );
  }

  factory Session.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Session(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      status: $SessionsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      plannedStartAt: serializer.fromJson<int>(json['plannedStartAt']),
      plannedEndAt: serializer.fromJson<int>(json['plannedEndAt']),
      actualStartAt: serializer.fromJson<int?>(json['actualStartAt']),
      actualEndAt: serializer.fromJson<int?>(json['actualEndAt']),
      defaultMatchDurationMinutes: serializer.fromJson<int>(
        json['defaultMatchDurationMinutes'],
      ),
      version: serializer.fromJson<int>(json['version']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      billingCountOverride: serializer.fromJson<int?>(
        json['billingCountOverride'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'status': serializer.toJson<String>(
        $SessionsTable.$converterstatus.toJson(status),
      ),
      'plannedStartAt': serializer.toJson<int>(plannedStartAt),
      'plannedEndAt': serializer.toJson<int>(plannedEndAt),
      'actualStartAt': serializer.toJson<int?>(actualStartAt),
      'actualEndAt': serializer.toJson<int?>(actualEndAt),
      'defaultMatchDurationMinutes': serializer.toJson<int>(
        defaultMatchDurationMinutes,
      ),
      'version': serializer.toJson<int>(version),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'billingCountOverride': serializer.toJson<int?>(billingCountOverride),
    };
  }

  Session copyWith({
    String? id,
    String? name,
    SessionStatus? status,
    int? plannedStartAt,
    int? plannedEndAt,
    Value<int?> actualStartAt = const Value.absent(),
    Value<int?> actualEndAt = const Value.absent(),
    int? defaultMatchDurationMinutes,
    int? version,
    Value<int?> deletedAt = const Value.absent(),
    Value<int?> billingCountOverride = const Value.absent(),
  }) => Session(
    id: id ?? this.id,
    name: name ?? this.name,
    status: status ?? this.status,
    plannedStartAt: plannedStartAt ?? this.plannedStartAt,
    plannedEndAt: plannedEndAt ?? this.plannedEndAt,
    actualStartAt: actualStartAt.present
        ? actualStartAt.value
        : this.actualStartAt,
    actualEndAt: actualEndAt.present ? actualEndAt.value : this.actualEndAt,
    defaultMatchDurationMinutes:
        defaultMatchDurationMinutes ?? this.defaultMatchDurationMinutes,
    version: version ?? this.version,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    billingCountOverride: billingCountOverride.present
        ? billingCountOverride.value
        : this.billingCountOverride,
  );
  Session copyWithCompanion(SessionsCompanion data) {
    return Session(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      status: data.status.present ? data.status.value : this.status,
      plannedStartAt: data.plannedStartAt.present
          ? data.plannedStartAt.value
          : this.plannedStartAt,
      plannedEndAt: data.plannedEndAt.present
          ? data.plannedEndAt.value
          : this.plannedEndAt,
      actualStartAt: data.actualStartAt.present
          ? data.actualStartAt.value
          : this.actualStartAt,
      actualEndAt: data.actualEndAt.present
          ? data.actualEndAt.value
          : this.actualEndAt,
      defaultMatchDurationMinutes: data.defaultMatchDurationMinutes.present
          ? data.defaultMatchDurationMinutes.value
          : this.defaultMatchDurationMinutes,
      version: data.version.present ? data.version.value : this.version,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      billingCountOverride: data.billingCountOverride.present
          ? data.billingCountOverride.value
          : this.billingCountOverride,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Session(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('status: $status, ')
          ..write('plannedStartAt: $plannedStartAt, ')
          ..write('plannedEndAt: $plannedEndAt, ')
          ..write('actualStartAt: $actualStartAt, ')
          ..write('actualEndAt: $actualEndAt, ')
          ..write('defaultMatchDurationMinutes: $defaultMatchDurationMinutes, ')
          ..write('version: $version, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('billingCountOverride: $billingCountOverride')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    status,
    plannedStartAt,
    plannedEndAt,
    actualStartAt,
    actualEndAt,
    defaultMatchDurationMinutes,
    version,
    deletedAt,
    billingCountOverride,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Session &&
          other.id == this.id &&
          other.name == this.name &&
          other.status == this.status &&
          other.plannedStartAt == this.plannedStartAt &&
          other.plannedEndAt == this.plannedEndAt &&
          other.actualStartAt == this.actualStartAt &&
          other.actualEndAt == this.actualEndAt &&
          other.defaultMatchDurationMinutes ==
              this.defaultMatchDurationMinutes &&
          other.version == this.version &&
          other.deletedAt == this.deletedAt &&
          other.billingCountOverride == this.billingCountOverride);
}

class SessionsCompanion extends UpdateCompanion<Session> {
  final Value<String> id;
  final Value<String> name;
  final Value<SessionStatus> status;
  final Value<int> plannedStartAt;
  final Value<int> plannedEndAt;
  final Value<int?> actualStartAt;
  final Value<int?> actualEndAt;
  final Value<int> defaultMatchDurationMinutes;
  final Value<int> version;
  final Value<int?> deletedAt;
  final Value<int?> billingCountOverride;
  final Value<int> rowid;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.status = const Value.absent(),
    this.plannedStartAt = const Value.absent(),
    this.plannedEndAt = const Value.absent(),
    this.actualStartAt = const Value.absent(),
    this.actualEndAt = const Value.absent(),
    this.defaultMatchDurationMinutes = const Value.absent(),
    this.version = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.billingCountOverride = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionsCompanion.insert({
    required String id,
    required String name,
    required SessionStatus status,
    required int plannedStartAt,
    required int plannedEndAt,
    this.actualStartAt = const Value.absent(),
    this.actualEndAt = const Value.absent(),
    required int defaultMatchDurationMinutes,
    this.version = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.billingCountOverride = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       status = Value(status),
       plannedStartAt = Value(plannedStartAt),
       plannedEndAt = Value(plannedEndAt),
       defaultMatchDurationMinutes = Value(defaultMatchDurationMinutes);
  static Insertable<Session> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? status,
    Expression<int>? plannedStartAt,
    Expression<int>? plannedEndAt,
    Expression<int>? actualStartAt,
    Expression<int>? actualEndAt,
    Expression<int>? defaultMatchDurationMinutes,
    Expression<int>? version,
    Expression<int>? deletedAt,
    Expression<int>? billingCountOverride,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (status != null) 'status': status,
      if (plannedStartAt != null) 'planned_start_at': plannedStartAt,
      if (plannedEndAt != null) 'planned_end_at': plannedEndAt,
      if (actualStartAt != null) 'actual_start_at': actualStartAt,
      if (actualEndAt != null) 'actual_end_at': actualEndAt,
      if (defaultMatchDurationMinutes != null)
        'default_match_duration_minutes': defaultMatchDurationMinutes,
      if (version != null) 'version': version,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (billingCountOverride != null)
        'billing_count_override': billingCountOverride,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<SessionStatus>? status,
    Value<int>? plannedStartAt,
    Value<int>? plannedEndAt,
    Value<int?>? actualStartAt,
    Value<int?>? actualEndAt,
    Value<int>? defaultMatchDurationMinutes,
    Value<int>? version,
    Value<int?>? deletedAt,
    Value<int?>? billingCountOverride,
    Value<int>? rowid,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      status: status ?? this.status,
      plannedStartAt: plannedStartAt ?? this.plannedStartAt,
      plannedEndAt: plannedEndAt ?? this.plannedEndAt,
      actualStartAt: actualStartAt ?? this.actualStartAt,
      actualEndAt: actualEndAt ?? this.actualEndAt,
      defaultMatchDurationMinutes:
          defaultMatchDurationMinutes ?? this.defaultMatchDurationMinutes,
      version: version ?? this.version,
      deletedAt: deletedAt ?? this.deletedAt,
      billingCountOverride: billingCountOverride ?? this.billingCountOverride,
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
    if (status.present) {
      map['status'] = Variable<String>(
        $SessionsTable.$converterstatus.toSql(status.value),
      );
    }
    if (plannedStartAt.present) {
      map['planned_start_at'] = Variable<int>(plannedStartAt.value);
    }
    if (plannedEndAt.present) {
      map['planned_end_at'] = Variable<int>(plannedEndAt.value);
    }
    if (actualStartAt.present) {
      map['actual_start_at'] = Variable<int>(actualStartAt.value);
    }
    if (actualEndAt.present) {
      map['actual_end_at'] = Variable<int>(actualEndAt.value);
    }
    if (defaultMatchDurationMinutes.present) {
      map['default_match_duration_minutes'] = Variable<int>(
        defaultMatchDurationMinutes.value,
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (billingCountOverride.present) {
      map['billing_count_override'] = Variable<int>(billingCountOverride.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('status: $status, ')
          ..write('plannedStartAt: $plannedStartAt, ')
          ..write('plannedEndAt: $plannedEndAt, ')
          ..write('actualStartAt: $actualStartAt, ')
          ..write('actualEndAt: $actualEndAt, ')
          ..write('defaultMatchDurationMinutes: $defaultMatchDurationMinutes, ')
          ..write('version: $version, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('billingCountOverride: $billingCountOverride, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BillingSnapshotsTable extends BillingSnapshots
    with TableInfo<$BillingSnapshotsTable, BillingSnapshot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillingSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id)',
    ),
  );
  static const VerificationMeta _finalizedAtMeta = const VerificationMeta(
    'finalizedAt',
  );
  @override
  late final GeneratedColumn<int> finalizedAt = GeneratedColumn<int>(
    'finalized_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courtTotalMeta = const VerificationMeta(
    'courtTotal',
  );
  @override
  late final GeneratedColumn<int> courtTotal = GeneratedColumn<int>(
    'court_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shuttleTotalMeta = const VerificationMeta(
    'shuttleTotal',
  );
  @override
  late final GeneratedColumn<int> shuttleTotal = GeneratedColumn<int>(
    'shuttle_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expenseTotalMeta = const VerificationMeta(
    'expenseTotal',
  );
  @override
  late final GeneratedColumn<int> expenseTotal = GeneratedColumn<int>(
    'expense_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _billingCountMeta = const VerificationMeta(
    'billingCount',
  );
  @override
  late final GeneratedColumn<int> billingCount = GeneratedColumn<int>(
    'billing_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _billingCountOverrideMeta =
      const VerificationMeta('billingCountOverride');
  @override
  late final GeneratedColumn<int> billingCountOverride = GeneratedColumn<int>(
    'billing_count_override',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _adjustedTotalCentavosMeta =
      const VerificationMeta('adjustedTotalCentavos');
  @override
  late final GeneratedColumn<String> adjustedTotalCentavos =
      GeneratedColumn<String>(
        'adjusted_total_centavos',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _shortfallCentavosMeta = const VerificationMeta(
    'shortfallCentavos',
  );
  @override
  late final GeneratedColumn<String> shortfallCentavos =
      GeneratedColumn<String>(
        'shortfall_centavos',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _surplusCentavosMeta = const VerificationMeta(
    'surplusCentavos',
  );
  @override
  late final GeneratedColumn<String> surplusCentavos = GeneratedColumn<String>(
    'surplus_centavos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _duesJsonMeta = const VerificationMeta(
    'duesJson',
  );
  @override
  late final GeneratedColumn<String> duesJson = GeneratedColumn<String>(
    'dues_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    finalizedAt,
    courtTotal,
    shuttleTotal,
    expenseTotal,
    billingCount,
    billingCountOverride,
    adjustedTotalCentavos,
    shortfallCentavos,
    surplusCentavos,
    duesJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'billing_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillingSnapshot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('finalized_at')) {
      context.handle(
        _finalizedAtMeta,
        finalizedAt.isAcceptableOrUnknown(
          data['finalized_at']!,
          _finalizedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_finalizedAtMeta);
    }
    if (data.containsKey('court_total')) {
      context.handle(
        _courtTotalMeta,
        courtTotal.isAcceptableOrUnknown(data['court_total']!, _courtTotalMeta),
      );
    } else if (isInserting) {
      context.missing(_courtTotalMeta);
    }
    if (data.containsKey('shuttle_total')) {
      context.handle(
        _shuttleTotalMeta,
        shuttleTotal.isAcceptableOrUnknown(
          data['shuttle_total']!,
          _shuttleTotalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_shuttleTotalMeta);
    }
    if (data.containsKey('expense_total')) {
      context.handle(
        _expenseTotalMeta,
        expenseTotal.isAcceptableOrUnknown(
          data['expense_total']!,
          _expenseTotalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expenseTotalMeta);
    }
    if (data.containsKey('billing_count')) {
      context.handle(
        _billingCountMeta,
        billingCount.isAcceptableOrUnknown(
          data['billing_count']!,
          _billingCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_billingCountMeta);
    }
    if (data.containsKey('billing_count_override')) {
      context.handle(
        _billingCountOverrideMeta,
        billingCountOverride.isAcceptableOrUnknown(
          data['billing_count_override']!,
          _billingCountOverrideMeta,
        ),
      );
    }
    if (data.containsKey('adjusted_total_centavos')) {
      context.handle(
        _adjustedTotalCentavosMeta,
        adjustedTotalCentavos.isAcceptableOrUnknown(
          data['adjusted_total_centavos']!,
          _adjustedTotalCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_adjustedTotalCentavosMeta);
    }
    if (data.containsKey('shortfall_centavos')) {
      context.handle(
        _shortfallCentavosMeta,
        shortfallCentavos.isAcceptableOrUnknown(
          data['shortfall_centavos']!,
          _shortfallCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_shortfallCentavosMeta);
    }
    if (data.containsKey('surplus_centavos')) {
      context.handle(
        _surplusCentavosMeta,
        surplusCentavos.isAcceptableOrUnknown(
          data['surplus_centavos']!,
          _surplusCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_surplusCentavosMeta);
    }
    if (data.containsKey('dues_json')) {
      context.handle(
        _duesJsonMeta,
        duesJson.isAcceptableOrUnknown(data['dues_json']!, _duesJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_duesJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId};
  @override
  BillingSnapshot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillingSnapshot(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      finalizedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}finalized_at'],
      )!,
      courtTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}court_total'],
      )!,
      shuttleTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shuttle_total'],
      )!,
      expenseTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expense_total'],
      )!,
      billingCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}billing_count'],
      )!,
      billingCountOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}billing_count_override'],
      ),
      adjustedTotalCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adjusted_total_centavos'],
      )!,
      shortfallCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shortfall_centavos'],
      )!,
      surplusCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}surplus_centavos'],
      )!,
      duesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dues_json'],
      )!,
    );
  }

  @override
  $BillingSnapshotsTable createAlias(String alias) {
    return $BillingSnapshotsTable(attachedDatabase, alias);
  }
}

class BillingSnapshot extends DataClass implements Insertable<BillingSnapshot> {
  final String sessionId;
  final int finalizedAt;
  final int courtTotal;
  final int shuttleTotal;
  final int expenseTotal;
  final int billingCount;
  final int? billingCountOverride;
  final String adjustedTotalCentavos;
  final String shortfallCentavos;
  final String surplusCentavos;
  final String duesJson;
  const BillingSnapshot({
    required this.sessionId,
    required this.finalizedAt,
    required this.courtTotal,
    required this.shuttleTotal,
    required this.expenseTotal,
    required this.billingCount,
    this.billingCountOverride,
    required this.adjustedTotalCentavos,
    required this.shortfallCentavos,
    required this.surplusCentavos,
    required this.duesJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['finalized_at'] = Variable<int>(finalizedAt);
    map['court_total'] = Variable<int>(courtTotal);
    map['shuttle_total'] = Variable<int>(shuttleTotal);
    map['expense_total'] = Variable<int>(expenseTotal);
    map['billing_count'] = Variable<int>(billingCount);
    if (!nullToAbsent || billingCountOverride != null) {
      map['billing_count_override'] = Variable<int>(billingCountOverride);
    }
    map['adjusted_total_centavos'] = Variable<String>(adjustedTotalCentavos);
    map['shortfall_centavos'] = Variable<String>(shortfallCentavos);
    map['surplus_centavos'] = Variable<String>(surplusCentavos);
    map['dues_json'] = Variable<String>(duesJson);
    return map;
  }

  BillingSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return BillingSnapshotsCompanion(
      sessionId: Value(sessionId),
      finalizedAt: Value(finalizedAt),
      courtTotal: Value(courtTotal),
      shuttleTotal: Value(shuttleTotal),
      expenseTotal: Value(expenseTotal),
      billingCount: Value(billingCount),
      billingCountOverride: billingCountOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(billingCountOverride),
      adjustedTotalCentavos: Value(adjustedTotalCentavos),
      shortfallCentavos: Value(shortfallCentavos),
      surplusCentavos: Value(surplusCentavos),
      duesJson: Value(duesJson),
    );
  }

  factory BillingSnapshot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillingSnapshot(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      finalizedAt: serializer.fromJson<int>(json['finalizedAt']),
      courtTotal: serializer.fromJson<int>(json['courtTotal']),
      shuttleTotal: serializer.fromJson<int>(json['shuttleTotal']),
      expenseTotal: serializer.fromJson<int>(json['expenseTotal']),
      billingCount: serializer.fromJson<int>(json['billingCount']),
      billingCountOverride: serializer.fromJson<int?>(
        json['billingCountOverride'],
      ),
      adjustedTotalCentavos: serializer.fromJson<String>(
        json['adjustedTotalCentavos'],
      ),
      shortfallCentavos: serializer.fromJson<String>(json['shortfallCentavos']),
      surplusCentavos: serializer.fromJson<String>(json['surplusCentavos']),
      duesJson: serializer.fromJson<String>(json['duesJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'finalizedAt': serializer.toJson<int>(finalizedAt),
      'courtTotal': serializer.toJson<int>(courtTotal),
      'shuttleTotal': serializer.toJson<int>(shuttleTotal),
      'expenseTotal': serializer.toJson<int>(expenseTotal),
      'billingCount': serializer.toJson<int>(billingCount),
      'billingCountOverride': serializer.toJson<int?>(billingCountOverride),
      'adjustedTotalCentavos': serializer.toJson<String>(adjustedTotalCentavos),
      'shortfallCentavos': serializer.toJson<String>(shortfallCentavos),
      'surplusCentavos': serializer.toJson<String>(surplusCentavos),
      'duesJson': serializer.toJson<String>(duesJson),
    };
  }

  BillingSnapshot copyWith({
    String? sessionId,
    int? finalizedAt,
    int? courtTotal,
    int? shuttleTotal,
    int? expenseTotal,
    int? billingCount,
    Value<int?> billingCountOverride = const Value.absent(),
    String? adjustedTotalCentavos,
    String? shortfallCentavos,
    String? surplusCentavos,
    String? duesJson,
  }) => BillingSnapshot(
    sessionId: sessionId ?? this.sessionId,
    finalizedAt: finalizedAt ?? this.finalizedAt,
    courtTotal: courtTotal ?? this.courtTotal,
    shuttleTotal: shuttleTotal ?? this.shuttleTotal,
    expenseTotal: expenseTotal ?? this.expenseTotal,
    billingCount: billingCount ?? this.billingCount,
    billingCountOverride: billingCountOverride.present
        ? billingCountOverride.value
        : this.billingCountOverride,
    adjustedTotalCentavos: adjustedTotalCentavos ?? this.adjustedTotalCentavos,
    shortfallCentavos: shortfallCentavos ?? this.shortfallCentavos,
    surplusCentavos: surplusCentavos ?? this.surplusCentavos,
    duesJson: duesJson ?? this.duesJson,
  );
  BillingSnapshot copyWithCompanion(BillingSnapshotsCompanion data) {
    return BillingSnapshot(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      finalizedAt: data.finalizedAt.present
          ? data.finalizedAt.value
          : this.finalizedAt,
      courtTotal: data.courtTotal.present
          ? data.courtTotal.value
          : this.courtTotal,
      shuttleTotal: data.shuttleTotal.present
          ? data.shuttleTotal.value
          : this.shuttleTotal,
      expenseTotal: data.expenseTotal.present
          ? data.expenseTotal.value
          : this.expenseTotal,
      billingCount: data.billingCount.present
          ? data.billingCount.value
          : this.billingCount,
      billingCountOverride: data.billingCountOverride.present
          ? data.billingCountOverride.value
          : this.billingCountOverride,
      adjustedTotalCentavos: data.adjustedTotalCentavos.present
          ? data.adjustedTotalCentavos.value
          : this.adjustedTotalCentavos,
      shortfallCentavos: data.shortfallCentavos.present
          ? data.shortfallCentavos.value
          : this.shortfallCentavos,
      surplusCentavos: data.surplusCentavos.present
          ? data.surplusCentavos.value
          : this.surplusCentavos,
      duesJson: data.duesJson.present ? data.duesJson.value : this.duesJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillingSnapshot(')
          ..write('sessionId: $sessionId, ')
          ..write('finalizedAt: $finalizedAt, ')
          ..write('courtTotal: $courtTotal, ')
          ..write('shuttleTotal: $shuttleTotal, ')
          ..write('expenseTotal: $expenseTotal, ')
          ..write('billingCount: $billingCount, ')
          ..write('billingCountOverride: $billingCountOverride, ')
          ..write('adjustedTotalCentavos: $adjustedTotalCentavos, ')
          ..write('shortfallCentavos: $shortfallCentavos, ')
          ..write('surplusCentavos: $surplusCentavos, ')
          ..write('duesJson: $duesJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sessionId,
    finalizedAt,
    courtTotal,
    shuttleTotal,
    expenseTotal,
    billingCount,
    billingCountOverride,
    adjustedTotalCentavos,
    shortfallCentavos,
    surplusCentavos,
    duesJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillingSnapshot &&
          other.sessionId == this.sessionId &&
          other.finalizedAt == this.finalizedAt &&
          other.courtTotal == this.courtTotal &&
          other.shuttleTotal == this.shuttleTotal &&
          other.expenseTotal == this.expenseTotal &&
          other.billingCount == this.billingCount &&
          other.billingCountOverride == this.billingCountOverride &&
          other.adjustedTotalCentavos == this.adjustedTotalCentavos &&
          other.shortfallCentavos == this.shortfallCentavos &&
          other.surplusCentavos == this.surplusCentavos &&
          other.duesJson == this.duesJson);
}

class BillingSnapshotsCompanion extends UpdateCompanion<BillingSnapshot> {
  final Value<String> sessionId;
  final Value<int> finalizedAt;
  final Value<int> courtTotal;
  final Value<int> shuttleTotal;
  final Value<int> expenseTotal;
  final Value<int> billingCount;
  final Value<int?> billingCountOverride;
  final Value<String> adjustedTotalCentavos;
  final Value<String> shortfallCentavos;
  final Value<String> surplusCentavos;
  final Value<String> duesJson;
  final Value<int> rowid;
  const BillingSnapshotsCompanion({
    this.sessionId = const Value.absent(),
    this.finalizedAt = const Value.absent(),
    this.courtTotal = const Value.absent(),
    this.shuttleTotal = const Value.absent(),
    this.expenseTotal = const Value.absent(),
    this.billingCount = const Value.absent(),
    this.billingCountOverride = const Value.absent(),
    this.adjustedTotalCentavos = const Value.absent(),
    this.shortfallCentavos = const Value.absent(),
    this.surplusCentavos = const Value.absent(),
    this.duesJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BillingSnapshotsCompanion.insert({
    required String sessionId,
    required int finalizedAt,
    required int courtTotal,
    required int shuttleTotal,
    required int expenseTotal,
    required int billingCount,
    this.billingCountOverride = const Value.absent(),
    required String adjustedTotalCentavos,
    required String shortfallCentavos,
    required String surplusCentavos,
    required String duesJson,
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       finalizedAt = Value(finalizedAt),
       courtTotal = Value(courtTotal),
       shuttleTotal = Value(shuttleTotal),
       expenseTotal = Value(expenseTotal),
       billingCount = Value(billingCount),
       adjustedTotalCentavos = Value(adjustedTotalCentavos),
       shortfallCentavos = Value(shortfallCentavos),
       surplusCentavos = Value(surplusCentavos),
       duesJson = Value(duesJson);
  static Insertable<BillingSnapshot> custom({
    Expression<String>? sessionId,
    Expression<int>? finalizedAt,
    Expression<int>? courtTotal,
    Expression<int>? shuttleTotal,
    Expression<int>? expenseTotal,
    Expression<int>? billingCount,
    Expression<int>? billingCountOverride,
    Expression<String>? adjustedTotalCentavos,
    Expression<String>? shortfallCentavos,
    Expression<String>? surplusCentavos,
    Expression<String>? duesJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (finalizedAt != null) 'finalized_at': finalizedAt,
      if (courtTotal != null) 'court_total': courtTotal,
      if (shuttleTotal != null) 'shuttle_total': shuttleTotal,
      if (expenseTotal != null) 'expense_total': expenseTotal,
      if (billingCount != null) 'billing_count': billingCount,
      if (billingCountOverride != null)
        'billing_count_override': billingCountOverride,
      if (adjustedTotalCentavos != null)
        'adjusted_total_centavos': adjustedTotalCentavos,
      if (shortfallCentavos != null) 'shortfall_centavos': shortfallCentavos,
      if (surplusCentavos != null) 'surplus_centavos': surplusCentavos,
      if (duesJson != null) 'dues_json': duesJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BillingSnapshotsCompanion copyWith({
    Value<String>? sessionId,
    Value<int>? finalizedAt,
    Value<int>? courtTotal,
    Value<int>? shuttleTotal,
    Value<int>? expenseTotal,
    Value<int>? billingCount,
    Value<int?>? billingCountOverride,
    Value<String>? adjustedTotalCentavos,
    Value<String>? shortfallCentavos,
    Value<String>? surplusCentavos,
    Value<String>? duesJson,
    Value<int>? rowid,
  }) {
    return BillingSnapshotsCompanion(
      sessionId: sessionId ?? this.sessionId,
      finalizedAt: finalizedAt ?? this.finalizedAt,
      courtTotal: courtTotal ?? this.courtTotal,
      shuttleTotal: shuttleTotal ?? this.shuttleTotal,
      expenseTotal: expenseTotal ?? this.expenseTotal,
      billingCount: billingCount ?? this.billingCount,
      billingCountOverride: billingCountOverride ?? this.billingCountOverride,
      adjustedTotalCentavos:
          adjustedTotalCentavos ?? this.adjustedTotalCentavos,
      shortfallCentavos: shortfallCentavos ?? this.shortfallCentavos,
      surplusCentavos: surplusCentavos ?? this.surplusCentavos,
      duesJson: duesJson ?? this.duesJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (finalizedAt.present) {
      map['finalized_at'] = Variable<int>(finalizedAt.value);
    }
    if (courtTotal.present) {
      map['court_total'] = Variable<int>(courtTotal.value);
    }
    if (shuttleTotal.present) {
      map['shuttle_total'] = Variable<int>(shuttleTotal.value);
    }
    if (expenseTotal.present) {
      map['expense_total'] = Variable<int>(expenseTotal.value);
    }
    if (billingCount.present) {
      map['billing_count'] = Variable<int>(billingCount.value);
    }
    if (billingCountOverride.present) {
      map['billing_count_override'] = Variable<int>(billingCountOverride.value);
    }
    if (adjustedTotalCentavos.present) {
      map['adjusted_total_centavos'] = Variable<String>(
        adjustedTotalCentavos.value,
      );
    }
    if (shortfallCentavos.present) {
      map['shortfall_centavos'] = Variable<String>(shortfallCentavos.value);
    }
    if (surplusCentavos.present) {
      map['surplus_centavos'] = Variable<String>(surplusCentavos.value);
    }
    if (duesJson.present) {
      map['dues_json'] = Variable<String>(duesJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillingSnapshotsCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('finalizedAt: $finalizedAt, ')
          ..write('courtTotal: $courtTotal, ')
          ..write('shuttleTotal: $shuttleTotal, ')
          ..write('expenseTotal: $expenseTotal, ')
          ..write('billingCount: $billingCount, ')
          ..write('billingCountOverride: $billingCountOverride, ')
          ..write('adjustedTotalCentavos: $adjustedTotalCentavos, ')
          ..write('shortfallCentavos: $shortfallCentavos, ')
          ..write('surplusCentavos: $surplusCentavos, ')
          ..write('duesJson: $duesJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PaymentTransactionsTable extends PaymentTransactions
    with TableInfo<$PaymentTransactionsTable, PaymentTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cmdIdMeta = const VerificationMeta('cmdId');
  @override
  late final GeneratedColumn<String> cmdId = GeneratedColumn<String>(
    'cmd_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES applied_commands (cmd_id)',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES billing_snapshots (session_id)',
    ),
  );
  static const VerificationMeta _membershipIdMeta = const VerificationMeta(
    'membershipId',
  );
  @override
  late final GeneratedColumn<String> membershipId = GeneratedColumn<String>(
    'membership_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountCentavosMeta = const VerificationMeta(
    'amountCentavos',
  );
  @override
  late final GeneratedColumn<int> amountCentavos = GeneratedColumn<int>(
    'amount_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<int> recordedAt = GeneratedColumn<int>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    cmdId,
    sessionId,
    membershipId,
    amountCentavos,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payment_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaymentTransaction> instance, {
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
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('membership_id')) {
      context.handle(
        _membershipIdMeta,
        membershipId.isAcceptableOrUnknown(
          data['membership_id']!,
          _membershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_membershipIdMeta);
    }
    if (data.containsKey('amount_centavos')) {
      context.handle(
        _amountCentavosMeta,
        amountCentavos.isAcceptableOrUnknown(
          data['amount_centavos']!,
          _amountCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountCentavosMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cmdId};
  @override
  PaymentTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentTransaction(
      cmdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cmd_id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      membershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_id'],
      )!,
      amountCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_centavos'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $PaymentTransactionsTable createAlias(String alias) {
    return $PaymentTransactionsTable(attachedDatabase, alias);
  }
}

class PaymentTransaction extends DataClass
    implements Insertable<PaymentTransaction> {
  final String cmdId;
  final String sessionId;
  final String membershipId;
  final int amountCentavos;
  final int recordedAt;
  const PaymentTransaction({
    required this.cmdId,
    required this.sessionId,
    required this.membershipId,
    required this.amountCentavos,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cmd_id'] = Variable<String>(cmdId);
    map['session_id'] = Variable<String>(sessionId);
    map['membership_id'] = Variable<String>(membershipId);
    map['amount_centavos'] = Variable<int>(amountCentavos);
    map['recorded_at'] = Variable<int>(recordedAt);
    return map;
  }

  PaymentTransactionsCompanion toCompanion(bool nullToAbsent) {
    return PaymentTransactionsCompanion(
      cmdId: Value(cmdId),
      sessionId: Value(sessionId),
      membershipId: Value(membershipId),
      amountCentavos: Value(amountCentavos),
      recordedAt: Value(recordedAt),
    );
  }

  factory PaymentTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentTransaction(
      cmdId: serializer.fromJson<String>(json['cmdId']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      membershipId: serializer.fromJson<String>(json['membershipId']),
      amountCentavos: serializer.fromJson<int>(json['amountCentavos']),
      recordedAt: serializer.fromJson<int>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cmdId': serializer.toJson<String>(cmdId),
      'sessionId': serializer.toJson<String>(sessionId),
      'membershipId': serializer.toJson<String>(membershipId),
      'amountCentavos': serializer.toJson<int>(amountCentavos),
      'recordedAt': serializer.toJson<int>(recordedAt),
    };
  }

  PaymentTransaction copyWith({
    String? cmdId,
    String? sessionId,
    String? membershipId,
    int? amountCentavos,
    int? recordedAt,
  }) => PaymentTransaction(
    cmdId: cmdId ?? this.cmdId,
    sessionId: sessionId ?? this.sessionId,
    membershipId: membershipId ?? this.membershipId,
    amountCentavos: amountCentavos ?? this.amountCentavos,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  PaymentTransaction copyWithCompanion(PaymentTransactionsCompanion data) {
    return PaymentTransaction(
      cmdId: data.cmdId.present ? data.cmdId.value : this.cmdId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      membershipId: data.membershipId.present
          ? data.membershipId.value
          : this.membershipId,
      amountCentavos: data.amountCentavos.present
          ? data.amountCentavos.value
          : this.amountCentavos,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentTransaction(')
          ..write('cmdId: $cmdId, ')
          ..write('sessionId: $sessionId, ')
          ..write('membershipId: $membershipId, ')
          ..write('amountCentavos: $amountCentavos, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(cmdId, sessionId, membershipId, amountCentavos, recordedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentTransaction &&
          other.cmdId == this.cmdId &&
          other.sessionId == this.sessionId &&
          other.membershipId == this.membershipId &&
          other.amountCentavos == this.amountCentavos &&
          other.recordedAt == this.recordedAt);
}

class PaymentTransactionsCompanion extends UpdateCompanion<PaymentTransaction> {
  final Value<String> cmdId;
  final Value<String> sessionId;
  final Value<String> membershipId;
  final Value<int> amountCentavos;
  final Value<int> recordedAt;
  final Value<int> rowid;
  const PaymentTransactionsCompanion({
    this.cmdId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.membershipId = const Value.absent(),
    this.amountCentavos = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaymentTransactionsCompanion.insert({
    required String cmdId,
    required String sessionId,
    required String membershipId,
    required int amountCentavos,
    required int recordedAt,
    this.rowid = const Value.absent(),
  }) : cmdId = Value(cmdId),
       sessionId = Value(sessionId),
       membershipId = Value(membershipId),
       amountCentavos = Value(amountCentavos),
       recordedAt = Value(recordedAt);
  static Insertable<PaymentTransaction> custom({
    Expression<String>? cmdId,
    Expression<String>? sessionId,
    Expression<String>? membershipId,
    Expression<int>? amountCentavos,
    Expression<int>? recordedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cmdId != null) 'cmd_id': cmdId,
      if (sessionId != null) 'session_id': sessionId,
      if (membershipId != null) 'membership_id': membershipId,
      if (amountCentavos != null) 'amount_centavos': amountCentavos,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaymentTransactionsCompanion copyWith({
    Value<String>? cmdId,
    Value<String>? sessionId,
    Value<String>? membershipId,
    Value<int>? amountCentavos,
    Value<int>? recordedAt,
    Value<int>? rowid,
  }) {
    return PaymentTransactionsCompanion(
      cmdId: cmdId ?? this.cmdId,
      sessionId: sessionId ?? this.sessionId,
      membershipId: membershipId ?? this.membershipId,
      amountCentavos: amountCentavos ?? this.amountCentavos,
      recordedAt: recordedAt ?? this.recordedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cmdId.present) {
      map['cmd_id'] = Variable<String>(cmdId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (membershipId.present) {
      map['membership_id'] = Variable<String>(membershipId.value);
    }
    if (amountCentavos.present) {
      map['amount_centavos'] = Variable<int>(amountCentavos.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<int>(recordedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentTransactionsCompanion(')
          ..write('cmdId: $cmdId, ')
          ..write('sessionId: $sessionId, ')
          ..write('membershipId: $membershipId, ')
          ..write('amountCentavos: $amountCentavos, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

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

class $PlayerSessionsTable extends PlayerSessions
    with TableInfo<$PlayerSessionsTable, PlayerSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayerSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id)',
    ),
  );
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<String> playerId = GeneratedColumn<String>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id) ON DELETE RESTRICT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AttendanceStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AttendanceStatus>($PlayerSessionsTable.$converterstatus);
  static const VerificationMeta _expectedArrivalAtMeta = const VerificationMeta(
    'expectedArrivalAt',
  );
  @override
  late final GeneratedColumn<int> expectedArrivalAt = GeneratedColumn<int>(
    'expected_arrival_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expectedDepartureAtMeta =
      const VerificationMeta('expectedDepartureAt');
  @override
  late final GeneratedColumn<int> expectedDepartureAt = GeneratedColumn<int>(
    'expected_departure_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualArrivalAtMeta = const VerificationMeta(
    'actualArrivalAt',
  );
  @override
  late final GeneratedColumn<int> actualArrivalAt = GeneratedColumn<int>(
    'actual_arrival_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualDepartureAtMeta = const VerificationMeta(
    'actualDepartureAt',
  );
  @override
  late final GeneratedColumn<int> actualDepartureAt = GeneratedColumn<int>(
    'actual_departure_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waitingSinceMeta = const VerificationMeta(
    'waitingSince',
  );
  @override
  late final GeneratedColumn<int> waitingSince = GeneratedColumn<int>(
    'waiting_since',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _everPresentMeta = const VerificationMeta(
    'everPresent',
  );
  @override
  late final GeneratedColumn<bool> everPresent = GeneratedColumn<bool>(
    'ever_present',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ever_present" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _removedAtMeta = const VerificationMeta(
    'removedAt',
  );
  @override
  late final GeneratedColumn<int> removedAt = GeneratedColumn<int>(
    'removed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    playerId,
    status,
    expectedArrivalAt,
    expectedDepartureAt,
    actualArrivalAt,
    actualDepartureAt,
    waitingSince,
    everPresent,
    removedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'player_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlayerSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('expected_arrival_at')) {
      context.handle(
        _expectedArrivalAtMeta,
        expectedArrivalAt.isAcceptableOrUnknown(
          data['expected_arrival_at']!,
          _expectedArrivalAtMeta,
        ),
      );
    }
    if (data.containsKey('expected_departure_at')) {
      context.handle(
        _expectedDepartureAtMeta,
        expectedDepartureAt.isAcceptableOrUnknown(
          data['expected_departure_at']!,
          _expectedDepartureAtMeta,
        ),
      );
    }
    if (data.containsKey('actual_arrival_at')) {
      context.handle(
        _actualArrivalAtMeta,
        actualArrivalAt.isAcceptableOrUnknown(
          data['actual_arrival_at']!,
          _actualArrivalAtMeta,
        ),
      );
    }
    if (data.containsKey('actual_departure_at')) {
      context.handle(
        _actualDepartureAtMeta,
        actualDepartureAt.isAcceptableOrUnknown(
          data['actual_departure_at']!,
          _actualDepartureAtMeta,
        ),
      );
    }
    if (data.containsKey('waiting_since')) {
      context.handle(
        _waitingSinceMeta,
        waitingSince.isAcceptableOrUnknown(
          data['waiting_since']!,
          _waitingSinceMeta,
        ),
      );
    }
    if (data.containsKey('ever_present')) {
      context.handle(
        _everPresentMeta,
        everPresent.isAcceptableOrUnknown(
          data['ever_present']!,
          _everPresentMeta,
        ),
      );
    }
    if (data.containsKey('removed_at')) {
      context.handle(
        _removedAtMeta,
        removedAt.isAcceptableOrUnknown(data['removed_at']!, _removedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sessionId, playerId},
  ];
  @override
  PlayerSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlayerSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}player_id'],
      )!,
      status: $PlayerSessionsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      expectedArrivalAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_arrival_at'],
      ),
      expectedDepartureAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_departure_at'],
      ),
      actualArrivalAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_arrival_at'],
      ),
      actualDepartureAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_departure_at'],
      ),
      waitingSince: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}waiting_since'],
      ),
      everPresent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ever_present'],
      )!,
      removedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}removed_at'],
      ),
    );
  }

  @override
  $PlayerSessionsTable createAlias(String alias) {
    return $PlayerSessionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AttendanceStatus, String, String> $converterstatus =
      const EnumNameConverter<AttendanceStatus>(AttendanceStatus.values);
}

class PlayerSession extends DataClass implements Insertable<PlayerSession> {
  final String id;
  final String sessionId;
  final String playerId;
  final AttendanceStatus status;
  final int? expectedArrivalAt;
  final int? expectedDepartureAt;
  final int? actualArrivalAt;
  final int? actualDepartureAt;
  final int? waitingSince;
  final bool everPresent;
  final int? removedAt;
  const PlayerSession({
    required this.id,
    required this.sessionId,
    required this.playerId,
    required this.status,
    this.expectedArrivalAt,
    this.expectedDepartureAt,
    this.actualArrivalAt,
    this.actualDepartureAt,
    this.waitingSince,
    required this.everPresent,
    this.removedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['player_id'] = Variable<String>(playerId);
    {
      map['status'] = Variable<String>(
        $PlayerSessionsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || expectedArrivalAt != null) {
      map['expected_arrival_at'] = Variable<int>(expectedArrivalAt);
    }
    if (!nullToAbsent || expectedDepartureAt != null) {
      map['expected_departure_at'] = Variable<int>(expectedDepartureAt);
    }
    if (!nullToAbsent || actualArrivalAt != null) {
      map['actual_arrival_at'] = Variable<int>(actualArrivalAt);
    }
    if (!nullToAbsent || actualDepartureAt != null) {
      map['actual_departure_at'] = Variable<int>(actualDepartureAt);
    }
    if (!nullToAbsent || waitingSince != null) {
      map['waiting_since'] = Variable<int>(waitingSince);
    }
    map['ever_present'] = Variable<bool>(everPresent);
    if (!nullToAbsent || removedAt != null) {
      map['removed_at'] = Variable<int>(removedAt);
    }
    return map;
  }

  PlayerSessionsCompanion toCompanion(bool nullToAbsent) {
    return PlayerSessionsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      playerId: Value(playerId),
      status: Value(status),
      expectedArrivalAt: expectedArrivalAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedArrivalAt),
      expectedDepartureAt: expectedDepartureAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedDepartureAt),
      actualArrivalAt: actualArrivalAt == null && nullToAbsent
          ? const Value.absent()
          : Value(actualArrivalAt),
      actualDepartureAt: actualDepartureAt == null && nullToAbsent
          ? const Value.absent()
          : Value(actualDepartureAt),
      waitingSince: waitingSince == null && nullToAbsent
          ? const Value.absent()
          : Value(waitingSince),
      everPresent: Value(everPresent),
      removedAt: removedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(removedAt),
    );
  }

  factory PlayerSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlayerSession(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      playerId: serializer.fromJson<String>(json['playerId']),
      status: $PlayerSessionsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      expectedArrivalAt: serializer.fromJson<int?>(json['expectedArrivalAt']),
      expectedDepartureAt: serializer.fromJson<int?>(
        json['expectedDepartureAt'],
      ),
      actualArrivalAt: serializer.fromJson<int?>(json['actualArrivalAt']),
      actualDepartureAt: serializer.fromJson<int?>(json['actualDepartureAt']),
      waitingSince: serializer.fromJson<int?>(json['waitingSince']),
      everPresent: serializer.fromJson<bool>(json['everPresent']),
      removedAt: serializer.fromJson<int?>(json['removedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'playerId': serializer.toJson<String>(playerId),
      'status': serializer.toJson<String>(
        $PlayerSessionsTable.$converterstatus.toJson(status),
      ),
      'expectedArrivalAt': serializer.toJson<int?>(expectedArrivalAt),
      'expectedDepartureAt': serializer.toJson<int?>(expectedDepartureAt),
      'actualArrivalAt': serializer.toJson<int?>(actualArrivalAt),
      'actualDepartureAt': serializer.toJson<int?>(actualDepartureAt),
      'waitingSince': serializer.toJson<int?>(waitingSince),
      'everPresent': serializer.toJson<bool>(everPresent),
      'removedAt': serializer.toJson<int?>(removedAt),
    };
  }

  PlayerSession copyWith({
    String? id,
    String? sessionId,
    String? playerId,
    AttendanceStatus? status,
    Value<int?> expectedArrivalAt = const Value.absent(),
    Value<int?> expectedDepartureAt = const Value.absent(),
    Value<int?> actualArrivalAt = const Value.absent(),
    Value<int?> actualDepartureAt = const Value.absent(),
    Value<int?> waitingSince = const Value.absent(),
    bool? everPresent,
    Value<int?> removedAt = const Value.absent(),
  }) => PlayerSession(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    playerId: playerId ?? this.playerId,
    status: status ?? this.status,
    expectedArrivalAt: expectedArrivalAt.present
        ? expectedArrivalAt.value
        : this.expectedArrivalAt,
    expectedDepartureAt: expectedDepartureAt.present
        ? expectedDepartureAt.value
        : this.expectedDepartureAt,
    actualArrivalAt: actualArrivalAt.present
        ? actualArrivalAt.value
        : this.actualArrivalAt,
    actualDepartureAt: actualDepartureAt.present
        ? actualDepartureAt.value
        : this.actualDepartureAt,
    waitingSince: waitingSince.present ? waitingSince.value : this.waitingSince,
    everPresent: everPresent ?? this.everPresent,
    removedAt: removedAt.present ? removedAt.value : this.removedAt,
  );
  PlayerSession copyWithCompanion(PlayerSessionsCompanion data) {
    return PlayerSession(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      status: data.status.present ? data.status.value : this.status,
      expectedArrivalAt: data.expectedArrivalAt.present
          ? data.expectedArrivalAt.value
          : this.expectedArrivalAt,
      expectedDepartureAt: data.expectedDepartureAt.present
          ? data.expectedDepartureAt.value
          : this.expectedDepartureAt,
      actualArrivalAt: data.actualArrivalAt.present
          ? data.actualArrivalAt.value
          : this.actualArrivalAt,
      actualDepartureAt: data.actualDepartureAt.present
          ? data.actualDepartureAt.value
          : this.actualDepartureAt,
      waitingSince: data.waitingSince.present
          ? data.waitingSince.value
          : this.waitingSince,
      everPresent: data.everPresent.present
          ? data.everPresent.value
          : this.everPresent,
      removedAt: data.removedAt.present ? data.removedAt.value : this.removedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlayerSession(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('playerId: $playerId, ')
          ..write('status: $status, ')
          ..write('expectedArrivalAt: $expectedArrivalAt, ')
          ..write('expectedDepartureAt: $expectedDepartureAt, ')
          ..write('actualArrivalAt: $actualArrivalAt, ')
          ..write('actualDepartureAt: $actualDepartureAt, ')
          ..write('waitingSince: $waitingSince, ')
          ..write('everPresent: $everPresent, ')
          ..write('removedAt: $removedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    playerId,
    status,
    expectedArrivalAt,
    expectedDepartureAt,
    actualArrivalAt,
    actualDepartureAt,
    waitingSince,
    everPresent,
    removedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlayerSession &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.playerId == this.playerId &&
          other.status == this.status &&
          other.expectedArrivalAt == this.expectedArrivalAt &&
          other.expectedDepartureAt == this.expectedDepartureAt &&
          other.actualArrivalAt == this.actualArrivalAt &&
          other.actualDepartureAt == this.actualDepartureAt &&
          other.waitingSince == this.waitingSince &&
          other.everPresent == this.everPresent &&
          other.removedAt == this.removedAt);
}

class PlayerSessionsCompanion extends UpdateCompanion<PlayerSession> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> playerId;
  final Value<AttendanceStatus> status;
  final Value<int?> expectedArrivalAt;
  final Value<int?> expectedDepartureAt;
  final Value<int?> actualArrivalAt;
  final Value<int?> actualDepartureAt;
  final Value<int?> waitingSince;
  final Value<bool> everPresent;
  final Value<int?> removedAt;
  final Value<int> rowid;
  const PlayerSessionsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.playerId = const Value.absent(),
    this.status = const Value.absent(),
    this.expectedArrivalAt = const Value.absent(),
    this.expectedDepartureAt = const Value.absent(),
    this.actualArrivalAt = const Value.absent(),
    this.actualDepartureAt = const Value.absent(),
    this.waitingSince = const Value.absent(),
    this.everPresent = const Value.absent(),
    this.removedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlayerSessionsCompanion.insert({
    required String id,
    required String sessionId,
    required String playerId,
    required AttendanceStatus status,
    this.expectedArrivalAt = const Value.absent(),
    this.expectedDepartureAt = const Value.absent(),
    this.actualArrivalAt = const Value.absent(),
    this.actualDepartureAt = const Value.absent(),
    this.waitingSince = const Value.absent(),
    this.everPresent = const Value.absent(),
    this.removedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       playerId = Value(playerId),
       status = Value(status);
  static Insertable<PlayerSession> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? playerId,
    Expression<String>? status,
    Expression<int>? expectedArrivalAt,
    Expression<int>? expectedDepartureAt,
    Expression<int>? actualArrivalAt,
    Expression<int>? actualDepartureAt,
    Expression<int>? waitingSince,
    Expression<bool>? everPresent,
    Expression<int>? removedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (playerId != null) 'player_id': playerId,
      if (status != null) 'status': status,
      if (expectedArrivalAt != null) 'expected_arrival_at': expectedArrivalAt,
      if (expectedDepartureAt != null)
        'expected_departure_at': expectedDepartureAt,
      if (actualArrivalAt != null) 'actual_arrival_at': actualArrivalAt,
      if (actualDepartureAt != null) 'actual_departure_at': actualDepartureAt,
      if (waitingSince != null) 'waiting_since': waitingSince,
      if (everPresent != null) 'ever_present': everPresent,
      if (removedAt != null) 'removed_at': removedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlayerSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? playerId,
    Value<AttendanceStatus>? status,
    Value<int?>? expectedArrivalAt,
    Value<int?>? expectedDepartureAt,
    Value<int?>? actualArrivalAt,
    Value<int?>? actualDepartureAt,
    Value<int?>? waitingSince,
    Value<bool>? everPresent,
    Value<int?>? removedAt,
    Value<int>? rowid,
  }) {
    return PlayerSessionsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      playerId: playerId ?? this.playerId,
      status: status ?? this.status,
      expectedArrivalAt: expectedArrivalAt ?? this.expectedArrivalAt,
      expectedDepartureAt: expectedDepartureAt ?? this.expectedDepartureAt,
      actualArrivalAt: actualArrivalAt ?? this.actualArrivalAt,
      actualDepartureAt: actualDepartureAt ?? this.actualDepartureAt,
      waitingSince: waitingSince ?? this.waitingSince,
      everPresent: everPresent ?? this.everPresent,
      removedAt: removedAt ?? this.removedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<String>(playerId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $PlayerSessionsTable.$converterstatus.toSql(status.value),
      );
    }
    if (expectedArrivalAt.present) {
      map['expected_arrival_at'] = Variable<int>(expectedArrivalAt.value);
    }
    if (expectedDepartureAt.present) {
      map['expected_departure_at'] = Variable<int>(expectedDepartureAt.value);
    }
    if (actualArrivalAt.present) {
      map['actual_arrival_at'] = Variable<int>(actualArrivalAt.value);
    }
    if (actualDepartureAt.present) {
      map['actual_departure_at'] = Variable<int>(actualDepartureAt.value);
    }
    if (waitingSince.present) {
      map['waiting_since'] = Variable<int>(waitingSince.value);
    }
    if (everPresent.present) {
      map['ever_present'] = Variable<bool>(everPresent.value);
    }
    if (removedAt.present) {
      map['removed_at'] = Variable<int>(removedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayerSessionsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('playerId: $playerId, ')
          ..write('status: $status, ')
          ..write('expectedArrivalAt: $expectedArrivalAt, ')
          ..write('expectedDepartureAt: $expectedDepartureAt, ')
          ..write('actualArrivalAt: $actualArrivalAt, ')
          ..write('actualDepartureAt: $actualDepartureAt, ')
          ..write('waitingSince: $waitingSince, ')
          ..write('everPresent: $everPresent, ')
          ..write('removedAt: $removedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CourtsTable extends Courts with TableInfo<$CourtsTable, CourtRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CourtsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id)',
    ),
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isOperationalMeta = const VerificationMeta(
    'isOperational',
  );
  @override
  late final GeneratedColumn<bool> isOperational = GeneratedColumn<bool>(
    'is_operational',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_operational" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [id, sessionId, number, isOperational];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'courts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CourtRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('is_operational')) {
      context.handle(
        _isOperationalMeta,
        isOperational.isAcceptableOrUnknown(
          data['is_operational']!,
          _isOperationalMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sessionId, id},
  ];
  @override
  CourtRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CourtRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      isOperational: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_operational'],
      )!,
    );
  }

  @override
  $CourtsTable createAlias(String alias) {
    return $CourtsTable(attachedDatabase, alias);
  }
}

class CourtRow extends DataClass implements Insertable<CourtRow> {
  final String id;
  final String sessionId;
  final int number;
  final bool isOperational;
  const CourtRow({
    required this.id,
    required this.sessionId,
    required this.number,
    required this.isOperational,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['number'] = Variable<int>(number);
    map['is_operational'] = Variable<bool>(isOperational);
    return map;
  }

  CourtsCompanion toCompanion(bool nullToAbsent) {
    return CourtsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      number: Value(number),
      isOperational: Value(isOperational),
    );
  }

  factory CourtRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CourtRow(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      number: serializer.fromJson<int>(json['number']),
      isOperational: serializer.fromJson<bool>(json['isOperational']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'number': serializer.toJson<int>(number),
      'isOperational': serializer.toJson<bool>(isOperational),
    };
  }

  CourtRow copyWith({
    String? id,
    String? sessionId,
    int? number,
    bool? isOperational,
  }) => CourtRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    number: number ?? this.number,
    isOperational: isOperational ?? this.isOperational,
  );
  CourtRow copyWithCompanion(CourtsCompanion data) {
    return CourtRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      number: data.number.present ? data.number.value : this.number,
      isOperational: data.isOperational.present
          ? data.isOperational.value
          : this.isOperational,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CourtRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('number: $number, ')
          ..write('isOperational: $isOperational')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sessionId, number, isOperational);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CourtRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.number == this.number &&
          other.isOperational == this.isOperational);
}

class CourtsCompanion extends UpdateCompanion<CourtRow> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<int> number;
  final Value<bool> isOperational;
  final Value<int> rowid;
  const CourtsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.number = const Value.absent(),
    this.isOperational = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CourtsCompanion.insert({
    required String id,
    required String sessionId,
    required int number,
    this.isOperational = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       number = Value(number);
  static Insertable<CourtRow> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<int>? number,
    Expression<bool>? isOperational,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (number != null) 'number': number,
      if (isOperational != null) 'is_operational': isOperational,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CourtsCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<int>? number,
    Value<bool>? isOperational,
    Value<int>? rowid,
  }) {
    return CourtsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      number: number ?? this.number,
      isOperational: isOperational ?? this.isOperational,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (isOperational.present) {
      map['is_operational'] = Variable<bool>(isOperational.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CourtsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('number: $number, ')
          ..write('isOperational: $isOperational, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MatchesTable extends Matches with TableInfo<$MatchesTable, MatchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id)',
    ),
  );
  static const VerificationMeta _courtIdMeta = const VerificationMeta(
    'courtId',
  );
  @override
  late final GeneratedColumn<String> courtId = GeneratedColumn<String>(
    'court_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MatchStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MatchStatus>($MatchesTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<MatchOrigin, String> origin =
      GeneratedColumn<String>(
        'origin',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MatchOrigin>($MatchesTable.$converterorigin);
  static const VerificationMeta _queuePositionMeta = const VerificationMeta(
    'queuePosition',
  );
  @override
  late final GeneratedColumn<int> queuePosition = GeneratedColumn<int>(
    'queue_position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _expectedDurationSecMeta =
      const VerificationMeta('expectedDurationSec');
  @override
  late final GeneratedColumn<int> expectedDurationSec = GeneratedColumn<int>(
    'expected_duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualStartAtMeta = const VerificationMeta(
    'actualStartAt',
  );
  @override
  late final GeneratedColumn<int> actualStartAt = GeneratedColumn<int>(
    'actual_start_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualEndAtMeta = const VerificationMeta(
    'actualEndAt',
  );
  @override
  late final GeneratedColumn<int> actualEndAt = GeneratedColumn<int>(
    'actual_end_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta(
    'pausedAt',
  );
  @override
  late final GeneratedColumn<int> pausedAt = GeneratedColumn<int>(
    'paused_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedTotalMsMeta = const VerificationMeta(
    'pausedTotalMs',
  );
  @override
  late final GeneratedColumn<int> pausedTotalMs = GeneratedColumn<int>(
    'paused_total_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _playedDurationMsMeta = const VerificationMeta(
    'playedDurationMs',
  );
  @override
  late final GeneratedColumn<int> playedDurationMs = GeneratedColumn<int>(
    'played_duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (played_duration_ms >= 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    courtId,
    status,
    origin,
    queuePosition,
    expectedDurationSec,
    actualStartAt,
    actualEndAt,
    pausedAt,
    pausedTotalMs,
    playedDurationMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'matches';
  @override
  VerificationContext validateIntegrity(
    Insertable<MatchRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('court_id')) {
      context.handle(
        _courtIdMeta,
        courtId.isAcceptableOrUnknown(data['court_id']!, _courtIdMeta),
      );
    }
    if (data.containsKey('queue_position')) {
      context.handle(
        _queuePositionMeta,
        queuePosition.isAcceptableOrUnknown(
          data['queue_position']!,
          _queuePositionMeta,
        ),
      );
    }
    if (data.containsKey('expected_duration_sec')) {
      context.handle(
        _expectedDurationSecMeta,
        expectedDurationSec.isAcceptableOrUnknown(
          data['expected_duration_sec']!,
          _expectedDurationSecMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedDurationSecMeta);
    }
    if (data.containsKey('actual_start_at')) {
      context.handle(
        _actualStartAtMeta,
        actualStartAt.isAcceptableOrUnknown(
          data['actual_start_at']!,
          _actualStartAtMeta,
        ),
      );
    }
    if (data.containsKey('actual_end_at')) {
      context.handle(
        _actualEndAtMeta,
        actualEndAt.isAcceptableOrUnknown(
          data['actual_end_at']!,
          _actualEndAtMeta,
        ),
      );
    }
    if (data.containsKey('paused_at')) {
      context.handle(
        _pausedAtMeta,
        pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta),
      );
    }
    if (data.containsKey('paused_total_ms')) {
      context.handle(
        _pausedTotalMsMeta,
        pausedTotalMs.isAcceptableOrUnknown(
          data['paused_total_ms']!,
          _pausedTotalMsMeta,
        ),
      );
    }
    if (data.containsKey('played_duration_ms')) {
      context.handle(
        _playedDurationMsMeta,
        playedDurationMs.isAcceptableOrUnknown(
          data['played_duration_ms']!,
          _playedDurationMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MatchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MatchRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      courtId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}court_id'],
      ),
      status: $MatchesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      origin: $MatchesTable.$converterorigin.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}origin'],
        )!,
      ),
      queuePosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}queue_position'],
      )!,
      expectedDurationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_duration_sec'],
      )!,
      actualStartAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_start_at'],
      ),
      actualEndAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_end_at'],
      ),
      pausedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paused_at'],
      ),
      pausedTotalMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paused_total_ms'],
      )!,
      playedDurationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}played_duration_ms'],
      ),
    );
  }

  @override
  $MatchesTable createAlias(String alias) {
    return $MatchesTable(attachedDatabase, alias);
  }

  static TypeConverter<MatchStatus, String> $converterstatus =
      const MatchStatusConverter();
  static JsonTypeConverter2<MatchOrigin, String, String> $converterorigin =
      const EnumNameConverter<MatchOrigin>(MatchOrigin.values);
}

class MatchRow extends DataClass implements Insertable<MatchRow> {
  final String id;
  final String sessionId;
  final String? courtId;
  final MatchStatus status;
  final MatchOrigin origin;
  final int queuePosition;
  final int expectedDurationSec;
  final int? actualStartAt;
  final int? actualEndAt;
  final int? pausedAt;
  final int pausedTotalMs;
  final int? playedDurationMs;
  const MatchRow({
    required this.id,
    required this.sessionId,
    this.courtId,
    required this.status,
    required this.origin,
    required this.queuePosition,
    required this.expectedDurationSec,
    this.actualStartAt,
    this.actualEndAt,
    this.pausedAt,
    required this.pausedTotalMs,
    this.playedDurationMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    if (!nullToAbsent || courtId != null) {
      map['court_id'] = Variable<String>(courtId);
    }
    {
      map['status'] = Variable<String>(
        $MatchesTable.$converterstatus.toSql(status),
      );
    }
    {
      map['origin'] = Variable<String>(
        $MatchesTable.$converterorigin.toSql(origin),
      );
    }
    map['queue_position'] = Variable<int>(queuePosition);
    map['expected_duration_sec'] = Variable<int>(expectedDurationSec);
    if (!nullToAbsent || actualStartAt != null) {
      map['actual_start_at'] = Variable<int>(actualStartAt);
    }
    if (!nullToAbsent || actualEndAt != null) {
      map['actual_end_at'] = Variable<int>(actualEndAt);
    }
    if (!nullToAbsent || pausedAt != null) {
      map['paused_at'] = Variable<int>(pausedAt);
    }
    map['paused_total_ms'] = Variable<int>(pausedTotalMs);
    if (!nullToAbsent || playedDurationMs != null) {
      map['played_duration_ms'] = Variable<int>(playedDurationMs);
    }
    return map;
  }

  MatchesCompanion toCompanion(bool nullToAbsent) {
    return MatchesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      courtId: courtId == null && nullToAbsent
          ? const Value.absent()
          : Value(courtId),
      status: Value(status),
      origin: Value(origin),
      queuePosition: Value(queuePosition),
      expectedDurationSec: Value(expectedDurationSec),
      actualStartAt: actualStartAt == null && nullToAbsent
          ? const Value.absent()
          : Value(actualStartAt),
      actualEndAt: actualEndAt == null && nullToAbsent
          ? const Value.absent()
          : Value(actualEndAt),
      pausedAt: pausedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedAt),
      pausedTotalMs: Value(pausedTotalMs),
      playedDurationMs: playedDurationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(playedDurationMs),
    );
  }

  factory MatchRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MatchRow(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      courtId: serializer.fromJson<String?>(json['courtId']),
      status: serializer.fromJson<MatchStatus>(json['status']),
      origin: $MatchesTable.$converterorigin.fromJson(
        serializer.fromJson<String>(json['origin']),
      ),
      queuePosition: serializer.fromJson<int>(json['queuePosition']),
      expectedDurationSec: serializer.fromJson<int>(
        json['expectedDurationSec'],
      ),
      actualStartAt: serializer.fromJson<int?>(json['actualStartAt']),
      actualEndAt: serializer.fromJson<int?>(json['actualEndAt']),
      pausedAt: serializer.fromJson<int?>(json['pausedAt']),
      pausedTotalMs: serializer.fromJson<int>(json['pausedTotalMs']),
      playedDurationMs: serializer.fromJson<int?>(json['playedDurationMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'courtId': serializer.toJson<String?>(courtId),
      'status': serializer.toJson<MatchStatus>(status),
      'origin': serializer.toJson<String>(
        $MatchesTable.$converterorigin.toJson(origin),
      ),
      'queuePosition': serializer.toJson<int>(queuePosition),
      'expectedDurationSec': serializer.toJson<int>(expectedDurationSec),
      'actualStartAt': serializer.toJson<int?>(actualStartAt),
      'actualEndAt': serializer.toJson<int?>(actualEndAt),
      'pausedAt': serializer.toJson<int?>(pausedAt),
      'pausedTotalMs': serializer.toJson<int>(pausedTotalMs),
      'playedDurationMs': serializer.toJson<int?>(playedDurationMs),
    };
  }

  MatchRow copyWith({
    String? id,
    String? sessionId,
    Value<String?> courtId = const Value.absent(),
    MatchStatus? status,
    MatchOrigin? origin,
    int? queuePosition,
    int? expectedDurationSec,
    Value<int?> actualStartAt = const Value.absent(),
    Value<int?> actualEndAt = const Value.absent(),
    Value<int?> pausedAt = const Value.absent(),
    int? pausedTotalMs,
    Value<int?> playedDurationMs = const Value.absent(),
  }) => MatchRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    courtId: courtId.present ? courtId.value : this.courtId,
    status: status ?? this.status,
    origin: origin ?? this.origin,
    queuePosition: queuePosition ?? this.queuePosition,
    expectedDurationSec: expectedDurationSec ?? this.expectedDurationSec,
    actualStartAt: actualStartAt.present
        ? actualStartAt.value
        : this.actualStartAt,
    actualEndAt: actualEndAt.present ? actualEndAt.value : this.actualEndAt,
    pausedAt: pausedAt.present ? pausedAt.value : this.pausedAt,
    pausedTotalMs: pausedTotalMs ?? this.pausedTotalMs,
    playedDurationMs: playedDurationMs.present
        ? playedDurationMs.value
        : this.playedDurationMs,
  );
  MatchRow copyWithCompanion(MatchesCompanion data) {
    return MatchRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      courtId: data.courtId.present ? data.courtId.value : this.courtId,
      status: data.status.present ? data.status.value : this.status,
      origin: data.origin.present ? data.origin.value : this.origin,
      queuePosition: data.queuePosition.present
          ? data.queuePosition.value
          : this.queuePosition,
      expectedDurationSec: data.expectedDurationSec.present
          ? data.expectedDurationSec.value
          : this.expectedDurationSec,
      actualStartAt: data.actualStartAt.present
          ? data.actualStartAt.value
          : this.actualStartAt,
      actualEndAt: data.actualEndAt.present
          ? data.actualEndAt.value
          : this.actualEndAt,
      pausedAt: data.pausedAt.present ? data.pausedAt.value : this.pausedAt,
      pausedTotalMs: data.pausedTotalMs.present
          ? data.pausedTotalMs.value
          : this.pausedTotalMs,
      playedDurationMs: data.playedDurationMs.present
          ? data.playedDurationMs.value
          : this.playedDurationMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MatchRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('courtId: $courtId, ')
          ..write('status: $status, ')
          ..write('origin: $origin, ')
          ..write('queuePosition: $queuePosition, ')
          ..write('expectedDurationSec: $expectedDurationSec, ')
          ..write('actualStartAt: $actualStartAt, ')
          ..write('actualEndAt: $actualEndAt, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('pausedTotalMs: $pausedTotalMs, ')
          ..write('playedDurationMs: $playedDurationMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    courtId,
    status,
    origin,
    queuePosition,
    expectedDurationSec,
    actualStartAt,
    actualEndAt,
    pausedAt,
    pausedTotalMs,
    playedDurationMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MatchRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.courtId == this.courtId &&
          other.status == this.status &&
          other.origin == this.origin &&
          other.queuePosition == this.queuePosition &&
          other.expectedDurationSec == this.expectedDurationSec &&
          other.actualStartAt == this.actualStartAt &&
          other.actualEndAt == this.actualEndAt &&
          other.pausedAt == this.pausedAt &&
          other.pausedTotalMs == this.pausedTotalMs &&
          other.playedDurationMs == this.playedDurationMs);
}

class MatchesCompanion extends UpdateCompanion<MatchRow> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String?> courtId;
  final Value<MatchStatus> status;
  final Value<MatchOrigin> origin;
  final Value<int> queuePosition;
  final Value<int> expectedDurationSec;
  final Value<int?> actualStartAt;
  final Value<int?> actualEndAt;
  final Value<int?> pausedAt;
  final Value<int> pausedTotalMs;
  final Value<int?> playedDurationMs;
  final Value<int> rowid;
  const MatchesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.courtId = const Value.absent(),
    this.status = const Value.absent(),
    this.origin = const Value.absent(),
    this.queuePosition = const Value.absent(),
    this.expectedDurationSec = const Value.absent(),
    this.actualStartAt = const Value.absent(),
    this.actualEndAt = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.pausedTotalMs = const Value.absent(),
    this.playedDurationMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MatchesCompanion.insert({
    required String id,
    required String sessionId,
    this.courtId = const Value.absent(),
    required MatchStatus status,
    required MatchOrigin origin,
    this.queuePosition = const Value.absent(),
    required int expectedDurationSec,
    this.actualStartAt = const Value.absent(),
    this.actualEndAt = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.pausedTotalMs = const Value.absent(),
    this.playedDurationMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       status = Value(status),
       origin = Value(origin),
       expectedDurationSec = Value(expectedDurationSec);
  static Insertable<MatchRow> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? courtId,
    Expression<String>? status,
    Expression<String>? origin,
    Expression<int>? queuePosition,
    Expression<int>? expectedDurationSec,
    Expression<int>? actualStartAt,
    Expression<int>? actualEndAt,
    Expression<int>? pausedAt,
    Expression<int>? pausedTotalMs,
    Expression<int>? playedDurationMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (courtId != null) 'court_id': courtId,
      if (status != null) 'status': status,
      if (origin != null) 'origin': origin,
      if (queuePosition != null) 'queue_position': queuePosition,
      if (expectedDurationSec != null)
        'expected_duration_sec': expectedDurationSec,
      if (actualStartAt != null) 'actual_start_at': actualStartAt,
      if (actualEndAt != null) 'actual_end_at': actualEndAt,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (pausedTotalMs != null) 'paused_total_ms': pausedTotalMs,
      if (playedDurationMs != null) 'played_duration_ms': playedDurationMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MatchesCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String?>? courtId,
    Value<MatchStatus>? status,
    Value<MatchOrigin>? origin,
    Value<int>? queuePosition,
    Value<int>? expectedDurationSec,
    Value<int?>? actualStartAt,
    Value<int?>? actualEndAt,
    Value<int?>? pausedAt,
    Value<int>? pausedTotalMs,
    Value<int?>? playedDurationMs,
    Value<int>? rowid,
  }) {
    return MatchesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      courtId: courtId ?? this.courtId,
      status: status ?? this.status,
      origin: origin ?? this.origin,
      queuePosition: queuePosition ?? this.queuePosition,
      expectedDurationSec: expectedDurationSec ?? this.expectedDurationSec,
      actualStartAt: actualStartAt ?? this.actualStartAt,
      actualEndAt: actualEndAt ?? this.actualEndAt,
      pausedAt: pausedAt ?? this.pausedAt,
      pausedTotalMs: pausedTotalMs ?? this.pausedTotalMs,
      playedDurationMs: playedDurationMs ?? this.playedDurationMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (courtId.present) {
      map['court_id'] = Variable<String>(courtId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $MatchesTable.$converterstatus.toSql(status.value),
      );
    }
    if (origin.present) {
      map['origin'] = Variable<String>(
        $MatchesTable.$converterorigin.toSql(origin.value),
      );
    }
    if (queuePosition.present) {
      map['queue_position'] = Variable<int>(queuePosition.value);
    }
    if (expectedDurationSec.present) {
      map['expected_duration_sec'] = Variable<int>(expectedDurationSec.value);
    }
    if (actualStartAt.present) {
      map['actual_start_at'] = Variable<int>(actualStartAt.value);
    }
    if (actualEndAt.present) {
      map['actual_end_at'] = Variable<int>(actualEndAt.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<int>(pausedAt.value);
    }
    if (pausedTotalMs.present) {
      map['paused_total_ms'] = Variable<int>(pausedTotalMs.value);
    }
    if (playedDurationMs.present) {
      map['played_duration_ms'] = Variable<int>(playedDurationMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('courtId: $courtId, ')
          ..write('status: $status, ')
          ..write('origin: $origin, ')
          ..write('queuePosition: $queuePosition, ')
          ..write('expectedDurationSec: $expectedDurationSec, ')
          ..write('actualStartAt: $actualStartAt, ')
          ..write('actualEndAt: $actualEndAt, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('pausedTotalMs: $pausedTotalMs, ')
          ..write('playedDurationMs: $playedDurationMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionEventsTable extends SessionEvents
    with TableInfo<$SessionEventsTable, SessionEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cmdIdMeta = const VerificationMeta('cmdId');
  @override
  late final GeneratedColumn<String> cmdId = GeneratedColumn<String>(
    'cmd_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<SessionCommandKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SessionCommandKind>($SessionEventsTable.$converterkind);
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<String> matchId = GeneratedColumn<String>(
    'match_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matches (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    cmdId,
    sessionId,
    kind,
    occurredAt,
    matchId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionEvent> instance, {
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
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cmdId};
  @override
  SessionEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionEvent(
      cmdId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cmd_id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      kind: $SessionEventsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_id'],
      ),
    );
  }

  @override
  $SessionEventsTable createAlias(String alias) {
    return $SessionEventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SessionCommandKind, String, String> $converterkind =
      const EnumNameConverter<SessionCommandKind>(SessionCommandKind.values);
}

class SessionEvent extends DataClass implements Insertable<SessionEvent> {
  final String cmdId;
  final String sessionId;
  final SessionCommandKind kind;
  final int occurredAt;
  final String? matchId;
  const SessionEvent({
    required this.cmdId,
    required this.sessionId,
    required this.kind,
    required this.occurredAt,
    this.matchId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cmd_id'] = Variable<String>(cmdId);
    map['session_id'] = Variable<String>(sessionId);
    {
      map['kind'] = Variable<String>(
        $SessionEventsTable.$converterkind.toSql(kind),
      );
    }
    map['occurred_at'] = Variable<int>(occurredAt);
    if (!nullToAbsent || matchId != null) {
      map['match_id'] = Variable<String>(matchId);
    }
    return map;
  }

  SessionEventsCompanion toCompanion(bool nullToAbsent) {
    return SessionEventsCompanion(
      cmdId: Value(cmdId),
      sessionId: Value(sessionId),
      kind: Value(kind),
      occurredAt: Value(occurredAt),
      matchId: matchId == null && nullToAbsent
          ? const Value.absent()
          : Value(matchId),
    );
  }

  factory SessionEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionEvent(
      cmdId: serializer.fromJson<String>(json['cmdId']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      kind: $SessionEventsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      occurredAt: serializer.fromJson<int>(json['occurredAt']),
      matchId: serializer.fromJson<String?>(json['matchId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cmdId': serializer.toJson<String>(cmdId),
      'sessionId': serializer.toJson<String>(sessionId),
      'kind': serializer.toJson<String>(
        $SessionEventsTable.$converterkind.toJson(kind),
      ),
      'occurredAt': serializer.toJson<int>(occurredAt),
      'matchId': serializer.toJson<String?>(matchId),
    };
  }

  SessionEvent copyWith({
    String? cmdId,
    String? sessionId,
    SessionCommandKind? kind,
    int? occurredAt,
    Value<String?> matchId = const Value.absent(),
  }) => SessionEvent(
    cmdId: cmdId ?? this.cmdId,
    sessionId: sessionId ?? this.sessionId,
    kind: kind ?? this.kind,
    occurredAt: occurredAt ?? this.occurredAt,
    matchId: matchId.present ? matchId.value : this.matchId,
  );
  SessionEvent copyWithCompanion(SessionEventsCompanion data) {
    return SessionEvent(
      cmdId: data.cmdId.present ? data.cmdId.value : this.cmdId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      kind: data.kind.present ? data.kind.value : this.kind,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionEvent(')
          ..write('cmdId: $cmdId, ')
          ..write('sessionId: $sessionId, ')
          ..write('kind: $kind, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('matchId: $matchId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cmdId, sessionId, kind, occurredAt, matchId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionEvent &&
          other.cmdId == this.cmdId &&
          other.sessionId == this.sessionId &&
          other.kind == this.kind &&
          other.occurredAt == this.occurredAt &&
          other.matchId == this.matchId);
}

class SessionEventsCompanion extends UpdateCompanion<SessionEvent> {
  final Value<String> cmdId;
  final Value<String> sessionId;
  final Value<SessionCommandKind> kind;
  final Value<int> occurredAt;
  final Value<String?> matchId;
  final Value<int> rowid;
  const SessionEventsCompanion({
    this.cmdId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.kind = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.matchId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionEventsCompanion.insert({
    required String cmdId,
    required String sessionId,
    required SessionCommandKind kind,
    required int occurredAt,
    this.matchId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : cmdId = Value(cmdId),
       sessionId = Value(sessionId),
       kind = Value(kind),
       occurredAt = Value(occurredAt);
  static Insertable<SessionEvent> custom({
    Expression<String>? cmdId,
    Expression<String>? sessionId,
    Expression<String>? kind,
    Expression<int>? occurredAt,
    Expression<String>? matchId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cmdId != null) 'cmd_id': cmdId,
      if (sessionId != null) 'session_id': sessionId,
      if (kind != null) 'kind': kind,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (matchId != null) 'match_id': matchId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionEventsCompanion copyWith({
    Value<String>? cmdId,
    Value<String>? sessionId,
    Value<SessionCommandKind>? kind,
    Value<int>? occurredAt,
    Value<String?>? matchId,
    Value<int>? rowid,
  }) {
    return SessionEventsCompanion(
      cmdId: cmdId ?? this.cmdId,
      sessionId: sessionId ?? this.sessionId,
      kind: kind ?? this.kind,
      occurredAt: occurredAt ?? this.occurredAt,
      matchId: matchId ?? this.matchId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cmdId.present) {
      map['cmd_id'] = Variable<String>(cmdId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $SessionEventsTable.$converterkind.toSql(kind.value),
      );
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<String>(matchId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionEventsCompanion(')
          ..write('cmdId: $cmdId, ')
          ..write('sessionId: $sessionId, ')
          ..write('kind: $kind, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('matchId: $matchId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MatchPlayersTable extends MatchPlayers
    with TableInfo<$MatchPlayersTable, MatchPlayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchPlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<String> matchId = GeneratedColumn<String>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matches (id)',
    ),
  );
  static const VerificationMeta _playerSessionIdMeta = const VerificationMeta(
    'playerSessionId',
  );
  @override
  late final GeneratedColumn<String> playerSessionId = GeneratedColumn<String>(
    'player_session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES player_sessions (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<MatchTeam, String> team =
      GeneratedColumn<String>(
        'team',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MatchTeam>($MatchPlayersTable.$converterteam);
  static const VerificationMeta _isLockedMeta = const VerificationMeta(
    'isLocked',
  );
  @override
  late final GeneratedColumn<bool> isLocked = GeneratedColumn<bool>(
    'is_locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    matchId,
    playerSessionId,
    team,
    isLocked,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'match_players';
  @override
  VerificationContext validateIntegrity(
    Insertable<MatchPlayer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('player_session_id')) {
      context.handle(
        _playerSessionIdMeta,
        playerSessionId.isAcceptableOrUnknown(
          data['player_session_id']!,
          _playerSessionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_playerSessionIdMeta);
    }
    if (data.containsKey('is_locked')) {
      context.handle(
        _isLockedMeta,
        isLocked.isAcceptableOrUnknown(data['is_locked']!, _isLockedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {matchId, playerSessionId};
  @override
  MatchPlayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MatchPlayer(
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_id'],
      )!,
      playerSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}player_session_id'],
      )!,
      team: $MatchPlayersTable.$converterteam.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}team'],
        )!,
      ),
      isLocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_locked'],
      )!,
    );
  }

  @override
  $MatchPlayersTable createAlias(String alias) {
    return $MatchPlayersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MatchTeam, String, String> $converterteam =
      const EnumNameConverter<MatchTeam>(MatchTeam.values);
}

class MatchPlayer extends DataClass implements Insertable<MatchPlayer> {
  final String matchId;
  final String playerSessionId;
  final MatchTeam team;
  final bool isLocked;
  const MatchPlayer({
    required this.matchId,
    required this.playerSessionId,
    required this.team,
    required this.isLocked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['match_id'] = Variable<String>(matchId);
    map['player_session_id'] = Variable<String>(playerSessionId);
    {
      map['team'] = Variable<String>(
        $MatchPlayersTable.$converterteam.toSql(team),
      );
    }
    map['is_locked'] = Variable<bool>(isLocked);
    return map;
  }

  MatchPlayersCompanion toCompanion(bool nullToAbsent) {
    return MatchPlayersCompanion(
      matchId: Value(matchId),
      playerSessionId: Value(playerSessionId),
      team: Value(team),
      isLocked: Value(isLocked),
    );
  }

  factory MatchPlayer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MatchPlayer(
      matchId: serializer.fromJson<String>(json['matchId']),
      playerSessionId: serializer.fromJson<String>(json['playerSessionId']),
      team: $MatchPlayersTable.$converterteam.fromJson(
        serializer.fromJson<String>(json['team']),
      ),
      isLocked: serializer.fromJson<bool>(json['isLocked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'matchId': serializer.toJson<String>(matchId),
      'playerSessionId': serializer.toJson<String>(playerSessionId),
      'team': serializer.toJson<String>(
        $MatchPlayersTable.$converterteam.toJson(team),
      ),
      'isLocked': serializer.toJson<bool>(isLocked),
    };
  }

  MatchPlayer copyWith({
    String? matchId,
    String? playerSessionId,
    MatchTeam? team,
    bool? isLocked,
  }) => MatchPlayer(
    matchId: matchId ?? this.matchId,
    playerSessionId: playerSessionId ?? this.playerSessionId,
    team: team ?? this.team,
    isLocked: isLocked ?? this.isLocked,
  );
  MatchPlayer copyWithCompanion(MatchPlayersCompanion data) {
    return MatchPlayer(
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      playerSessionId: data.playerSessionId.present
          ? data.playerSessionId.value
          : this.playerSessionId,
      team: data.team.present ? data.team.value : this.team,
      isLocked: data.isLocked.present ? data.isLocked.value : this.isLocked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MatchPlayer(')
          ..write('matchId: $matchId, ')
          ..write('playerSessionId: $playerSessionId, ')
          ..write('team: $team, ')
          ..write('isLocked: $isLocked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(matchId, playerSessionId, team, isLocked);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MatchPlayer &&
          other.matchId == this.matchId &&
          other.playerSessionId == this.playerSessionId &&
          other.team == this.team &&
          other.isLocked == this.isLocked);
}

class MatchPlayersCompanion extends UpdateCompanion<MatchPlayer> {
  final Value<String> matchId;
  final Value<String> playerSessionId;
  final Value<MatchTeam> team;
  final Value<bool> isLocked;
  final Value<int> rowid;
  const MatchPlayersCompanion({
    this.matchId = const Value.absent(),
    this.playerSessionId = const Value.absent(),
    this.team = const Value.absent(),
    this.isLocked = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MatchPlayersCompanion.insert({
    required String matchId,
    required String playerSessionId,
    required MatchTeam team,
    this.isLocked = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : matchId = Value(matchId),
       playerSessionId = Value(playerSessionId),
       team = Value(team);
  static Insertable<MatchPlayer> custom({
    Expression<String>? matchId,
    Expression<String>? playerSessionId,
    Expression<String>? team,
    Expression<bool>? isLocked,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (matchId != null) 'match_id': matchId,
      if (playerSessionId != null) 'player_session_id': playerSessionId,
      if (team != null) 'team': team,
      if (isLocked != null) 'is_locked': isLocked,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MatchPlayersCompanion copyWith({
    Value<String>? matchId,
    Value<String>? playerSessionId,
    Value<MatchTeam>? team,
    Value<bool>? isLocked,
    Value<int>? rowid,
  }) {
    return MatchPlayersCompanion(
      matchId: matchId ?? this.matchId,
      playerSessionId: playerSessionId ?? this.playerSessionId,
      team: team ?? this.team,
      isLocked: isLocked ?? this.isLocked,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (matchId.present) {
      map['match_id'] = Variable<String>(matchId.value);
    }
    if (playerSessionId.present) {
      map['player_session_id'] = Variable<String>(playerSessionId.value);
    }
    if (team.present) {
      map['team'] = Variable<String>(
        $MatchPlayersTable.$converterteam.toSql(team.value),
      );
    }
    if (isLocked.present) {
      map['is_locked'] = Variable<bool>(isLocked.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchPlayersCompanion(')
          ..write('matchId: $matchId, ')
          ..write('playerSessionId: $playerSessionId, ')
          ..write('team: $team, ')
          ..write('isLocked: $isLocked, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlayerGameHistoryTable extends PlayerGameHistory
    with TableInfo<$PlayerGameHistoryTable, PlayerGameHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayerGameHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<String> matchId = GeneratedColumn<String>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matches (id)',
    ),
  );
  static const VerificationMeta _playerSessionIdMeta = const VerificationMeta(
    'playerSessionId',
  );
  @override
  late final GeneratedColumn<String> playerSessionId = GeneratedColumn<String>(
    'player_session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES player_sessions (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<MatchTeam, String> team =
      GeneratedColumn<String>(
        'team',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MatchTeam>($PlayerGameHistoryTable.$converterteam);
  @override
  List<GeneratedColumn> get $columns => [matchId, playerSessionId, team];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'player_game_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlayerGameHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('player_session_id')) {
      context.handle(
        _playerSessionIdMeta,
        playerSessionId.isAcceptableOrUnknown(
          data['player_session_id']!,
          _playerSessionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_playerSessionIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {matchId, playerSessionId};
  @override
  PlayerGameHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlayerGameHistoryData(
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_id'],
      )!,
      playerSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}player_session_id'],
      )!,
      team: $PlayerGameHistoryTable.$converterteam.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}team'],
        )!,
      ),
    );
  }

  @override
  $PlayerGameHistoryTable createAlias(String alias) {
    return $PlayerGameHistoryTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MatchTeam, String, String> $converterteam =
      const EnumNameConverter<MatchTeam>(MatchTeam.values);
}

class PlayerGameHistoryData extends DataClass
    implements Insertable<PlayerGameHistoryData> {
  final String matchId;
  final String playerSessionId;
  final MatchTeam team;
  const PlayerGameHistoryData({
    required this.matchId,
    required this.playerSessionId,
    required this.team,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['match_id'] = Variable<String>(matchId);
    map['player_session_id'] = Variable<String>(playerSessionId);
    {
      map['team'] = Variable<String>(
        $PlayerGameHistoryTable.$converterteam.toSql(team),
      );
    }
    return map;
  }

  PlayerGameHistoryCompanion toCompanion(bool nullToAbsent) {
    return PlayerGameHistoryCompanion(
      matchId: Value(matchId),
      playerSessionId: Value(playerSessionId),
      team: Value(team),
    );
  }

  factory PlayerGameHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlayerGameHistoryData(
      matchId: serializer.fromJson<String>(json['matchId']),
      playerSessionId: serializer.fromJson<String>(json['playerSessionId']),
      team: $PlayerGameHistoryTable.$converterteam.fromJson(
        serializer.fromJson<String>(json['team']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'matchId': serializer.toJson<String>(matchId),
      'playerSessionId': serializer.toJson<String>(playerSessionId),
      'team': serializer.toJson<String>(
        $PlayerGameHistoryTable.$converterteam.toJson(team),
      ),
    };
  }

  PlayerGameHistoryData copyWith({
    String? matchId,
    String? playerSessionId,
    MatchTeam? team,
  }) => PlayerGameHistoryData(
    matchId: matchId ?? this.matchId,
    playerSessionId: playerSessionId ?? this.playerSessionId,
    team: team ?? this.team,
  );
  PlayerGameHistoryData copyWithCompanion(PlayerGameHistoryCompanion data) {
    return PlayerGameHistoryData(
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      playerSessionId: data.playerSessionId.present
          ? data.playerSessionId.value
          : this.playerSessionId,
      team: data.team.present ? data.team.value : this.team,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlayerGameHistoryData(')
          ..write('matchId: $matchId, ')
          ..write('playerSessionId: $playerSessionId, ')
          ..write('team: $team')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(matchId, playerSessionId, team);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlayerGameHistoryData &&
          other.matchId == this.matchId &&
          other.playerSessionId == this.playerSessionId &&
          other.team == this.team);
}

class PlayerGameHistoryCompanion
    extends UpdateCompanion<PlayerGameHistoryData> {
  final Value<String> matchId;
  final Value<String> playerSessionId;
  final Value<MatchTeam> team;
  final Value<int> rowid;
  const PlayerGameHistoryCompanion({
    this.matchId = const Value.absent(),
    this.playerSessionId = const Value.absent(),
    this.team = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlayerGameHistoryCompanion.insert({
    required String matchId,
    required String playerSessionId,
    required MatchTeam team,
    this.rowid = const Value.absent(),
  }) : matchId = Value(matchId),
       playerSessionId = Value(playerSessionId),
       team = Value(team);
  static Insertable<PlayerGameHistoryData> custom({
    Expression<String>? matchId,
    Expression<String>? playerSessionId,
    Expression<String>? team,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (matchId != null) 'match_id': matchId,
      if (playerSessionId != null) 'player_session_id': playerSessionId,
      if (team != null) 'team': team,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlayerGameHistoryCompanion copyWith({
    Value<String>? matchId,
    Value<String>? playerSessionId,
    Value<MatchTeam>? team,
    Value<int>? rowid,
  }) {
    return PlayerGameHistoryCompanion(
      matchId: matchId ?? this.matchId,
      playerSessionId: playerSessionId ?? this.playerSessionId,
      team: team ?? this.team,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (matchId.present) {
      map['match_id'] = Variable<String>(matchId.value);
    }
    if (playerSessionId.present) {
      map['player_session_id'] = Variable<String>(playerSessionId.value);
    }
    if (team.present) {
      map['team'] = Variable<String>(
        $PlayerGameHistoryTable.$converterteam.toSql(team.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayerGameHistoryCompanion(')
          ..write('matchId: $matchId, ')
          ..write('playerSessionId: $playerSessionId, ')
          ..write('team: $team, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SchedulingConfigsTable extends SchedulingConfigs
    with TableInfo<$SchedulingConfigsTable, SchedulingConfigRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SchedulingConfigsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id)',
    ),
  );
  static const VerificationMeta _configJsonMeta = const VerificationMeta(
    'configJson',
  );
  @override
  late final GeneratedColumn<String> configJson = GeneratedColumn<String>(
    'config_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _compatibilityRevisionMeta =
      const VerificationMeta('compatibilityRevision');
  @override
  late final GeneratedColumn<int> compatibilityRevision = GeneratedColumn<int>(
    'compatibility_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    configJson,
    compatibilityRevision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scheduling_config';
  @override
  VerificationContext validateIntegrity(
    Insertable<SchedulingConfigRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('config_json')) {
      context.handle(
        _configJsonMeta,
        configJson.isAcceptableOrUnknown(data['config_json']!, _configJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_configJsonMeta);
    }
    if (data.containsKey('compatibility_revision')) {
      context.handle(
        _compatibilityRevisionMeta,
        compatibilityRevision.isAcceptableOrUnknown(
          data['compatibility_revision']!,
          _compatibilityRevisionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId};
  @override
  SchedulingConfigRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SchedulingConfigRow(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      configJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_json'],
      )!,
      compatibilityRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}compatibility_revision'],
      )!,
    );
  }

  @override
  $SchedulingConfigsTable createAlias(String alias) {
    return $SchedulingConfigsTable(attachedDatabase, alias);
  }
}

class SchedulingConfigRow extends DataClass
    implements Insertable<SchedulingConfigRow> {
  final String sessionId;
  final String configJson;
  final int compatibilityRevision;
  const SchedulingConfigRow({
    required this.sessionId,
    required this.configJson,
    required this.compatibilityRevision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['config_json'] = Variable<String>(configJson);
    map['compatibility_revision'] = Variable<int>(compatibilityRevision);
    return map;
  }

  SchedulingConfigsCompanion toCompanion(bool nullToAbsent) {
    return SchedulingConfigsCompanion(
      sessionId: Value(sessionId),
      configJson: Value(configJson),
      compatibilityRevision: Value(compatibilityRevision),
    );
  }

  factory SchedulingConfigRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SchedulingConfigRow(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      configJson: serializer.fromJson<String>(json['configJson']),
      compatibilityRevision: serializer.fromJson<int>(
        json['compatibilityRevision'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'configJson': serializer.toJson<String>(configJson),
      'compatibilityRevision': serializer.toJson<int>(compatibilityRevision),
    };
  }

  SchedulingConfigRow copyWith({
    String? sessionId,
    String? configJson,
    int? compatibilityRevision,
  }) => SchedulingConfigRow(
    sessionId: sessionId ?? this.sessionId,
    configJson: configJson ?? this.configJson,
    compatibilityRevision: compatibilityRevision ?? this.compatibilityRevision,
  );
  SchedulingConfigRow copyWithCompanion(SchedulingConfigsCompanion data) {
    return SchedulingConfigRow(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      configJson: data.configJson.present
          ? data.configJson.value
          : this.configJson,
      compatibilityRevision: data.compatibilityRevision.present
          ? data.compatibilityRevision.value
          : this.compatibilityRevision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SchedulingConfigRow(')
          ..write('sessionId: $sessionId, ')
          ..write('configJson: $configJson, ')
          ..write('compatibilityRevision: $compatibilityRevision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sessionId, configJson, compatibilityRevision);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SchedulingConfigRow &&
          other.sessionId == this.sessionId &&
          other.configJson == this.configJson &&
          other.compatibilityRevision == this.compatibilityRevision);
}

class SchedulingConfigsCompanion extends UpdateCompanion<SchedulingConfigRow> {
  final Value<String> sessionId;
  final Value<String> configJson;
  final Value<int> compatibilityRevision;
  final Value<int> rowid;
  const SchedulingConfigsCompanion({
    this.sessionId = const Value.absent(),
    this.configJson = const Value.absent(),
    this.compatibilityRevision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SchedulingConfigsCompanion.insert({
    required String sessionId,
    required String configJson,
    this.compatibilityRevision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       configJson = Value(configJson);
  static Insertable<SchedulingConfigRow> custom({
    Expression<String>? sessionId,
    Expression<String>? configJson,
    Expression<int>? compatibilityRevision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (configJson != null) 'config_json': configJson,
      if (compatibilityRevision != null)
        'compatibility_revision': compatibilityRevision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SchedulingConfigsCompanion copyWith({
    Value<String>? sessionId,
    Value<String>? configJson,
    Value<int>? compatibilityRevision,
    Value<int>? rowid,
  }) {
    return SchedulingConfigsCompanion(
      sessionId: sessionId ?? this.sessionId,
      configJson: configJson ?? this.configJson,
      compatibilityRevision:
          compatibilityRevision ?? this.compatibilityRevision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (configJson.present) {
      map['config_json'] = Variable<String>(configJson.value);
    }
    if (compatibilityRevision.present) {
      map['compatibility_revision'] = Variable<int>(
        compatibilityRevision.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SchedulingConfigsCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('configJson: $configJson, ')
          ..write('compatibilityRevision: $compatibilityRevision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionExpensesTable extends SessionExpenses
    with TableInfo<$SessionExpensesTable, SessionExpense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id)',
    ),
  );
  static const VerificationMeta _combinedRentalCentavosMeta =
      const VerificationMeta('combinedRentalCentavos');
  @override
  late final GeneratedColumn<int> combinedRentalCentavos = GeneratedColumn<int>(
    'combined_rental_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shuttleUnitPriceCentavosMeta =
      const VerificationMeta('shuttleUnitPriceCentavos');
  @override
  late final GeneratedColumn<int> shuttleUnitPriceCentavos =
      GeneratedColumn<int>(
        'shuttle_unit_price_centavos',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _shuttleQuantityMeta = const VerificationMeta(
    'shuttleQuantity',
  );
  @override
  late final GeneratedColumn<int> shuttleQuantity = GeneratedColumn<int>(
    'shuttle_quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    combinedRentalCentavos,
    shuttleUnitPriceCentavos,
    shuttleQuantity,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionExpense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('combined_rental_centavos')) {
      context.handle(
        _combinedRentalCentavosMeta,
        combinedRentalCentavos.isAcceptableOrUnknown(
          data['combined_rental_centavos']!,
          _combinedRentalCentavosMeta,
        ),
      );
    }
    if (data.containsKey('shuttle_unit_price_centavos')) {
      context.handle(
        _shuttleUnitPriceCentavosMeta,
        shuttleUnitPriceCentavos.isAcceptableOrUnknown(
          data['shuttle_unit_price_centavos']!,
          _shuttleUnitPriceCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_shuttleUnitPriceCentavosMeta);
    }
    if (data.containsKey('shuttle_quantity')) {
      context.handle(
        _shuttleQuantityMeta,
        shuttleQuantity.isAcceptableOrUnknown(
          data['shuttle_quantity']!,
          _shuttleQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_shuttleQuantityMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId};
  @override
  SessionExpense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionExpense(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      combinedRentalCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}combined_rental_centavos'],
      ),
      shuttleUnitPriceCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shuttle_unit_price_centavos'],
      )!,
      shuttleQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shuttle_quantity'],
      )!,
    );
  }

  @override
  $SessionExpensesTable createAlias(String alias) {
    return $SessionExpensesTable(attachedDatabase, alias);
  }
}

class SessionExpense extends DataClass implements Insertable<SessionExpense> {
  final String sessionId;
  final int? combinedRentalCentavos;
  final int shuttleUnitPriceCentavos;
  final int shuttleQuantity;
  const SessionExpense({
    required this.sessionId,
    this.combinedRentalCentavos,
    required this.shuttleUnitPriceCentavos,
    required this.shuttleQuantity,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    if (!nullToAbsent || combinedRentalCentavos != null) {
      map['combined_rental_centavos'] = Variable<int>(combinedRentalCentavos);
    }
    map['shuttle_unit_price_centavos'] = Variable<int>(
      shuttleUnitPriceCentavos,
    );
    map['shuttle_quantity'] = Variable<int>(shuttleQuantity);
    return map;
  }

  SessionExpensesCompanion toCompanion(bool nullToAbsent) {
    return SessionExpensesCompanion(
      sessionId: Value(sessionId),
      combinedRentalCentavos: combinedRentalCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(combinedRentalCentavos),
      shuttleUnitPriceCentavos: Value(shuttleUnitPriceCentavos),
      shuttleQuantity: Value(shuttleQuantity),
    );
  }

  factory SessionExpense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionExpense(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      combinedRentalCentavos: serializer.fromJson<int?>(
        json['combinedRentalCentavos'],
      ),
      shuttleUnitPriceCentavos: serializer.fromJson<int>(
        json['shuttleUnitPriceCentavos'],
      ),
      shuttleQuantity: serializer.fromJson<int>(json['shuttleQuantity']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'combinedRentalCentavos': serializer.toJson<int?>(combinedRentalCentavos),
      'shuttleUnitPriceCentavos': serializer.toJson<int>(
        shuttleUnitPriceCentavos,
      ),
      'shuttleQuantity': serializer.toJson<int>(shuttleQuantity),
    };
  }

  SessionExpense copyWith({
    String? sessionId,
    Value<int?> combinedRentalCentavos = const Value.absent(),
    int? shuttleUnitPriceCentavos,
    int? shuttleQuantity,
  }) => SessionExpense(
    sessionId: sessionId ?? this.sessionId,
    combinedRentalCentavos: combinedRentalCentavos.present
        ? combinedRentalCentavos.value
        : this.combinedRentalCentavos,
    shuttleUnitPriceCentavos:
        shuttleUnitPriceCentavos ?? this.shuttleUnitPriceCentavos,
    shuttleQuantity: shuttleQuantity ?? this.shuttleQuantity,
  );
  SessionExpense copyWithCompanion(SessionExpensesCompanion data) {
    return SessionExpense(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      combinedRentalCentavos: data.combinedRentalCentavos.present
          ? data.combinedRentalCentavos.value
          : this.combinedRentalCentavos,
      shuttleUnitPriceCentavos: data.shuttleUnitPriceCentavos.present
          ? data.shuttleUnitPriceCentavos.value
          : this.shuttleUnitPriceCentavos,
      shuttleQuantity: data.shuttleQuantity.present
          ? data.shuttleQuantity.value
          : this.shuttleQuantity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionExpense(')
          ..write('sessionId: $sessionId, ')
          ..write('combinedRentalCentavos: $combinedRentalCentavos, ')
          ..write('shuttleUnitPriceCentavos: $shuttleUnitPriceCentavos, ')
          ..write('shuttleQuantity: $shuttleQuantity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sessionId,
    combinedRentalCentavos,
    shuttleUnitPriceCentavos,
    shuttleQuantity,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionExpense &&
          other.sessionId == this.sessionId &&
          other.combinedRentalCentavos == this.combinedRentalCentavos &&
          other.shuttleUnitPriceCentavos == this.shuttleUnitPriceCentavos &&
          other.shuttleQuantity == this.shuttleQuantity);
}

class SessionExpensesCompanion extends UpdateCompanion<SessionExpense> {
  final Value<String> sessionId;
  final Value<int?> combinedRentalCentavos;
  final Value<int> shuttleUnitPriceCentavos;
  final Value<int> shuttleQuantity;
  final Value<int> rowid;
  const SessionExpensesCompanion({
    this.sessionId = const Value.absent(),
    this.combinedRentalCentavos = const Value.absent(),
    this.shuttleUnitPriceCentavos = const Value.absent(),
    this.shuttleQuantity = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionExpensesCompanion.insert({
    required String sessionId,
    this.combinedRentalCentavos = const Value.absent(),
    required int shuttleUnitPriceCentavos,
    required int shuttleQuantity,
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       shuttleUnitPriceCentavos = Value(shuttleUnitPriceCentavos),
       shuttleQuantity = Value(shuttleQuantity);
  static Insertable<SessionExpense> custom({
    Expression<String>? sessionId,
    Expression<int>? combinedRentalCentavos,
    Expression<int>? shuttleUnitPriceCentavos,
    Expression<int>? shuttleQuantity,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (combinedRentalCentavos != null)
        'combined_rental_centavos': combinedRentalCentavos,
      if (shuttleUnitPriceCentavos != null)
        'shuttle_unit_price_centavos': shuttleUnitPriceCentavos,
      if (shuttleQuantity != null) 'shuttle_quantity': shuttleQuantity,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionExpensesCompanion copyWith({
    Value<String>? sessionId,
    Value<int?>? combinedRentalCentavos,
    Value<int>? shuttleUnitPriceCentavos,
    Value<int>? shuttleQuantity,
    Value<int>? rowid,
  }) {
    return SessionExpensesCompanion(
      sessionId: sessionId ?? this.sessionId,
      combinedRentalCentavos:
          combinedRentalCentavos ?? this.combinedRentalCentavos,
      shuttleUnitPriceCentavos:
          shuttleUnitPriceCentavos ?? this.shuttleUnitPriceCentavos,
      shuttleQuantity: shuttleQuantity ?? this.shuttleQuantity,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (combinedRentalCentavos.present) {
      map['combined_rental_centavos'] = Variable<int>(
        combinedRentalCentavos.value,
      );
    }
    if (shuttleUnitPriceCentavos.present) {
      map['shuttle_unit_price_centavos'] = Variable<int>(
        shuttleUnitPriceCentavos.value,
      );
    }
    if (shuttleQuantity.present) {
      map['shuttle_quantity'] = Variable<int>(shuttleQuantity.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionExpensesCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('combinedRentalCentavos: $combinedRentalCentavos, ')
          ..write('shuttleUnitPriceCentavos: $shuttleUnitPriceCentavos, ')
          ..write('shuttleQuantity: $shuttleQuantity, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CourtExpensesTable extends CourtExpenses
    with TableInfo<$CourtExpensesTable, CourtExpense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CourtExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES session_expenses (session_id)',
    ),
  );
  static const VerificationMeta _courtIdMeta = const VerificationMeta(
    'courtId',
  );
  @override
  late final GeneratedColumn<String> courtId = GeneratedColumn<String>(
    'court_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rentalCentavosMeta = const VerificationMeta(
    'rentalCentavos',
  );
  @override
  late final GeneratedColumn<int> rentalCentavos = GeneratedColumn<int>(
    'rental_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [sessionId, courtId, rentalCentavos];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'court_expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<CourtExpense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('court_id')) {
      context.handle(
        _courtIdMeta,
        courtId.isAcceptableOrUnknown(data['court_id']!, _courtIdMeta),
      );
    } else if (isInserting) {
      context.missing(_courtIdMeta);
    }
    if (data.containsKey('rental_centavos')) {
      context.handle(
        _rentalCentavosMeta,
        rentalCentavos.isAcceptableOrUnknown(
          data['rental_centavos']!,
          _rentalCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rentalCentavosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId, courtId};
  @override
  CourtExpense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CourtExpense(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      courtId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}court_id'],
      )!,
      rentalCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rental_centavos'],
      )!,
    );
  }

  @override
  $CourtExpensesTable createAlias(String alias) {
    return $CourtExpensesTable(attachedDatabase, alias);
  }
}

class CourtExpense extends DataClass implements Insertable<CourtExpense> {
  final String sessionId;
  final String courtId;
  final int rentalCentavos;
  const CourtExpense({
    required this.sessionId,
    required this.courtId,
    required this.rentalCentavos,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['court_id'] = Variable<String>(courtId);
    map['rental_centavos'] = Variable<int>(rentalCentavos);
    return map;
  }

  CourtExpensesCompanion toCompanion(bool nullToAbsent) {
    return CourtExpensesCompanion(
      sessionId: Value(sessionId),
      courtId: Value(courtId),
      rentalCentavos: Value(rentalCentavos),
    );
  }

  factory CourtExpense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CourtExpense(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      courtId: serializer.fromJson<String>(json['courtId']),
      rentalCentavos: serializer.fromJson<int>(json['rentalCentavos']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'courtId': serializer.toJson<String>(courtId),
      'rentalCentavos': serializer.toJson<int>(rentalCentavos),
    };
  }

  CourtExpense copyWith({
    String? sessionId,
    String? courtId,
    int? rentalCentavos,
  }) => CourtExpense(
    sessionId: sessionId ?? this.sessionId,
    courtId: courtId ?? this.courtId,
    rentalCentavos: rentalCentavos ?? this.rentalCentavos,
  );
  CourtExpense copyWithCompanion(CourtExpensesCompanion data) {
    return CourtExpense(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      courtId: data.courtId.present ? data.courtId.value : this.courtId,
      rentalCentavos: data.rentalCentavos.present
          ? data.rentalCentavos.value
          : this.rentalCentavos,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CourtExpense(')
          ..write('sessionId: $sessionId, ')
          ..write('courtId: $courtId, ')
          ..write('rentalCentavos: $rentalCentavos')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sessionId, courtId, rentalCentavos);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CourtExpense &&
          other.sessionId == this.sessionId &&
          other.courtId == this.courtId &&
          other.rentalCentavos == this.rentalCentavos);
}

class CourtExpensesCompanion extends UpdateCompanion<CourtExpense> {
  final Value<String> sessionId;
  final Value<String> courtId;
  final Value<int> rentalCentavos;
  final Value<int> rowid;
  const CourtExpensesCompanion({
    this.sessionId = const Value.absent(),
    this.courtId = const Value.absent(),
    this.rentalCentavos = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CourtExpensesCompanion.insert({
    required String sessionId,
    required String courtId,
    required int rentalCentavos,
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       courtId = Value(courtId),
       rentalCentavos = Value(rentalCentavos);
  static Insertable<CourtExpense> custom({
    Expression<String>? sessionId,
    Expression<String>? courtId,
    Expression<int>? rentalCentavos,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (courtId != null) 'court_id': courtId,
      if (rentalCentavos != null) 'rental_centavos': rentalCentavos,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CourtExpensesCompanion copyWith({
    Value<String>? sessionId,
    Value<String>? courtId,
    Value<int>? rentalCentavos,
    Value<int>? rowid,
  }) {
    return CourtExpensesCompanion(
      sessionId: sessionId ?? this.sessionId,
      courtId: courtId ?? this.courtId,
      rentalCentavos: rentalCentavos ?? this.rentalCentavos,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (courtId.present) {
      map['court_id'] = Variable<String>(courtId.value);
    }
    if (rentalCentavos.present) {
      map['rental_centavos'] = Variable<int>(rentalCentavos.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CourtExpensesCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('courtId: $courtId, ')
          ..write('rentalCentavos: $rentalCentavos, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BillingMembersTable extends BillingMembers
    with TableInfo<$BillingMembersTable, BillingMember> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillingMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _playerSessionIdMeta = const VerificationMeta(
    'playerSessionId',
  );
  @override
  late final GeneratedColumn<String> playerSessionId = GeneratedColumn<String>(
    'player_session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES player_sessions (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<EarlyLeaverPolicy, String>
  policy = GeneratedColumn<String>(
    'policy',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<EarlyLeaverPolicy>($BillingMembersTable.$converterpolicy);
  static const VerificationMeta _customCentavosMeta = const VerificationMeta(
    'customCentavos',
  );
  @override
  late final GeneratedColumn<int> customCentavos = GeneratedColumn<int>(
    'custom_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    playerSessionId,
    policy,
    customCentavos,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'billing_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillingMember> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('player_session_id')) {
      context.handle(
        _playerSessionIdMeta,
        playerSessionId.isAcceptableOrUnknown(
          data['player_session_id']!,
          _playerSessionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_playerSessionIdMeta);
    }
    if (data.containsKey('custom_centavos')) {
      context.handle(
        _customCentavosMeta,
        customCentavos.isAcceptableOrUnknown(
          data['custom_centavos']!,
          _customCentavosMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {playerSessionId};
  @override
  BillingMember map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillingMember(
      playerSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}player_session_id'],
      )!,
      policy: $BillingMembersTable.$converterpolicy.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}policy'],
        )!,
      ),
      customCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}custom_centavos'],
      ),
    );
  }

  @override
  $BillingMembersTable createAlias(String alias) {
    return $BillingMembersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EarlyLeaverPolicy, String, String>
  $converterpolicy = const EnumNameConverter<EarlyLeaverPolicy>(
    EarlyLeaverPolicy.values,
  );
}

class BillingMember extends DataClass implements Insertable<BillingMember> {
  final String playerSessionId;
  final EarlyLeaverPolicy policy;
  final int? customCentavos;
  const BillingMember({
    required this.playerSessionId,
    required this.policy,
    this.customCentavos,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['player_session_id'] = Variable<String>(playerSessionId);
    {
      map['policy'] = Variable<String>(
        $BillingMembersTable.$converterpolicy.toSql(policy),
      );
    }
    if (!nullToAbsent || customCentavos != null) {
      map['custom_centavos'] = Variable<int>(customCentavos);
    }
    return map;
  }

  BillingMembersCompanion toCompanion(bool nullToAbsent) {
    return BillingMembersCompanion(
      playerSessionId: Value(playerSessionId),
      policy: Value(policy),
      customCentavos: customCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(customCentavos),
    );
  }

  factory BillingMember.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillingMember(
      playerSessionId: serializer.fromJson<String>(json['playerSessionId']),
      policy: $BillingMembersTable.$converterpolicy.fromJson(
        serializer.fromJson<String>(json['policy']),
      ),
      customCentavos: serializer.fromJson<int?>(json['customCentavos']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'playerSessionId': serializer.toJson<String>(playerSessionId),
      'policy': serializer.toJson<String>(
        $BillingMembersTable.$converterpolicy.toJson(policy),
      ),
      'customCentavos': serializer.toJson<int?>(customCentavos),
    };
  }

  BillingMember copyWith({
    String? playerSessionId,
    EarlyLeaverPolicy? policy,
    Value<int?> customCentavos = const Value.absent(),
  }) => BillingMember(
    playerSessionId: playerSessionId ?? this.playerSessionId,
    policy: policy ?? this.policy,
    customCentavos: customCentavos.present
        ? customCentavos.value
        : this.customCentavos,
  );
  BillingMember copyWithCompanion(BillingMembersCompanion data) {
    return BillingMember(
      playerSessionId: data.playerSessionId.present
          ? data.playerSessionId.value
          : this.playerSessionId,
      policy: data.policy.present ? data.policy.value : this.policy,
      customCentavos: data.customCentavos.present
          ? data.customCentavos.value
          : this.customCentavos,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillingMember(')
          ..write('playerSessionId: $playerSessionId, ')
          ..write('policy: $policy, ')
          ..write('customCentavos: $customCentavos')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(playerSessionId, policy, customCentavos);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillingMember &&
          other.playerSessionId == this.playerSessionId &&
          other.policy == this.policy &&
          other.customCentavos == this.customCentavos);
}

class BillingMembersCompanion extends UpdateCompanion<BillingMember> {
  final Value<String> playerSessionId;
  final Value<EarlyLeaverPolicy> policy;
  final Value<int?> customCentavos;
  final Value<int> rowid;
  const BillingMembersCompanion({
    this.playerSessionId = const Value.absent(),
    this.policy = const Value.absent(),
    this.customCentavos = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BillingMembersCompanion.insert({
    required String playerSessionId,
    required EarlyLeaverPolicy policy,
    this.customCentavos = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : playerSessionId = Value(playerSessionId),
       policy = Value(policy);
  static Insertable<BillingMember> custom({
    Expression<String>? playerSessionId,
    Expression<String>? policy,
    Expression<int>? customCentavos,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (playerSessionId != null) 'player_session_id': playerSessionId,
      if (policy != null) 'policy': policy,
      if (customCentavos != null) 'custom_centavos': customCentavos,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BillingMembersCompanion copyWith({
    Value<String>? playerSessionId,
    Value<EarlyLeaverPolicy>? policy,
    Value<int?>? customCentavos,
    Value<int>? rowid,
  }) {
    return BillingMembersCompanion(
      playerSessionId: playerSessionId ?? this.playerSessionId,
      policy: policy ?? this.policy,
      customCentavos: customCentavos ?? this.customCentavos,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (playerSessionId.present) {
      map['player_session_id'] = Variable<String>(playerSessionId.value);
    }
    if (policy.present) {
      map['policy'] = Variable<String>(
        $BillingMembersTable.$converterpolicy.toSql(policy.value),
      );
    }
    if (customCentavos.present) {
      map['custom_centavos'] = Variable<int>(customCentavos.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillingMembersCompanion(')
          ..write('playerSessionId: $playerSessionId, ')
          ..write('policy: $policy, ')
          ..write('customCentavos: $customCentavos, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$CourtQueueDatabase extends GeneratedDatabase {
  _$CourtQueueDatabase(QueryExecutor e) : super(e);
  $CourtQueueDatabaseManager get managers => $CourtQueueDatabaseManager(this);
  late final $AppliedCommandsTable appliedCommands = $AppliedCommandsTable(
    this,
  );
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $BillingSnapshotsTable billingSnapshots = $BillingSnapshotsTable(
    this,
  );
  late final $PaymentTransactionsTable paymentTransactions =
      $PaymentTransactionsTable(this);
  late final Trigger paymentTransactionRejectReplacement = Trigger(
    'CREATE TRIGGER payment_transaction_reject_replacement BEFORE INSERT ON payment_transactions WHEN EXISTS (SELECT 1 FROM payment_transactions WHERE cmd_id = NEW.cmd_id) BEGIN SELECT RAISE (ABORT, \'Payment command already recorded\');END',
    'payment_transaction_reject_replacement',
  );
  late final Trigger paymentTransactionRejectUpdate = Trigger(
    'CREATE TRIGGER payment_transaction_reject_update BEFORE UPDATE ON payment_transactions BEGIN SELECT RAISE (ABORT, \'Payment transactions are append-only\');END',
    'payment_transaction_reject_update',
  );
  late final Trigger paymentTransactionRejectDelete = Trigger(
    'CREATE TRIGGER payment_transaction_reject_delete BEFORE DELETE ON payment_transactions BEGIN SELECT RAISE (ABORT, \'Payment transactions are append-only\');END',
    'payment_transaction_reject_delete',
  );
  late final $PlayersTable players = $PlayersTable(this);
  late final $PlayerProfileCommandsTable playerProfileCommands =
      $PlayerProfileCommandsTable(this);
  late final $PlayerSessionsTable playerSessions = $PlayerSessionsTable(this);
  late final $CourtsTable courts = $CourtsTable(this);
  late final $MatchesTable matches = $MatchesTable(this);
  late final $SessionEventsTable sessionEvents = $SessionEventsTable(this);
  late final $MatchPlayersTable matchPlayers = $MatchPlayersTable(this);
  late final $PlayerGameHistoryTable playerGameHistory =
      $PlayerGameHistoryTable(this);
  late final $SchedulingConfigsTable schedulingConfigs =
      $SchedulingConfigsTable(this);
  late final $SessionExpensesTable sessionExpenses = $SessionExpensesTable(
    this,
  );
  late final $CourtExpensesTable courtExpenses = $CourtExpensesTable(this);
  late final $BillingMembersTable billingMembers = $BillingMembersTable(this);
  late final Index oneInProgressMatchPerCourt = Index(
    'one_in_progress_match_per_court',
    'CREATE UNIQUE INDEX one_in_progress_match_per_court ON matches (court_id) WHERE status = \'in_progress\'',
  );
  late final Index oneLockedAssignmentPerPlayerSession = Index(
    'one_locked_assignment_per_player_session',
    'CREATE UNIQUE INDEX one_locked_assignment_per_player_session ON match_players (player_session_id) WHERE is_locked = 1',
  );
  late final Index paymentTransactionsSession = Index(
    'payment_transactions_session',
    'CREATE INDEX payment_transactions_session ON payment_transactions (session_id)',
  );
  late final Trigger billingSnapshotRejectReplacement = Trigger(
    'CREATE TRIGGER billing_snapshot_reject_replacement BEFORE INSERT ON billing_snapshots WHEN EXISTS (SELECT 1 FROM billing_snapshots WHERE session_id = NEW.session_id) BEGIN SELECT RAISE (ABORT, \'Billing is already finalized\');END',
    'billing_snapshot_reject_replacement',
  );
  late final Trigger billingSnapshotRejectUpdate = Trigger(
    'CREATE TRIGGER billing_snapshot_reject_update BEFORE UPDATE ON billing_snapshots BEGIN SELECT RAISE (ABORT, \'Billing snapshots are immutable\');END',
    'billing_snapshot_reject_update',
  );
  late final Trigger billingSnapshotRejectDelete = Trigger(
    'CREATE TRIGGER billing_snapshot_reject_delete BEFORE DELETE ON billing_snapshots BEGIN SELECT RAISE (ABORT, \'Billing snapshots are immutable\');END',
    'billing_snapshot_reject_delete',
  );
  late final Trigger matchPlayersSameSessionInsert = Trigger(
    'CREATE TRIGGER match_players_same_session_insert BEFORE INSERT ON match_players WHEN EXISTS (SELECT 1 FROM matches AS m,player_sessions AS p WHERE m.id = NEW.match_id AND p.id = NEW.player_session_id AND m.session_id <> p.session_id) BEGIN SELECT RAISE (ABORT, \'Match and player assignment must share a session\');END',
    'match_players_same_session_insert',
  );
  late final Trigger matchPlayersSameSessionUpdate = Trigger(
    'CREATE TRIGGER match_players_same_session_update BEFORE UPDATE ON match_players WHEN EXISTS (SELECT 1 FROM matches AS m,player_sessions AS p WHERE m.id = NEW.match_id AND p.id = NEW.player_session_id AND m.session_id <> p.session_id) BEGIN SELECT RAISE (ABORT, \'Match and player assignment must share a session\');END',
    'match_players_same_session_update',
  );
  late final Trigger matchesSameSessionInsert = Trigger(
    'CREATE TRIGGER matches_same_session_insert BEFORE INSERT ON matches WHEN EXISTS (SELECT 1 FROM match_players AS a JOIN player_sessions AS p ON p.id = a.player_session_id WHERE a.match_id = NEW.id AND NEW.session_id <> p.session_id) BEGIN SELECT RAISE (ABORT, \'Match and player assignment must share a session\');END',
    'matches_same_session_insert',
  );
  late final Trigger matchesSameSessionUpdate = Trigger(
    'CREATE TRIGGER matches_same_session_update BEFORE UPDATE OF id, session_id ON matches WHEN EXISTS (SELECT 1 FROM match_players AS a JOIN player_sessions AS p ON p.id = a.player_session_id WHERE a.match_id = NEW.id AND NEW.session_id <> p.session_id) BEGIN SELECT RAISE (ABORT, \'Match and player assignment must share a session\');END',
    'matches_same_session_update',
  );
  late final Trigger playerSessionsSameSessionInsert = Trigger(
    'CREATE TRIGGER player_sessions_same_session_insert BEFORE INSERT ON player_sessions WHEN EXISTS (SELECT 1 FROM match_players AS a JOIN matches AS m ON m.id = a.match_id WHERE a.player_session_id = NEW.id AND m.session_id <> NEW.session_id) BEGIN SELECT RAISE (ABORT, \'Match and player assignment must share a session\');END',
    'player_sessions_same_session_insert',
  );
  late final Trigger playerSessionsSameSessionUpdate = Trigger(
    'CREATE TRIGGER player_sessions_same_session_update BEFORE UPDATE OF id, session_id ON player_sessions WHEN EXISTS (SELECT 1 FROM match_players AS a JOIN matches AS m ON m.id = a.match_id WHERE a.player_session_id = NEW.id AND m.session_id <> NEW.session_id) BEGIN SELECT RAISE (ABORT, \'Match and player assignment must share a session\');END',
    'player_sessions_same_session_update',
  );
  late final Trigger courtExpensePerCourtInsert = Trigger(
    'CREATE TRIGGER court_expense_per_court_insert BEFORE INSERT ON court_expenses WHEN EXISTS (SELECT 1 FROM session_expenses WHERE session_id = NEW.session_id AND combined_rental_centavos IS NOT NULL) BEGIN SELECT RAISE (ABORT, \'Combined rental cannot coexist with court expenses\');END',
    'court_expense_per_court_insert',
  );
  late final Trigger courtExpensePerCourtUpdate = Trigger(
    'CREATE TRIGGER court_expense_per_court_update BEFORE UPDATE ON court_expenses WHEN EXISTS (SELECT 1 FROM session_expenses WHERE session_id = NEW.session_id AND combined_rental_centavos IS NOT NULL) BEGIN SELECT RAISE (ABORT, \'Combined rental cannot coexist with court expenses\');END',
    'court_expense_per_court_update',
  );
  late final Trigger sessionExpenseCombinedInsert = Trigger(
    'CREATE TRIGGER session_expense_combined_insert BEFORE INSERT ON session_expenses WHEN NEW.combined_rental_centavos IS NOT NULL AND EXISTS (SELECT 1 FROM court_expenses WHERE session_id = NEW.session_id) BEGIN SELECT RAISE (ABORT, \'Combined rental cannot coexist with court expenses\');END',
    'session_expense_combined_insert',
  );
  late final Trigger sessionExpenseCombinedUpdate = Trigger(
    'CREATE TRIGGER session_expense_combined_update BEFORE UPDATE OF session_id, combined_rental_centavos ON session_expenses WHEN NEW.combined_rental_centavos IS NOT NULL AND EXISTS (SELECT 1 FROM court_expenses WHERE session_id = NEW.session_id) BEGIN SELECT RAISE (ABORT, \'Combined rental cannot coexist with court expenses\');END',
    'session_expense_combined_update',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appliedCommands,
    sessions,
    billingSnapshots,
    paymentTransactions,
    paymentTransactionRejectReplacement,
    paymentTransactionRejectUpdate,
    paymentTransactionRejectDelete,
    players,
    playerProfileCommands,
    playerSessions,
    courts,
    matches,
    sessionEvents,
    matchPlayers,
    playerGameHistory,
    schedulingConfigs,
    sessionExpenses,
    courtExpenses,
    billingMembers,
    oneInProgressMatchPerCourt,
    oneLockedAssignmentPerPlayerSession,
    paymentTransactionsSession,
    billingSnapshotRejectReplacement,
    billingSnapshotRejectUpdate,
    billingSnapshotRejectDelete,
    matchPlayersSameSessionInsert,
    matchPlayersSameSessionUpdate,
    matchesSameSessionInsert,
    matchesSameSessionUpdate,
    playerSessionsSameSessionInsert,
    playerSessionsSameSessionUpdate,
    courtExpensePerCourtInsert,
    courtExpensePerCourtUpdate,
    sessionExpenseCombinedInsert,
    sessionExpenseCombinedUpdate,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'payment_transactions',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'payment_transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'payment_transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'billing_snapshots',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'billing_snapshots',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'billing_snapshots',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'match_players',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'match_players',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'matches',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'matches',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'player_sessions',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'player_sessions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'court_expenses',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'court_expenses',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'session_expenses',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'session_expenses',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
  ]);
}

typedef $$AppliedCommandsTableCreateCompanionBuilder =
    AppliedCommandsCompanion Function({
      required String cmdId,
      Value<int> rowid,
    });
typedef $$AppliedCommandsTableUpdateCompanionBuilder =
    AppliedCommandsCompanion Function({Value<String> cmdId, Value<int> rowid});

final class $$AppliedCommandsTableReferences
    extends
        BaseReferences<
          _$CourtQueueDatabase,
          $AppliedCommandsTable,
          AppliedCommand
        > {
  $$AppliedCommandsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $PaymentTransactionsTable,
    List<PaymentTransaction>
  >
  _paymentTransactionsRefsTable(_$CourtQueueDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.paymentTransactions,
        aliasName: 'applied_commands__cmd_id__payment_transactions__cmd_id',
      );

  $$PaymentTransactionsTableProcessedTableManager get paymentTransactionsRefs {
    final manager = $$PaymentTransactionsTableTableManager(
      $_db,
      $_db.paymentTransactions,
    ).filter((f) => f.cmdId.cmdId.sqlEquals($_itemColumn<String>('cmd_id')!));

    final cache = $_typedResult.readTableOrNull(
      _paymentTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AppliedCommandsTableFilterComposer
    extends Composer<_$CourtQueueDatabase, $AppliedCommandsTable> {
  $$AppliedCommandsTableFilterComposer({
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

  Expression<bool> paymentTransactionsRefs(
    Expression<bool> Function($$PaymentTransactionsTableFilterComposer f) f,
  ) {
    final $$PaymentTransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cmdId,
      referencedTable: $db.paymentTransactions,
      getReferencedColumn: (t) => t.cmdId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentTransactionsTableFilterComposer(
            $db: $db,
            $table: $db.paymentTransactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AppliedCommandsTableOrderingComposer
    extends Composer<_$CourtQueueDatabase, $AppliedCommandsTable> {
  $$AppliedCommandsTableOrderingComposer({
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

class $$AppliedCommandsTableAnnotationComposer
    extends Composer<_$CourtQueueDatabase, $AppliedCommandsTable> {
  $$AppliedCommandsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cmdId =>
      $composableBuilder(column: $table.cmdId, builder: (column) => column);

  Expression<T> paymentTransactionsRefs<T extends Object>(
    Expression<T> Function($$PaymentTransactionsTableAnnotationComposer a) f,
  ) {
    final $$PaymentTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.cmdId,
          referencedTable: $db.paymentTransactions,
          getReferencedColumn: (t) => t.cmdId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PaymentTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.paymentTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AppliedCommandsTableTableManager
    extends
        RootTableManager<
          _$CourtQueueDatabase,
          $AppliedCommandsTable,
          AppliedCommand,
          $$AppliedCommandsTableFilterComposer,
          $$AppliedCommandsTableOrderingComposer,
          $$AppliedCommandsTableAnnotationComposer,
          $$AppliedCommandsTableCreateCompanionBuilder,
          $$AppliedCommandsTableUpdateCompanionBuilder,
          (AppliedCommand, $$AppliedCommandsTableReferences),
          AppliedCommand,
          PrefetchHooks Function({bool paymentTransactionsRefs})
        > {
  $$AppliedCommandsTableTableManager(
    _$CourtQueueDatabase db,
    $AppliedCommandsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppliedCommandsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppliedCommandsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppliedCommandsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cmdId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppliedCommandsCompanion(cmdId: cmdId, rowid: rowid),
          createCompanionCallback:
              ({
                required String cmdId,
                Value<int> rowid = const Value.absent(),
              }) => AppliedCommandsCompanion.insert(cmdId: cmdId, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppliedCommandsTable, AppliedCommand>(table),
                  $$AppliedCommandsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({paymentTransactionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (paymentTransactionsRefs) db.paymentTransactions,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (paymentTransactionsRefs)
                    await $_getPrefetchedDataByColumns<
                      AppliedCommand,
                      $AppliedCommandsTable,
                      PaymentTransaction,
                      $PaymentTransactionsTable
                    >(
                      currentTable: table,
                      referencedTable: $$AppliedCommandsTableReferences
                          ._paymentTransactionsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$AppliedCommandsTableReferences(
                            db,
                            table,
                            p0,
                          ).paymentTransactionsRefs,
                      currentColumn: 'cmd_id',
                      referencedColumn: 'cmd_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AppliedCommandsTableProcessedTableManager =
    ProcessedTableManager<
      _$CourtQueueDatabase,
      $AppliedCommandsTable,
      AppliedCommand,
      $$AppliedCommandsTableFilterComposer,
      $$AppliedCommandsTableOrderingComposer,
      $$AppliedCommandsTableAnnotationComposer,
      $$AppliedCommandsTableCreateCompanionBuilder,
      $$AppliedCommandsTableUpdateCompanionBuilder,
      (AppliedCommand, $$AppliedCommandsTableReferences),
      AppliedCommand,
      PrefetchHooks Function({bool paymentTransactionsRefs})
    >;
typedef $$SessionsTableCreateCompanionBuilder =
    SessionsCompanion Function({
      required String id,
      required String name,
      required SessionStatus status,
      required int plannedStartAt,
      required int plannedEndAt,
      Value<int?> actualStartAt,
      Value<int?> actualEndAt,
      required int defaultMatchDurationMinutes,
      Value<int> version,
      Value<int?> deletedAt,
      Value<int?> billingCountOverride,
      Value<int> rowid,
    });
typedef $$SessionsTableUpdateCompanionBuilder =
    SessionsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<SessionStatus> status,
      Value<int> plannedStartAt,
      Value<int> plannedEndAt,
      Value<int?> actualStartAt,
      Value<int?> actualEndAt,
      Value<int> defaultMatchDurationMinutes,
      Value<int> version,
      Value<int?> deletedAt,
      Value<int?> billingCountOverride,
      Value<int> rowid,
    });

final class $$SessionsTableReferences
    extends BaseReferences<_$CourtQueueDatabase, $SessionsTable, Session> {
  $$SessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BillingSnapshotsTable, List<BillingSnapshot>>
  _billingSnapshotsRefsTable(_$CourtQueueDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.billingSnapshots,
        aliasName: 'sessions__id__billing_snapshots__session_id',
      );

  $$BillingSnapshotsTableProcessedTableManager get billingSnapshotsRefs {
    final manager = $$BillingSnapshotsTableTableManager(
      $_db,
      $_db.billingSnapshots,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _billingSnapshotsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlayerSessionsTable, List<PlayerSession>>
  _playerSessionsRefsTable(_$CourtQueueDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.playerSessions,
        aliasName: 'sessions__id__player_sessions__session_id',
      );

  $$PlayerSessionsTableProcessedTableManager get playerSessionsRefs {
    final manager = $$PlayerSessionsTableTableManager(
      $_db,
      $_db.playerSessions,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_playerSessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CourtsTable, List<CourtRow>> _courtsRefsTable(
    _$CourtQueueDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.courts,
    aliasName: 'sessions__id__courts__session_id',
  );

  $$CourtsTableProcessedTableManager get courtsRefs {
    final manager = $$CourtsTableTableManager(
      $_db,
      $_db.courts,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_courtsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MatchesTable, List<MatchRow>> _matchesRefsTable(
    _$CourtQueueDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.matches,
    aliasName: 'sessions__id__matches__session_id',
  );

  $$MatchesTableProcessedTableManager get matchesRefs {
    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_matchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionEventsTable, List<SessionEvent>>
  _sessionEventsRefsTable(_$CourtQueueDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sessionEvents,
        aliasName: 'sessions__id__session_events__session_id',
      );

  $$SessionEventsTableProcessedTableManager get sessionEventsRefs {
    final manager = $$SessionEventsTableTableManager(
      $_db,
      $_db.sessionEvents,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SchedulingConfigsTable, List<SchedulingConfigRow>>
  _schedulingConfigsRefsTable(_$CourtQueueDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.schedulingConfigs,
        aliasName: 'sessions__id__scheduling_config__session_id',
      );

  $$SchedulingConfigsTableProcessedTableManager get schedulingConfigsRefs {
    final manager = $$SchedulingConfigsTableTableManager(
      $_db,
      $_db.schedulingConfigs,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _schedulingConfigsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionExpensesTable, List<SessionExpense>>
  _sessionExpensesRefsTable(_$CourtQueueDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sessionExpenses,
        aliasName: 'sessions__id__session_expenses__session_id',
      );

  $$SessionExpensesTableProcessedTableManager get sessionExpensesRefs {
    final manager = $$SessionExpensesTableTableManager(
      $_db,
      $_db.sessionExpenses,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionExpensesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionsTableFilterComposer
    extends Composer<_$CourtQueueDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<SessionStatus, SessionStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get plannedStartAt => $composableBuilder(
    column: $table.plannedStartAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plannedEndAt => $composableBuilder(
    column: $table.plannedEndAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualStartAt => $composableBuilder(
    column: $table.actualStartAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualEndAt => $composableBuilder(
    column: $table.actualEndAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultMatchDurationMinutes => $composableBuilder(
    column: $table.defaultMatchDurationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get billingCountOverride => $composableBuilder(
    column: $table.billingCountOverride,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> billingSnapshotsRefs(
    Expression<bool> Function($$BillingSnapshotsTableFilterComposer f) f,
  ) {
    final $$BillingSnapshotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.billingSnapshots,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillingSnapshotsTableFilterComposer(
            $db: $db,
            $table: $db.billingSnapshots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> playerSessionsRefs(
    Expression<bool> Function($$PlayerSessionsTableFilterComposer f) f,
  ) {
    final $$PlayerSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playerSessions,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerSessionsTableFilterComposer(
            $db: $db,
            $table: $db.playerSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> courtsRefs(
    Expression<bool> Function($$CourtsTableFilterComposer f) f,
  ) {
    final $$CourtsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.courts,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CourtsTableFilterComposer(
            $db: $db,
            $table: $db.courts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> matchesRefs(
    Expression<bool> Function($$MatchesTableFilterComposer f) f,
  ) {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionEventsRefs(
    Expression<bool> Function($$SessionEventsTableFilterComposer f) f,
  ) {
    final $$SessionEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionEvents,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionEventsTableFilterComposer(
            $db: $db,
            $table: $db.sessionEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> schedulingConfigsRefs(
    Expression<bool> Function($$SchedulingConfigsTableFilterComposer f) f,
  ) {
    final $$SchedulingConfigsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.schedulingConfigs,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulingConfigsTableFilterComposer(
            $db: $db,
            $table: $db.schedulingConfigs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionExpensesRefs(
    Expression<bool> Function($$SessionExpensesTableFilterComposer f) f,
  ) {
    final $$SessionExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExpenses,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExpensesTableFilterComposer(
            $db: $db,
            $table: $db.sessionExpenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableOrderingComposer
    extends Composer<_$CourtQueueDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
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

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plannedStartAt => $composableBuilder(
    column: $table.plannedStartAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plannedEndAt => $composableBuilder(
    column: $table.plannedEndAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualStartAt => $composableBuilder(
    column: $table.actualStartAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualEndAt => $composableBuilder(
    column: $table.actualEndAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultMatchDurationMinutes => $composableBuilder(
    column: $table.defaultMatchDurationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get billingCountOverride => $composableBuilder(
    column: $table.billingCountOverride,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$CourtQueueDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<SessionStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get plannedStartAt => $composableBuilder(
    column: $table.plannedStartAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get plannedEndAt => $composableBuilder(
    column: $table.plannedEndAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualStartAt => $composableBuilder(
    column: $table.actualStartAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualEndAt => $composableBuilder(
    column: $table.actualEndAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultMatchDurationMinutes => $composableBuilder(
    column: $table.defaultMatchDurationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get billingCountOverride => $composableBuilder(
    column: $table.billingCountOverride,
    builder: (column) => column,
  );

  Expression<T> billingSnapshotsRefs<T extends Object>(
    Expression<T> Function($$BillingSnapshotsTableAnnotationComposer a) f,
  ) {
    final $$BillingSnapshotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.billingSnapshots,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillingSnapshotsTableAnnotationComposer(
            $db: $db,
            $table: $db.billingSnapshots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> playerSessionsRefs<T extends Object>(
    Expression<T> Function($$PlayerSessionsTableAnnotationComposer a) f,
  ) {
    final $$PlayerSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playerSessions,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.playerSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> courtsRefs<T extends Object>(
    Expression<T> Function($$CourtsTableAnnotationComposer a) f,
  ) {
    final $$CourtsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.courts,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CourtsTableAnnotationComposer(
            $db: $db,
            $table: $db.courts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> matchesRefs<T extends Object>(
    Expression<T> Function($$MatchesTableAnnotationComposer a) f,
  ) {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sessionEventsRefs<T extends Object>(
    Expression<T> Function($$SessionEventsTableAnnotationComposer a) f,
  ) {
    final $$SessionEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionEvents,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> schedulingConfigsRefs<T extends Object>(
    Expression<T> Function($$SchedulingConfigsTableAnnotationComposer a) f,
  ) {
    final $$SchedulingConfigsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.schedulingConfigs,
          getReferencedColumn: (t) => t.sessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SchedulingConfigsTableAnnotationComposer(
                $db: $db,
                $table: $db.schedulingConfigs,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> sessionExpensesRefs<T extends Object>(
    Expression<T> Function($$SessionExpensesTableAnnotationComposer a) f,
  ) {
    final $$SessionExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExpenses,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionExpenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$CourtQueueDatabase,
          $SessionsTable,
          Session,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (Session, $$SessionsTableReferences),
          Session,
          PrefetchHooks Function({
            bool billingSnapshotsRefs,
            bool playerSessionsRefs,
            bool courtsRefs,
            bool matchesRefs,
            bool sessionEventsRefs,
            bool schedulingConfigsRefs,
            bool sessionExpensesRefs,
          })
        > {
  $$SessionsTableTableManager(_$CourtQueueDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<SessionStatus> status = const Value.absent(),
                Value<int> plannedStartAt = const Value.absent(),
                Value<int> plannedEndAt = const Value.absent(),
                Value<int?> actualStartAt = const Value.absent(),
                Value<int?> actualEndAt = const Value.absent(),
                Value<int> defaultMatchDurationMinutes = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int?> billingCountOverride = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                name: name,
                status: status,
                plannedStartAt: plannedStartAt,
                plannedEndAt: plannedEndAt,
                actualStartAt: actualStartAt,
                actualEndAt: actualEndAt,
                defaultMatchDurationMinutes: defaultMatchDurationMinutes,
                version: version,
                deletedAt: deletedAt,
                billingCountOverride: billingCountOverride,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required SessionStatus status,
                required int plannedStartAt,
                required int plannedEndAt,
                Value<int?> actualStartAt = const Value.absent(),
                Value<int?> actualEndAt = const Value.absent(),
                required int defaultMatchDurationMinutes,
                Value<int> version = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int?> billingCountOverride = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionsCompanion.insert(
                id: id,
                name: name,
                status: status,
                plannedStartAt: plannedStartAt,
                plannedEndAt: plannedEndAt,
                actualStartAt: actualStartAt,
                actualEndAt: actualEndAt,
                defaultMatchDurationMinutes: defaultMatchDurationMinutes,
                version: version,
                deletedAt: deletedAt,
                billingCountOverride: billingCountOverride,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionsTable, Session>(table),
                  $$SessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                billingSnapshotsRefs = false,
                playerSessionsRefs = false,
                courtsRefs = false,
                matchesRefs = false,
                sessionEventsRefs = false,
                schedulingConfigsRefs = false,
                sessionExpensesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (billingSnapshotsRefs) db.billingSnapshots,
                    if (playerSessionsRefs) db.playerSessions,
                    if (courtsRefs) db.courts,
                    if (matchesRefs) db.matches,
                    if (sessionEventsRefs) db.sessionEvents,
                    if (schedulingConfigsRefs) db.schedulingConfigs,
                    if (sessionExpensesRefs) db.sessionExpenses,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (billingSnapshotsRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          BillingSnapshot,
                          $BillingSnapshotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._billingSnapshotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).billingSnapshotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (playerSessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          PlayerSession,
                          $PlayerSessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._playerSessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).playerSessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (courtsRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          CourtRow,
                          $CourtsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._courtsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).courtsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (matchesRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          MatchRow,
                          $MatchesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._matchesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).matchesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (sessionEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          SessionEvent,
                          $SessionEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._sessionEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (schedulingConfigsRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          SchedulingConfigRow,
                          $SchedulingConfigsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._schedulingConfigsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).schedulingConfigsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (sessionExpensesRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          SessionExpense,
                          $SessionExpensesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._sessionExpensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionExpensesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$CourtQueueDatabase,
      $SessionsTable,
      Session,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (Session, $$SessionsTableReferences),
      Session,
      PrefetchHooks Function({
        bool billingSnapshotsRefs,
        bool playerSessionsRefs,
        bool courtsRefs,
        bool matchesRefs,
        bool sessionEventsRefs,
        bool schedulingConfigsRefs,
        bool sessionExpensesRefs,
      })
    >;
typedef $$BillingSnapshotsTableCreateCompanionBuilder =
    BillingSnapshotsCompanion Function({
      required String sessionId,
      required int finalizedAt,
      required int courtTotal,
      required int shuttleTotal,
      required int expenseTotal,
      required int billingCount,
      Value<int?> billingCountOverride,
      required String adjustedTotalCentavos,
      required String shortfallCentavos,
      required String surplusCentavos,
      required String duesJson,
      Value<int> rowid,
    });
typedef $$BillingSnapshotsTableUpdateCompanionBuilder =
    BillingSnapshotsCompanion Function({
      Value<String> sessionId,
      Value<int> finalizedAt,
      Value<int> courtTotal,
      Value<int> shuttleTotal,
      Value<int> expenseTotal,
      Value<int> billingCount,
      Value<int?> billingCountOverride,
      Value<String> adjustedTotalCentavos,
      Value<String> shortfallCentavos,
      Value<String> surplusCentavos,
      Value<String> duesJson,
      Value<int> rowid,
    });

final class $$BillingSnapshotsTableReferences
    extends
        BaseReferences<
          _$CourtQueueDatabase,
          $BillingSnapshotsTable,
          BillingSnapshot
        > {
  $$BillingSnapshotsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionsTable _sessionIdTable(_$CourtQueueDatabase db) =>
      db.sessions.createAlias('billing_snapshots__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BillingSnapshotsTableFilterComposer
    extends Composer<_$CourtQueueDatabase, $BillingSnapshotsTable> {
  $$BillingSnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get finalizedAt => $composableBuilder(
    column: $table.finalizedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get courtTotal => $composableBuilder(
    column: $table.courtTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shuttleTotal => $composableBuilder(
    column: $table.shuttleTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expenseTotal => $composableBuilder(
    column: $table.expenseTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get billingCount => $composableBuilder(
    column: $table.billingCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get billingCountOverride => $composableBuilder(
    column: $table.billingCountOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get adjustedTotalCentavos => $composableBuilder(
    column: $table.adjustedTotalCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortfallCentavos => $composableBuilder(
    column: $table.shortfallCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get surplusCentavos => $composableBuilder(
    column: $table.surplusCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get duesJson => $composableBuilder(
    column: $table.duesJson,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillingSnapshotsTableOrderingComposer
    extends Composer<_$CourtQueueDatabase, $BillingSnapshotsTable> {
  $$BillingSnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get finalizedAt => $composableBuilder(
    column: $table.finalizedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get courtTotal => $composableBuilder(
    column: $table.courtTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shuttleTotal => $composableBuilder(
    column: $table.shuttleTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expenseTotal => $composableBuilder(
    column: $table.expenseTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get billingCount => $composableBuilder(
    column: $table.billingCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get billingCountOverride => $composableBuilder(
    column: $table.billingCountOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get adjustedTotalCentavos => $composableBuilder(
    column: $table.adjustedTotalCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortfallCentavos => $composableBuilder(
    column: $table.shortfallCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surplusCentavos => $composableBuilder(
    column: $table.surplusCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get duesJson => $composableBuilder(
    column: $table.duesJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillingSnapshotsTableAnnotationComposer
    extends Composer<_$CourtQueueDatabase, $BillingSnapshotsTable> {
  $$BillingSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get finalizedAt => $composableBuilder(
    column: $table.finalizedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get courtTotal => $composableBuilder(
    column: $table.courtTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get shuttleTotal => $composableBuilder(
    column: $table.shuttleTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expenseTotal => $composableBuilder(
    column: $table.expenseTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get billingCount => $composableBuilder(
    column: $table.billingCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get billingCountOverride => $composableBuilder(
    column: $table.billingCountOverride,
    builder: (column) => column,
  );

  GeneratedColumn<String> get adjustedTotalCentavos => $composableBuilder(
    column: $table.adjustedTotalCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shortfallCentavos => $composableBuilder(
    column: $table.shortfallCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get surplusCentavos => $composableBuilder(
    column: $table.surplusCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get duesJson =>
      $composableBuilder(column: $table.duesJson, builder: (column) => column);

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillingSnapshotsTableTableManager
    extends
        RootTableManager<
          _$CourtQueueDatabase,
          $BillingSnapshotsTable,
          BillingSnapshot,
          $$BillingSnapshotsTableFilterComposer,
          $$BillingSnapshotsTableOrderingComposer,
          $$BillingSnapshotsTableAnnotationComposer,
          $$BillingSnapshotsTableCreateCompanionBuilder,
          $$BillingSnapshotsTableUpdateCompanionBuilder,
          (BillingSnapshot, $$BillingSnapshotsTableReferences),
          BillingSnapshot,
          PrefetchHooks Function({bool sessionId})
        > {
  $$BillingSnapshotsTableTableManager(
    _$CourtQueueDatabase db,
    $BillingSnapshotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillingSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillingSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillingSnapshotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<int> finalizedAt = const Value.absent(),
                Value<int> courtTotal = const Value.absent(),
                Value<int> shuttleTotal = const Value.absent(),
                Value<int> expenseTotal = const Value.absent(),
                Value<int> billingCount = const Value.absent(),
                Value<int?> billingCountOverride = const Value.absent(),
                Value<String> adjustedTotalCentavos = const Value.absent(),
                Value<String> shortfallCentavos = const Value.absent(),
                Value<String> surplusCentavos = const Value.absent(),
                Value<String> duesJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BillingSnapshotsCompanion(
                sessionId: sessionId,
                finalizedAt: finalizedAt,
                courtTotal: courtTotal,
                shuttleTotal: shuttleTotal,
                expenseTotal: expenseTotal,
                billingCount: billingCount,
                billingCountOverride: billingCountOverride,
                adjustedTotalCentavos: adjustedTotalCentavos,
                shortfallCentavos: shortfallCentavos,
                surplusCentavos: surplusCentavos,
                duesJson: duesJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required int finalizedAt,
                required int courtTotal,
                required int shuttleTotal,
                required int expenseTotal,
                required int billingCount,
                Value<int?> billingCountOverride = const Value.absent(),
                required String adjustedTotalCentavos,
                required String shortfallCentavos,
                required String surplusCentavos,
                required String duesJson,
                Value<int> rowid = const Value.absent(),
              }) => BillingSnapshotsCompanion.insert(
                sessionId: sessionId,
                finalizedAt: finalizedAt,
                courtTotal: courtTotal,
                shuttleTotal: shuttleTotal,
                expenseTotal: expenseTotal,
                billingCount: billingCount,
                billingCountOverride: billingCountOverride,
                adjustedTotalCentavos: adjustedTotalCentavos,
                shortfallCentavos: shortfallCentavos,
                surplusCentavos: surplusCentavos,
                duesJson: duesJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillingSnapshotsTable, BillingSnapshot>(table),
                  $$BillingSnapshotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable:
                                    $$BillingSnapshotsTableReferences
                                        ._sessionIdTable(db),
                                referencedColumn:
                                    $$BillingSnapshotsTableReferences
                                        ._sessionIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BillingSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$CourtQueueDatabase,
      $BillingSnapshotsTable,
      BillingSnapshot,
      $$BillingSnapshotsTableFilterComposer,
      $$BillingSnapshotsTableOrderingComposer,
      $$BillingSnapshotsTableAnnotationComposer,
      $$BillingSnapshotsTableCreateCompanionBuilder,
      $$BillingSnapshotsTableUpdateCompanionBuilder,
      (BillingSnapshot, $$BillingSnapshotsTableReferences),
      BillingSnapshot,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$PaymentTransactionsTableCreateCompanionBuilder =
    PaymentTransactionsCompanion Function({
      required String cmdId,
      required String sessionId,
      required String membershipId,
      required int amountCentavos,
      required int recordedAt,
      Value<int> rowid,
    });
typedef $$PaymentTransactionsTableUpdateCompanionBuilder =
    PaymentTransactionsCompanion Function({
      Value<String> cmdId,
      Value<String> sessionId,
      Value<String> membershipId,
      Value<int> amountCentavos,
      Value<int> recordedAt,
      Value<int> rowid,
    });

final class $$PaymentTransactionsTableReferences
    extends
        BaseReferences<
          _$CourtQueueDatabase,
          $PaymentTransactionsTable,
          PaymentTransaction
        > {
  $$PaymentTransactionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AppliedCommandsTable _cmdIdTable(_$CourtQueueDatabase db) => db
      .appliedCommands
      .createAlias('payment_transactions__cmd_id__applied_commands__cmd_id');

  $$AppliedCommandsTableProcessedTableManager get cmdId {
    final $_column = $_itemColumn<String>('cmd_id')!;

    final manager = $$AppliedCommandsTableTableManager(
      $_db,
      $_db.appliedCommands,
    ).filter((f) => f.cmdId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cmdIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PaymentTransactionsTableFilterComposer
    extends Composer<_$CourtQueueDatabase, $PaymentTransactionsTable> {
  $$PaymentTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountCentavos => $composableBuilder(
    column: $table.amountCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AppliedCommandsTableFilterComposer get cmdId {
    final $$AppliedCommandsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cmdId,
      referencedTable: $db.appliedCommands,
      getReferencedColumn: (t) => t.cmdId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppliedCommandsTableFilterComposer(
            $db: $db,
            $table: $db.appliedCommands,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentTransactionsTableOrderingComposer
    extends Composer<_$CourtQueueDatabase, $PaymentTransactionsTable> {
  $$PaymentTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountCentavos => $composableBuilder(
    column: $table.amountCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AppliedCommandsTableOrderingComposer get cmdId {
    final $$AppliedCommandsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cmdId,
      referencedTable: $db.appliedCommands,
      getReferencedColumn: (t) => t.cmdId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppliedCommandsTableOrderingComposer(
            $db: $db,
            $table: $db.appliedCommands,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentTransactionsTableAnnotationComposer
    extends Composer<_$CourtQueueDatabase, $PaymentTransactionsTable> {
  $$PaymentTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountCentavos => $composableBuilder(
    column: $table.amountCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  $$AppliedCommandsTableAnnotationComposer get cmdId {
    final $$AppliedCommandsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cmdId,
      referencedTable: $db.appliedCommands,
      getReferencedColumn: (t) => t.cmdId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppliedCommandsTableAnnotationComposer(
            $db: $db,
            $table: $db.appliedCommands,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentTransactionsTableTableManager
    extends
        RootTableManager<
          _$CourtQueueDatabase,
          $PaymentTransactionsTable,
          PaymentTransaction,
          $$PaymentTransactionsTableFilterComposer,
          $$PaymentTransactionsTableOrderingComposer,
          $$PaymentTransactionsTableAnnotationComposer,
          $$PaymentTransactionsTableCreateCompanionBuilder,
          $$PaymentTransactionsTableUpdateCompanionBuilder,
          (PaymentTransaction, $$PaymentTransactionsTableReferences),
          PaymentTransaction,
          PrefetchHooks Function({bool cmdId})
        > {
  $$PaymentTransactionsTableTableManager(
    _$CourtQueueDatabase db,
    $PaymentTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentTransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentTransactionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PaymentTransactionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> cmdId = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> membershipId = const Value.absent(),
                Value<int> amountCentavos = const Value.absent(),
                Value<int> recordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaymentTransactionsCompanion(
                cmdId: cmdId,
                sessionId: sessionId,
                membershipId: membershipId,
                amountCentavos: amountCentavos,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cmdId,
                required String sessionId,
                required String membershipId,
                required int amountCentavos,
                required int recordedAt,
                Value<int> rowid = const Value.absent(),
              }) => PaymentTransactionsCompanion.insert(
                cmdId: cmdId,
                sessionId: sessionId,
                membershipId: membershipId,
                amountCentavos: amountCentavos,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaymentTransactionsTable, PaymentTransaction>(
                    table,
                  ),
                  $$PaymentTransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cmdId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cmdId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.cmdId,
                                referencedTable:
                                    $$PaymentTransactionsTableReferences
                                        ._cmdIdTable(db),
                                referencedColumn:
                                    $$PaymentTransactionsTableReferences
                                        ._cmdIdTable(db)
                                        .cmdId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PaymentTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$CourtQueueDatabase,
      $PaymentTransactionsTable,
      PaymentTransaction,
      $$PaymentTransactionsTableFilterComposer,
      $$PaymentTransactionsTableOrderingComposer,
      $$PaymentTransactionsTableAnnotationComposer,
      $$PaymentTransactionsTableCreateCompanionBuilder,
      $$PaymentTransactionsTableUpdateCompanionBuilder,
      (PaymentTransaction, $$PaymentTransactionsTableReferences),
      PaymentTransaction,
      PrefetchHooks Function({bool cmdId})
    >;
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

final class $$PlayersTableReferences
    extends BaseReferences<_$CourtQueueDatabase, $PlayersTable, Player> {
  $$PlayersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlayerSessionsTable, List<PlayerSession>>
  _playerSessionsRefsTable(_$CourtQueueDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.playerSessions,
        aliasName: 'players__id__player_sessions__player_id',
      );

  $$PlayerSessionsTableProcessedTableManager get playerSessionsRefs {
    final manager = $$PlayerSessionsTableTableManager(
      $_db,
      $_db.playerSessions,
    ).filter((f) => f.playerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_playerSessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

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

  Expression<bool> playerSessionsRefs(
    Expression<bool> Function($$PlayerSessionsTableFilterComposer f) f,
  ) {
    final $$PlayerSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playerSessions,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerSessionsTableFilterComposer(
            $db: $db,
            $table: $db.playerSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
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

  Expression<T> playerSessionsRefs<T extends Object>(
    Expression<T> Function($$PlayerSessionsTableAnnotationComposer a) f,
  ) {
    final $$PlayerSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playerSessions,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.playerSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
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
          (Player, $$PlayersTableReferences),
          Player,
          PrefetchHooks Function({bool playerSessionsRefs})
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
                  $$PlayersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playerSessionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (playerSessionsRefs) db.playerSessions,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (playerSessionsRefs)
                    await $_getPrefetchedDataByColumns<
                      Player,
                      $PlayersTable,
                      PlayerSession,
                      $PlayerSessionsTable
                    >(
                      currentTable: table,
                      referencedTable: $$PlayersTableReferences
                          ._playerSessionsRefsTable(db),
                      managerFromTypedResult: (p0) => $$PlayersTableReferences(
                        db,
                        table,
                        p0,
                      ).playerSessionsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'player_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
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
      (Player, $$PlayersTableReferences),
      Player,
      PrefetchHooks Function({bool playerSessionsRefs})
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
typedef $$PlayerSessionsTableCreateCompanionBuilder =
    PlayerSessionsCompanion Function({
      required String id,
      required String sessionId,
      required String playerId,
      required AttendanceStatus status,
      Value<int?> expectedArrivalAt,
      Value<int?> expectedDepartureAt,
      Value<int?> actualArrivalAt,
      Value<int?> actualDepartureAt,
      Value<int?> waitingSince,
      Value<bool> everPresent,
      Value<int?> removedAt,
      Value<int> rowid,
    });
typedef $$PlayerSessionsTableUpdateCompanionBuilder =
    PlayerSessionsCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<String> playerId,
      Value<AttendanceStatus> status,
      Value<int?> expectedArrivalAt,
      Value<int?> expectedDepartureAt,
      Value<int?> actualArrivalAt,
      Value<int?> actualDepartureAt,
      Value<int?> waitingSince,
      Value<bool> everPresent,
      Value<int?> removedAt,
      Value<int> rowid,
    });

final class $$PlayerSessionsTableReferences
    extends
        BaseReferences<
          _$CourtQueueDatabase,
          $PlayerSessionsTable,
          PlayerSession
        > {
  $$PlayerSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionsTable _sessionIdTable(_$CourtQueueDatabase db) =>
      db.sessions.createAlias('player_sessions__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlayersTable _playerIdTable(_$CourtQueueDatabase db) =>
      db.players.createAlias('player_sessions__player_id__players__id');

  $$PlayersTableProcessedTableManager get playerId {
    final $_column = $_itemColumn<String>('player_id')!;

    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MatchPlayersTable, List<MatchPlayer>>
  _matchPlayersRefsTable(_$CourtQueueDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.matchPlayers,
        aliasName: 'player_sessions__id__match_players__player_session_id',
      );

  $$MatchPlayersTableProcessedTableManager get matchPlayersRefs {
    final manager = $$MatchPlayersTableTableManager($_db, $_db.matchPlayers)
        .filter(
          (f) => f.playerSessionId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_matchPlayersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PlayerGameHistoryTable,
    List<PlayerGameHistoryData>
  >
  _playerGameHistoryRefsTable(_$CourtQueueDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.playerGameHistory,
        aliasName:
            'player_sessions__id__player_game_history__player_session_id',
      );

  $$PlayerGameHistoryTableProcessedTableManager get playerGameHistoryRefs {
    final manager =
        $$PlayerGameHistoryTableTableManager(
          $_db,
          $_db.playerGameHistory,
        ).filter(
          (f) => f.playerSessionId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _playerGameHistoryRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BillingMembersTable, List<BillingMember>>
  _billingMembersRefsTable(_$CourtQueueDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.billingMembers,
        aliasName: 'player_sessions__id__billing_members__player_session_id',
      );

  $$BillingMembersTableProcessedTableManager get billingMembersRefs {
    final manager = $$BillingMembersTableTableManager($_db, $_db.billingMembers)
        .filter(
          (f) => f.playerSessionId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_billingMembersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlayerSessionsTableFilterComposer
    extends Composer<_$CourtQueueDatabase, $PlayerSessionsTable> {
  $$PlayerSessionsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<AttendanceStatus, AttendanceStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get expectedArrivalAt => $composableBuilder(
    column: $table.expectedArrivalAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedDepartureAt => $composableBuilder(
    column: $table.expectedDepartureAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualArrivalAt => $composableBuilder(
    column: $table.actualArrivalAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualDepartureAt => $composableBuilder(
    column: $table.actualDepartureAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get waitingSince => $composableBuilder(
    column: $table.waitingSince,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get everPresent => $composableBuilder(
    column: $table.everPresent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get removedAt => $composableBuilder(
    column: $table.removedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableFilterComposer get playerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> matchPlayersRefs(
    Expression<bool> Function($$MatchPlayersTableFilterComposer f) f,
  ) {
    final $$MatchPlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchPlayers,
      getReferencedColumn: (t) => t.playerSessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPlayersTableFilterComposer(
            $db: $db,
            $table: $db.matchPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> playerGameHistoryRefs(
    Expression<bool> Function($$PlayerGameHistoryTableFilterComposer f) f,
  ) {
    final $$PlayerGameHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playerGameHistory,
      getReferencedColumn: (t) => t.playerSessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerGameHistoryTableFilterComposer(
            $db: $db,
            $table: $db.playerGameHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> billingMembersRefs(
    Expression<bool> Function($$BillingMembersTableFilterComposer f) f,
  ) {
    final $$BillingMembersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.billingMembers,
      getReferencedColumn: (t) => t.playerSessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillingMembersTableFilterComposer(
            $db: $db,
            $table: $db.billingMembers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlayerSessionsTableOrderingComposer
    extends Composer<_$CourtQueueDatabase, $PlayerSessionsTable> {
  $$PlayerSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedArrivalAt => $composableBuilder(
    column: $table.expectedArrivalAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedDepartureAt => $composableBuilder(
    column: $table.expectedDepartureAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualArrivalAt => $composableBuilder(
    column: $table.actualArrivalAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualDepartureAt => $composableBuilder(
    column: $table.actualDepartureAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get waitingSince => $composableBuilder(
    column: $table.waitingSince,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get everPresent => $composableBuilder(
    column: $table.everPresent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get removedAt => $composableBuilder(
    column: $table.removedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableOrderingComposer get playerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayerSessionsTableAnnotationComposer
    extends Composer<_$CourtQueueDatabase, $PlayerSessionsTable> {
  $$PlayerSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AttendanceStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get expectedArrivalAt => $composableBuilder(
    column: $table.expectedArrivalAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedDepartureAt => $composableBuilder(
    column: $table.expectedDepartureAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualArrivalAt => $composableBuilder(
    column: $table.actualArrivalAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualDepartureAt => $composableBuilder(
    column: $table.actualDepartureAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get waitingSince => $composableBuilder(
    column: $table.waitingSince,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get everPresent => $composableBuilder(
    column: $table.everPresent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get removedAt =>
      $composableBuilder(column: $table.removedAt, builder: (column) => column);

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableAnnotationComposer get playerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> matchPlayersRefs<T extends Object>(
    Expression<T> Function($$MatchPlayersTableAnnotationComposer a) f,
  ) {
    final $$MatchPlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchPlayers,
      getReferencedColumn: (t) => t.playerSessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.matchPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> playerGameHistoryRefs<T extends Object>(
    Expression<T> Function($$PlayerGameHistoryTableAnnotationComposer a) f,
  ) {
    final $$PlayerGameHistoryTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.playerGameHistory,
          getReferencedColumn: (t) => t.playerSessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlayerGameHistoryTableAnnotationComposer(
                $db: $db,
                $table: $db.playerGameHistory,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> billingMembersRefs<T extends Object>(
    Expression<T> Function($$BillingMembersTableAnnotationComposer a) f,
  ) {
    final $$BillingMembersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.billingMembers,
      getReferencedColumn: (t) => t.playerSessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillingMembersTableAnnotationComposer(
            $db: $db,
            $table: $db.billingMembers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlayerSessionsTableTableManager
    extends
        RootTableManager<
          _$CourtQueueDatabase,
          $PlayerSessionsTable,
          PlayerSession,
          $$PlayerSessionsTableFilterComposer,
          $$PlayerSessionsTableOrderingComposer,
          $$PlayerSessionsTableAnnotationComposer,
          $$PlayerSessionsTableCreateCompanionBuilder,
          $$PlayerSessionsTableUpdateCompanionBuilder,
          (PlayerSession, $$PlayerSessionsTableReferences),
          PlayerSession,
          PrefetchHooks Function({
            bool sessionId,
            bool playerId,
            bool matchPlayersRefs,
            bool playerGameHistoryRefs,
            bool billingMembersRefs,
          })
        > {
  $$PlayerSessionsTableTableManager(
    _$CourtQueueDatabase db,
    $PlayerSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayerSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayerSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayerSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> playerId = const Value.absent(),
                Value<AttendanceStatus> status = const Value.absent(),
                Value<int?> expectedArrivalAt = const Value.absent(),
                Value<int?> expectedDepartureAt = const Value.absent(),
                Value<int?> actualArrivalAt = const Value.absent(),
                Value<int?> actualDepartureAt = const Value.absent(),
                Value<int?> waitingSince = const Value.absent(),
                Value<bool> everPresent = const Value.absent(),
                Value<int?> removedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlayerSessionsCompanion(
                id: id,
                sessionId: sessionId,
                playerId: playerId,
                status: status,
                expectedArrivalAt: expectedArrivalAt,
                expectedDepartureAt: expectedDepartureAt,
                actualArrivalAt: actualArrivalAt,
                actualDepartureAt: actualDepartureAt,
                waitingSince: waitingSince,
                everPresent: everPresent,
                removedAt: removedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required String playerId,
                required AttendanceStatus status,
                Value<int?> expectedArrivalAt = const Value.absent(),
                Value<int?> expectedDepartureAt = const Value.absent(),
                Value<int?> actualArrivalAt = const Value.absent(),
                Value<int?> actualDepartureAt = const Value.absent(),
                Value<int?> waitingSince = const Value.absent(),
                Value<bool> everPresent = const Value.absent(),
                Value<int?> removedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlayerSessionsCompanion.insert(
                id: id,
                sessionId: sessionId,
                playerId: playerId,
                status: status,
                expectedArrivalAt: expectedArrivalAt,
                expectedDepartureAt: expectedDepartureAt,
                actualArrivalAt: actualArrivalAt,
                actualDepartureAt: actualDepartureAt,
                waitingSince: waitingSince,
                everPresent: everPresent,
                removedAt: removedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayerSessionsTable, PlayerSession>(table),
                  $$PlayerSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sessionId = false,
                playerId = false,
                matchPlayersRefs = false,
                playerGameHistoryRefs = false,
                billingMembersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (matchPlayersRefs) db.matchPlayers,
                    if (playerGameHistoryRefs) db.playerGameHistory,
                    if (billingMembersRefs) db.billingMembers,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (sessionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.sessionId,
                                    referencedTable:
                                        $$PlayerSessionsTableReferences
                                            ._sessionIdTable(db),
                                    referencedColumn:
                                        $$PlayerSessionsTableReferences
                                            ._sessionIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (playerId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.playerId,
                                    referencedTable:
                                        $$PlayerSessionsTableReferences
                                            ._playerIdTable(db),
                                    referencedColumn:
                                        $$PlayerSessionsTableReferences
                                            ._playerIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (matchPlayersRefs)
                        await $_getPrefetchedDataByColumns<
                          PlayerSession,
                          $PlayerSessionsTable,
                          MatchPlayer,
                          $MatchPlayersTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlayerSessionsTableReferences
                              ._matchPlayersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayerSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).matchPlayersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'player_session_id',
                          typedResults: items,
                        ),
                      if (playerGameHistoryRefs)
                        await $_getPrefetchedDataByColumns<
                          PlayerSession,
                          $PlayerSessionsTable,
                          PlayerGameHistoryData,
                          $PlayerGameHistoryTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlayerSessionsTableReferences
                              ._playerGameHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayerSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).playerGameHistoryRefs,
                          currentColumn: 'id',
                          referencedColumn: 'player_session_id',
                          typedResults: items,
                        ),
                      if (billingMembersRefs)
                        await $_getPrefetchedDataByColumns<
                          PlayerSession,
                          $PlayerSessionsTable,
                          BillingMember,
                          $BillingMembersTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlayerSessionsTableReferences
                              ._billingMembersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayerSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).billingMembersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'player_session_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PlayerSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$CourtQueueDatabase,
      $PlayerSessionsTable,
      PlayerSession,
      $$PlayerSessionsTableFilterComposer,
      $$PlayerSessionsTableOrderingComposer,
      $$PlayerSessionsTableAnnotationComposer,
      $$PlayerSessionsTableCreateCompanionBuilder,
      $$PlayerSessionsTableUpdateCompanionBuilder,
      (PlayerSession, $$PlayerSessionsTableReferences),
      PlayerSession,
      PrefetchHooks Function({
        bool sessionId,
        bool playerId,
        bool matchPlayersRefs,
        bool playerGameHistoryRefs,
        bool billingMembersRefs,
      })
    >;
typedef $$CourtsTableCreateCompanionBuilder =
    CourtsCompanion Function({
      required String id,
      required String sessionId,
      required int number,
      Value<bool> isOperational,
      Value<int> rowid,
    });
typedef $$CourtsTableUpdateCompanionBuilder =
    CourtsCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<int> number,
      Value<bool> isOperational,
      Value<int> rowid,
    });

final class $$CourtsTableReferences
    extends BaseReferences<_$CourtQueueDatabase, $CourtsTable, CourtRow> {
  $$CourtsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SessionsTable _sessionIdTable(_$CourtQueueDatabase db) =>
      db.sessions.createAlias('courts__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CourtsTableFilterComposer
    extends Composer<_$CourtQueueDatabase, $CourtsTable> {
  $$CourtsTableFilterComposer({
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

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOperational => $composableBuilder(
    column: $table.isOperational,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CourtsTableOrderingComposer
    extends Composer<_$CourtQueueDatabase, $CourtsTable> {
  $$CourtsTableOrderingComposer({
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

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOperational => $composableBuilder(
    column: $table.isOperational,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CourtsTableAnnotationComposer
    extends Composer<_$CourtQueueDatabase, $CourtsTable> {
  $$CourtsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<bool> get isOperational => $composableBuilder(
    column: $table.isOperational,
    builder: (column) => column,
  );

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CourtsTableTableManager
    extends
        RootTableManager<
          _$CourtQueueDatabase,
          $CourtsTable,
          CourtRow,
          $$CourtsTableFilterComposer,
          $$CourtsTableOrderingComposer,
          $$CourtsTableAnnotationComposer,
          $$CourtsTableCreateCompanionBuilder,
          $$CourtsTableUpdateCompanionBuilder,
          (CourtRow, $$CourtsTableReferences),
          CourtRow,
          PrefetchHooks Function({bool sessionId})
        > {
  $$CourtsTableTableManager(_$CourtQueueDatabase db, $CourtsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CourtsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CourtsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CourtsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<bool> isOperational = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CourtsCompanion(
                id: id,
                sessionId: sessionId,
                number: number,
                isOperational: isOperational,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required int number,
                Value<bool> isOperational = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CourtsCompanion.insert(
                id: id,
                sessionId: sessionId,
                number: number,
                isOperational: isOperational,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CourtsTable, CourtRow>(table),
                  $$CourtsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable: $$CourtsTableReferences
                                    ._sessionIdTable(db),
                                referencedColumn: $$CourtsTableReferences
                                    ._sessionIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CourtsTableProcessedTableManager =
    ProcessedTableManager<
      _$CourtQueueDatabase,
      $CourtsTable,
      CourtRow,
      $$CourtsTableFilterComposer,
      $$CourtsTableOrderingComposer,
      $$CourtsTableAnnotationComposer,
      $$CourtsTableCreateCompanionBuilder,
      $$CourtsTableUpdateCompanionBuilder,
      (CourtRow, $$CourtsTableReferences),
      CourtRow,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$MatchesTableCreateCompanionBuilder =
    MatchesCompanion Function({
      required String id,
      required String sessionId,
      Value<String?> courtId,
      required MatchStatus status,
      required MatchOrigin origin,
      Value<int> queuePosition,
      required int expectedDurationSec,
      Value<int?> actualStartAt,
      Value<int?> actualEndAt,
      Value<int?> pausedAt,
      Value<int> pausedTotalMs,
      Value<int?> playedDurationMs,
      Value<int> rowid,
    });
typedef $$MatchesTableUpdateCompanionBuilder =
    MatchesCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<String?> courtId,
      Value<MatchStatus> status,
      Value<MatchOrigin> origin,
      Value<int> queuePosition,
      Value<int> expectedDurationSec,
      Value<int?> actualStartAt,
      Value<int?> actualEndAt,
      Value<int?> pausedAt,
      Value<int> pausedTotalMs,
      Value<int?> playedDurationMs,
      Value<int> rowid,
    });

final class $$MatchesTableReferences
    extends BaseReferences<_$CourtQueueDatabase, $MatchesTable, MatchRow> {
  $$MatchesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SessionsTable _sessionIdTable(_$CourtQueueDatabase db) =>
      db.sessions.createAlias('matches__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SessionEventsTable, List<SessionEvent>>
  _sessionEventsRefsTable(_$CourtQueueDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sessionEvents,
        aliasName: 'matches__id__session_events__match_id',
      );

  $$SessionEventsTableProcessedTableManager get sessionEventsRefs {
    final manager = $$SessionEventsTableTableManager(
      $_db,
      $_db.sessionEvents,
    ).filter((f) => f.matchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MatchPlayersTable, List<MatchPlayer>>
  _matchPlayersRefsTable(_$CourtQueueDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.matchPlayers,
        aliasName: 'matches__id__match_players__match_id',
      );

  $$MatchPlayersTableProcessedTableManager get matchPlayersRefs {
    final manager = $$MatchPlayersTableTableManager(
      $_db,
      $_db.matchPlayers,
    ).filter((f) => f.matchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_matchPlayersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PlayerGameHistoryTable,
    List<PlayerGameHistoryData>
  >
  _playerGameHistoryRefsTable(_$CourtQueueDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.playerGameHistory,
        aliasName: 'matches__id__player_game_history__match_id',
      );

  $$PlayerGameHistoryTableProcessedTableManager get playerGameHistoryRefs {
    final manager = $$PlayerGameHistoryTableTableManager(
      $_db,
      $_db.playerGameHistory,
    ).filter((f) => f.matchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _playerGameHistoryRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MatchesTableFilterComposer
    extends Composer<_$CourtQueueDatabase, $MatchesTable> {
  $$MatchesTableFilterComposer({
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

  ColumnFilters<String> get courtId => $composableBuilder(
    column: $table.courtId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MatchStatus, MatchStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<MatchOrigin, MatchOrigin, String> get origin =>
      $composableBuilder(
        column: $table.origin,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get queuePosition => $composableBuilder(
    column: $table.queuePosition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedDurationSec => $composableBuilder(
    column: $table.expectedDurationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualStartAt => $composableBuilder(
    column: $table.actualStartAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualEndAt => $composableBuilder(
    column: $table.actualEndAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pausedTotalMs => $composableBuilder(
    column: $table.pausedTotalMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get playedDurationMs => $composableBuilder(
    column: $table.playedDurationMs,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> sessionEventsRefs(
    Expression<bool> Function($$SessionEventsTableFilterComposer f) f,
  ) {
    final $$SessionEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionEvents,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionEventsTableFilterComposer(
            $db: $db,
            $table: $db.sessionEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> matchPlayersRefs(
    Expression<bool> Function($$MatchPlayersTableFilterComposer f) f,
  ) {
    final $$MatchPlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchPlayers,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPlayersTableFilterComposer(
            $db: $db,
            $table: $db.matchPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> playerGameHistoryRefs(
    Expression<bool> Function($$PlayerGameHistoryTableFilterComposer f) f,
  ) {
    final $$PlayerGameHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playerGameHistory,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerGameHistoryTableFilterComposer(
            $db: $db,
            $table: $db.playerGameHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MatchesTableOrderingComposer
    extends Composer<_$CourtQueueDatabase, $MatchesTable> {
  $$MatchesTableOrderingComposer({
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

  ColumnOrderings<String> get courtId => $composableBuilder(
    column: $table.courtId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get queuePosition => $composableBuilder(
    column: $table.queuePosition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedDurationSec => $composableBuilder(
    column: $table.expectedDurationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualStartAt => $composableBuilder(
    column: $table.actualStartAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualEndAt => $composableBuilder(
    column: $table.actualEndAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pausedTotalMs => $composableBuilder(
    column: $table.pausedTotalMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playedDurationMs => $composableBuilder(
    column: $table.playedDurationMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchesTableAnnotationComposer
    extends Composer<_$CourtQueueDatabase, $MatchesTable> {
  $$MatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get courtId =>
      $composableBuilder(column: $table.courtId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MatchStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MatchOrigin, String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<int> get queuePosition => $composableBuilder(
    column: $table.queuePosition,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedDurationSec => $composableBuilder(
    column: $table.expectedDurationSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualStartAt => $composableBuilder(
    column: $table.actualStartAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualEndAt => $composableBuilder(
    column: $table.actualEndAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pausedAt =>
      $composableBuilder(column: $table.pausedAt, builder: (column) => column);

  GeneratedColumn<int> get pausedTotalMs => $composableBuilder(
    column: $table.pausedTotalMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get playedDurationMs => $composableBuilder(
    column: $table.playedDurationMs,
    builder: (column) => column,
  );

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> sessionEventsRefs<T extends Object>(
    Expression<T> Function($$SessionEventsTableAnnotationComposer a) f,
  ) {
    final $$SessionEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionEvents,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> matchPlayersRefs<T extends Object>(
    Expression<T> Function($$MatchPlayersTableAnnotationComposer a) f,
  ) {
    final $$MatchPlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchPlayers,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.matchPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> playerGameHistoryRefs<T extends Object>(
    Expression<T> Function($$PlayerGameHistoryTableAnnotationComposer a) f,
  ) {
    final $$PlayerGameHistoryTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.playerGameHistory,
          getReferencedColumn: (t) => t.matchId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlayerGameHistoryTableAnnotationComposer(
                $db: $db,
                $table: $db.playerGameHistory,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MatchesTableTableManager
    extends
        RootTableManager<
          _$CourtQueueDatabase,
          $MatchesTable,
          MatchRow,
          $$MatchesTableFilterComposer,
          $$MatchesTableOrderingComposer,
          $$MatchesTableAnnotationComposer,
          $$MatchesTableCreateCompanionBuilder,
          $$MatchesTableUpdateCompanionBuilder,
          (MatchRow, $$MatchesTableReferences),
          MatchRow,
          PrefetchHooks Function({
            bool sessionId,
            bool sessionEventsRefs,
            bool matchPlayersRefs,
            bool playerGameHistoryRefs,
          })
        > {
  $$MatchesTableTableManager(_$CourtQueueDatabase db, $MatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String?> courtId = const Value.absent(),
                Value<MatchStatus> status = const Value.absent(),
                Value<MatchOrigin> origin = const Value.absent(),
                Value<int> queuePosition = const Value.absent(),
                Value<int> expectedDurationSec = const Value.absent(),
                Value<int?> actualStartAt = const Value.absent(),
                Value<int?> actualEndAt = const Value.absent(),
                Value<int?> pausedAt = const Value.absent(),
                Value<int> pausedTotalMs = const Value.absent(),
                Value<int?> playedDurationMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchesCompanion(
                id: id,
                sessionId: sessionId,
                courtId: courtId,
                status: status,
                origin: origin,
                queuePosition: queuePosition,
                expectedDurationSec: expectedDurationSec,
                actualStartAt: actualStartAt,
                actualEndAt: actualEndAt,
                pausedAt: pausedAt,
                pausedTotalMs: pausedTotalMs,
                playedDurationMs: playedDurationMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                Value<String?> courtId = const Value.absent(),
                required MatchStatus status,
                required MatchOrigin origin,
                Value<int> queuePosition = const Value.absent(),
                required int expectedDurationSec,
                Value<int?> actualStartAt = const Value.absent(),
                Value<int?> actualEndAt = const Value.absent(),
                Value<int?> pausedAt = const Value.absent(),
                Value<int> pausedTotalMs = const Value.absent(),
                Value<int?> playedDurationMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchesCompanion.insert(
                id: id,
                sessionId: sessionId,
                courtId: courtId,
                status: status,
                origin: origin,
                queuePosition: queuePosition,
                expectedDurationSec: expectedDurationSec,
                actualStartAt: actualStartAt,
                actualEndAt: actualEndAt,
                pausedAt: pausedAt,
                pausedTotalMs: pausedTotalMs,
                playedDurationMs: playedDurationMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatchesTable, MatchRow>(table),
                  $$MatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sessionId = false,
                sessionEventsRefs = false,
                matchPlayersRefs = false,
                playerGameHistoryRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sessionEventsRefs) db.sessionEvents,
                    if (matchPlayersRefs) db.matchPlayers,
                    if (playerGameHistoryRefs) db.playerGameHistory,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (sessionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.sessionId,
                                    referencedTable: $$MatchesTableReferences
                                        ._sessionIdTable(db),
                                    referencedColumn: $$MatchesTableReferences
                                        ._sessionIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sessionEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          MatchRow,
                          $MatchesTable,
                          SessionEvent,
                          $SessionEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MatchesTableReferences
                              ._sessionEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'match_id',
                          typedResults: items,
                        ),
                      if (matchPlayersRefs)
                        await $_getPrefetchedDataByColumns<
                          MatchRow,
                          $MatchesTable,
                          MatchPlayer,
                          $MatchPlayersTable
                        >(
                          currentTable: table,
                          referencedTable: $$MatchesTableReferences
                              ._matchPlayersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).matchPlayersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'match_id',
                          typedResults: items,
                        ),
                      if (playerGameHistoryRefs)
                        await $_getPrefetchedDataByColumns<
                          MatchRow,
                          $MatchesTable,
                          PlayerGameHistoryData,
                          $PlayerGameHistoryTable
                        >(
                          currentTable: table,
                          referencedTable: $$MatchesTableReferences
                              ._playerGameHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).playerGameHistoryRefs,
                          currentColumn: 'id',
                          referencedColumn: 'match_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$CourtQueueDatabase,
      $MatchesTable,
      MatchRow,
      $$MatchesTableFilterComposer,
      $$MatchesTableOrderingComposer,
      $$MatchesTableAnnotationComposer,
      $$MatchesTableCreateCompanionBuilder,
      $$MatchesTableUpdateCompanionBuilder,
      (MatchRow, $$MatchesTableReferences),
      MatchRow,
      PrefetchHooks Function({
        bool sessionId,
        bool sessionEventsRefs,
        bool matchPlayersRefs,
        bool playerGameHistoryRefs,
      })
    >;
typedef $$SessionEventsTableCreateCompanionBuilder =
    SessionEventsCompanion Function({
      required String cmdId,
      required String sessionId,
      required SessionCommandKind kind,
      required int occurredAt,
      Value<String?> matchId,
      Value<int> rowid,
    });
typedef $$SessionEventsTableUpdateCompanionBuilder =
    SessionEventsCompanion Function({
      Value<String> cmdId,
      Value<String> sessionId,
      Value<SessionCommandKind> kind,
      Value<int> occurredAt,
      Value<String?> matchId,
      Value<int> rowid,
    });

final class $$SessionEventsTableReferences
    extends
        BaseReferences<
          _$CourtQueueDatabase,
          $SessionEventsTable,
          SessionEvent
        > {
  $$SessionEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionsTable _sessionIdTable(_$CourtQueueDatabase db) =>
      db.sessions.createAlias('session_events__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MatchesTable _matchIdTable(_$CourtQueueDatabase db) =>
      db.matches.createAlias('session_events__match_id__matches__id');

  $$MatchesTableProcessedTableManager? get matchId {
    final $_column = $_itemColumn<String>('match_id');
    if ($_column == null) return null;
    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionEventsTableFilterComposer
    extends Composer<_$CourtQueueDatabase, $SessionEventsTable> {
  $$SessionEventsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<SessionCommandKind, SessionCommandKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MatchesTableFilterComposer get matchId {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionEventsTableOrderingComposer
    extends Composer<_$CourtQueueDatabase, $SessionEventsTable> {
  $$SessionEventsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MatchesTableOrderingComposer get matchId {
    final $$MatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableOrderingComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionEventsTableAnnotationComposer
    extends Composer<_$CourtQueueDatabase, $SessionEventsTable> {
  $$SessionEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cmdId =>
      $composableBuilder(column: $table.cmdId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SessionCommandKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MatchesTableAnnotationComposer get matchId {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionEventsTableTableManager
    extends
        RootTableManager<
          _$CourtQueueDatabase,
          $SessionEventsTable,
          SessionEvent,
          $$SessionEventsTableFilterComposer,
          $$SessionEventsTableOrderingComposer,
          $$SessionEventsTableAnnotationComposer,
          $$SessionEventsTableCreateCompanionBuilder,
          $$SessionEventsTableUpdateCompanionBuilder,
          (SessionEvent, $$SessionEventsTableReferences),
          SessionEvent,
          PrefetchHooks Function({bool sessionId, bool matchId})
        > {
  $$SessionEventsTableTableManager(
    _$CourtQueueDatabase db,
    $SessionEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cmdId = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<SessionCommandKind> kind = const Value.absent(),
                Value<int> occurredAt = const Value.absent(),
                Value<String?> matchId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionEventsCompanion(
                cmdId: cmdId,
                sessionId: sessionId,
                kind: kind,
                occurredAt: occurredAt,
                matchId: matchId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cmdId,
                required String sessionId,
                required SessionCommandKind kind,
                required int occurredAt,
                Value<String?> matchId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionEventsCompanion.insert(
                cmdId: cmdId,
                sessionId: sessionId,
                kind: kind,
                occurredAt: occurredAt,
                matchId: matchId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionEventsTable, SessionEvent>(table),
                  $$SessionEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false, matchId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable: $$SessionEventsTableReferences
                                    ._sessionIdTable(db),
                                referencedColumn: $$SessionEventsTableReferences
                                    ._sessionIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (matchId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.matchId,
                                referencedTable: $$SessionEventsTableReferences
                                    ._matchIdTable(db),
                                referencedColumn: $$SessionEventsTableReferences
                                    ._matchIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessionEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$CourtQueueDatabase,
      $SessionEventsTable,
      SessionEvent,
      $$SessionEventsTableFilterComposer,
      $$SessionEventsTableOrderingComposer,
      $$SessionEventsTableAnnotationComposer,
      $$SessionEventsTableCreateCompanionBuilder,
      $$SessionEventsTableUpdateCompanionBuilder,
      (SessionEvent, $$SessionEventsTableReferences),
      SessionEvent,
      PrefetchHooks Function({bool sessionId, bool matchId})
    >;
typedef $$MatchPlayersTableCreateCompanionBuilder =
    MatchPlayersCompanion Function({
      required String matchId,
      required String playerSessionId,
      required MatchTeam team,
      Value<bool> isLocked,
      Value<int> rowid,
    });
typedef $$MatchPlayersTableUpdateCompanionBuilder =
    MatchPlayersCompanion Function({
      Value<String> matchId,
      Value<String> playerSessionId,
      Value<MatchTeam> team,
      Value<bool> isLocked,
      Value<int> rowid,
    });

final class $$MatchPlayersTableReferences
    extends
        BaseReferences<_$CourtQueueDatabase, $MatchPlayersTable, MatchPlayer> {
  $$MatchPlayersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MatchesTable _matchIdTable(_$CourtQueueDatabase db) =>
      db.matches.createAlias('match_players__match_id__matches__id');

  $$MatchesTableProcessedTableManager get matchId {
    final $_column = $_itemColumn<String>('match_id')!;

    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlayerSessionsTable _playerSessionIdTable(_$CourtQueueDatabase db) =>
      db.playerSessions.createAlias(
        'match_players__player_session_id__player_sessions__id',
      );

  $$PlayerSessionsTableProcessedTableManager get playerSessionId {
    final $_column = $_itemColumn<String>('player_session_id')!;

    final manager = $$PlayerSessionsTableTableManager(
      $_db,
      $_db.playerSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerSessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MatchPlayersTableFilterComposer
    extends Composer<_$CourtQueueDatabase, $MatchPlayersTable> {
  $$MatchPlayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<MatchTeam, MatchTeam, String> get team =>
      $composableBuilder(
        column: $table.team,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get isLocked => $composableBuilder(
    column: $table.isLocked,
    builder: (column) => ColumnFilters(column),
  );

  $$MatchesTableFilterComposer get matchId {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayerSessionsTableFilterComposer get playerSessionId {
    final $$PlayerSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerSessionId,
      referencedTable: $db.playerSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerSessionsTableFilterComposer(
            $db: $db,
            $table: $db.playerSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchPlayersTableOrderingComposer
    extends Composer<_$CourtQueueDatabase, $MatchPlayersTable> {
  $$MatchPlayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get team => $composableBuilder(
    column: $table.team,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLocked => $composableBuilder(
    column: $table.isLocked,
    builder: (column) => ColumnOrderings(column),
  );

  $$MatchesTableOrderingComposer get matchId {
    final $$MatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableOrderingComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayerSessionsTableOrderingComposer get playerSessionId {
    final $$PlayerSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerSessionId,
      referencedTable: $db.playerSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.playerSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchPlayersTableAnnotationComposer
    extends Composer<_$CourtQueueDatabase, $MatchPlayersTable> {
  $$MatchPlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<MatchTeam, String> get team =>
      $composableBuilder(column: $table.team, builder: (column) => column);

  GeneratedColumn<bool> get isLocked =>
      $composableBuilder(column: $table.isLocked, builder: (column) => column);

  $$MatchesTableAnnotationComposer get matchId {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayerSessionsTableAnnotationComposer get playerSessionId {
    final $$PlayerSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerSessionId,
      referencedTable: $db.playerSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.playerSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchPlayersTableTableManager
    extends
        RootTableManager<
          _$CourtQueueDatabase,
          $MatchPlayersTable,
          MatchPlayer,
          $$MatchPlayersTableFilterComposer,
          $$MatchPlayersTableOrderingComposer,
          $$MatchPlayersTableAnnotationComposer,
          $$MatchPlayersTableCreateCompanionBuilder,
          $$MatchPlayersTableUpdateCompanionBuilder,
          (MatchPlayer, $$MatchPlayersTableReferences),
          MatchPlayer,
          PrefetchHooks Function({bool matchId, bool playerSessionId})
        > {
  $$MatchPlayersTableTableManager(
    _$CourtQueueDatabase db,
    $MatchPlayersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchPlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchPlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchPlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> matchId = const Value.absent(),
                Value<String> playerSessionId = const Value.absent(),
                Value<MatchTeam> team = const Value.absent(),
                Value<bool> isLocked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchPlayersCompanion(
                matchId: matchId,
                playerSessionId: playerSessionId,
                team: team,
                isLocked: isLocked,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String matchId,
                required String playerSessionId,
                required MatchTeam team,
                Value<bool> isLocked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchPlayersCompanion.insert(
                matchId: matchId,
                playerSessionId: playerSessionId,
                team: team,
                isLocked: isLocked,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatchPlayersTable, MatchPlayer>(table),
                  $$MatchPlayersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({matchId = false, playerSessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (matchId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.matchId,
                                referencedTable: $$MatchPlayersTableReferences
                                    ._matchIdTable(db),
                                referencedColumn: $$MatchPlayersTableReferences
                                    ._matchIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (playerSessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.playerSessionId,
                                referencedTable: $$MatchPlayersTableReferences
                                    ._playerSessionIdTable(db),
                                referencedColumn: $$MatchPlayersTableReferences
                                    ._playerSessionIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MatchPlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$CourtQueueDatabase,
      $MatchPlayersTable,
      MatchPlayer,
      $$MatchPlayersTableFilterComposer,
      $$MatchPlayersTableOrderingComposer,
      $$MatchPlayersTableAnnotationComposer,
      $$MatchPlayersTableCreateCompanionBuilder,
      $$MatchPlayersTableUpdateCompanionBuilder,
      (MatchPlayer, $$MatchPlayersTableReferences),
      MatchPlayer,
      PrefetchHooks Function({bool matchId, bool playerSessionId})
    >;
typedef $$PlayerGameHistoryTableCreateCompanionBuilder =
    PlayerGameHistoryCompanion Function({
      required String matchId,
      required String playerSessionId,
      required MatchTeam team,
      Value<int> rowid,
    });
typedef $$PlayerGameHistoryTableUpdateCompanionBuilder =
    PlayerGameHistoryCompanion Function({
      Value<String> matchId,
      Value<String> playerSessionId,
      Value<MatchTeam> team,
      Value<int> rowid,
    });

final class $$PlayerGameHistoryTableReferences
    extends
        BaseReferences<
          _$CourtQueueDatabase,
          $PlayerGameHistoryTable,
          PlayerGameHistoryData
        > {
  $$PlayerGameHistoryTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MatchesTable _matchIdTable(_$CourtQueueDatabase db) =>
      db.matches.createAlias('player_game_history__match_id__matches__id');

  $$MatchesTableProcessedTableManager get matchId {
    final $_column = $_itemColumn<String>('match_id')!;

    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlayerSessionsTable _playerSessionIdTable(_$CourtQueueDatabase db) =>
      db.playerSessions.createAlias(
        'player_game_history__player_session_id__player_sessions__id',
      );

  $$PlayerSessionsTableProcessedTableManager get playerSessionId {
    final $_column = $_itemColumn<String>('player_session_id')!;

    final manager = $$PlayerSessionsTableTableManager(
      $_db,
      $_db.playerSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerSessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlayerGameHistoryTableFilterComposer
    extends Composer<_$CourtQueueDatabase, $PlayerGameHistoryTable> {
  $$PlayerGameHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<MatchTeam, MatchTeam, String> get team =>
      $composableBuilder(
        column: $table.team,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$MatchesTableFilterComposer get matchId {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayerSessionsTableFilterComposer get playerSessionId {
    final $$PlayerSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerSessionId,
      referencedTable: $db.playerSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerSessionsTableFilterComposer(
            $db: $db,
            $table: $db.playerSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayerGameHistoryTableOrderingComposer
    extends Composer<_$CourtQueueDatabase, $PlayerGameHistoryTable> {
  $$PlayerGameHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get team => $composableBuilder(
    column: $table.team,
    builder: (column) => ColumnOrderings(column),
  );

  $$MatchesTableOrderingComposer get matchId {
    final $$MatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableOrderingComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayerSessionsTableOrderingComposer get playerSessionId {
    final $$PlayerSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerSessionId,
      referencedTable: $db.playerSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.playerSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayerGameHistoryTableAnnotationComposer
    extends Composer<_$CourtQueueDatabase, $PlayerGameHistoryTable> {
  $$PlayerGameHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<MatchTeam, String> get team =>
      $composableBuilder(column: $table.team, builder: (column) => column);

  $$MatchesTableAnnotationComposer get matchId {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayerSessionsTableAnnotationComposer get playerSessionId {
    final $$PlayerSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerSessionId,
      referencedTable: $db.playerSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.playerSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayerGameHistoryTableTableManager
    extends
        RootTableManager<
          _$CourtQueueDatabase,
          $PlayerGameHistoryTable,
          PlayerGameHistoryData,
          $$PlayerGameHistoryTableFilterComposer,
          $$PlayerGameHistoryTableOrderingComposer,
          $$PlayerGameHistoryTableAnnotationComposer,
          $$PlayerGameHistoryTableCreateCompanionBuilder,
          $$PlayerGameHistoryTableUpdateCompanionBuilder,
          (PlayerGameHistoryData, $$PlayerGameHistoryTableReferences),
          PlayerGameHistoryData,
          PrefetchHooks Function({bool matchId, bool playerSessionId})
        > {
  $$PlayerGameHistoryTableTableManager(
    _$CourtQueueDatabase db,
    $PlayerGameHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayerGameHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayerGameHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayerGameHistoryTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> matchId = const Value.absent(),
                Value<String> playerSessionId = const Value.absent(),
                Value<MatchTeam> team = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlayerGameHistoryCompanion(
                matchId: matchId,
                playerSessionId: playerSessionId,
                team: team,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String matchId,
                required String playerSessionId,
                required MatchTeam team,
                Value<int> rowid = const Value.absent(),
              }) => PlayerGameHistoryCompanion.insert(
                matchId: matchId,
                playerSessionId: playerSessionId,
                team: team,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayerGameHistoryTable, PlayerGameHistoryData>(
                    table,
                  ),
                  $$PlayerGameHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({matchId = false, playerSessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (matchId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.matchId,
                                referencedTable:
                                    $$PlayerGameHistoryTableReferences
                                        ._matchIdTable(db),
                                referencedColumn:
                                    $$PlayerGameHistoryTableReferences
                                        ._matchIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (playerSessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.playerSessionId,
                                referencedTable:
                                    $$PlayerGameHistoryTableReferences
                                        ._playerSessionIdTable(db),
                                referencedColumn:
                                    $$PlayerGameHistoryTableReferences
                                        ._playerSessionIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PlayerGameHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$CourtQueueDatabase,
      $PlayerGameHistoryTable,
      PlayerGameHistoryData,
      $$PlayerGameHistoryTableFilterComposer,
      $$PlayerGameHistoryTableOrderingComposer,
      $$PlayerGameHistoryTableAnnotationComposer,
      $$PlayerGameHistoryTableCreateCompanionBuilder,
      $$PlayerGameHistoryTableUpdateCompanionBuilder,
      (PlayerGameHistoryData, $$PlayerGameHistoryTableReferences),
      PlayerGameHistoryData,
      PrefetchHooks Function({bool matchId, bool playerSessionId})
    >;
typedef $$SchedulingConfigsTableCreateCompanionBuilder =
    SchedulingConfigsCompanion Function({
      required String sessionId,
      required String configJson,
      Value<int> compatibilityRevision,
      Value<int> rowid,
    });
typedef $$SchedulingConfigsTableUpdateCompanionBuilder =
    SchedulingConfigsCompanion Function({
      Value<String> sessionId,
      Value<String> configJson,
      Value<int> compatibilityRevision,
      Value<int> rowid,
    });

final class $$SchedulingConfigsTableReferences
    extends
        BaseReferences<
          _$CourtQueueDatabase,
          $SchedulingConfigsTable,
          SchedulingConfigRow
        > {
  $$SchedulingConfigsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionsTable _sessionIdTable(_$CourtQueueDatabase db) =>
      db.sessions.createAlias('scheduling_config__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SchedulingConfigsTableFilterComposer
    extends Composer<_$CourtQueueDatabase, $SchedulingConfigsTable> {
  $$SchedulingConfigsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get compatibilityRevision => $composableBuilder(
    column: $table.compatibilityRevision,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SchedulingConfigsTableOrderingComposer
    extends Composer<_$CourtQueueDatabase, $SchedulingConfigsTable> {
  $$SchedulingConfigsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get compatibilityRevision => $composableBuilder(
    column: $table.compatibilityRevision,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SchedulingConfigsTableAnnotationComposer
    extends Composer<_$CourtQueueDatabase, $SchedulingConfigsTable> {
  $$SchedulingConfigsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get compatibilityRevision => $composableBuilder(
    column: $table.compatibilityRevision,
    builder: (column) => column,
  );

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SchedulingConfigsTableTableManager
    extends
        RootTableManager<
          _$CourtQueueDatabase,
          $SchedulingConfigsTable,
          SchedulingConfigRow,
          $$SchedulingConfigsTableFilterComposer,
          $$SchedulingConfigsTableOrderingComposer,
          $$SchedulingConfigsTableAnnotationComposer,
          $$SchedulingConfigsTableCreateCompanionBuilder,
          $$SchedulingConfigsTableUpdateCompanionBuilder,
          (SchedulingConfigRow, $$SchedulingConfigsTableReferences),
          SchedulingConfigRow,
          PrefetchHooks Function({bool sessionId})
        > {
  $$SchedulingConfigsTableTableManager(
    _$CourtQueueDatabase db,
    $SchedulingConfigsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SchedulingConfigsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SchedulingConfigsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SchedulingConfigsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<String> configJson = const Value.absent(),
                Value<int> compatibilityRevision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SchedulingConfigsCompanion(
                sessionId: sessionId,
                configJson: configJson,
                compatibilityRevision: compatibilityRevision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required String configJson,
                Value<int> compatibilityRevision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SchedulingConfigsCompanion.insert(
                sessionId: sessionId,
                configJson: configJson,
                compatibilityRevision: compatibilityRevision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SchedulingConfigsTable, SchedulingConfigRow>(
                    table,
                  ),
                  $$SchedulingConfigsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable:
                                    $$SchedulingConfigsTableReferences
                                        ._sessionIdTable(db),
                                referencedColumn:
                                    $$SchedulingConfigsTableReferences
                                        ._sessionIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SchedulingConfigsTableProcessedTableManager =
    ProcessedTableManager<
      _$CourtQueueDatabase,
      $SchedulingConfigsTable,
      SchedulingConfigRow,
      $$SchedulingConfigsTableFilterComposer,
      $$SchedulingConfigsTableOrderingComposer,
      $$SchedulingConfigsTableAnnotationComposer,
      $$SchedulingConfigsTableCreateCompanionBuilder,
      $$SchedulingConfigsTableUpdateCompanionBuilder,
      (SchedulingConfigRow, $$SchedulingConfigsTableReferences),
      SchedulingConfigRow,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$SessionExpensesTableCreateCompanionBuilder =
    SessionExpensesCompanion Function({
      required String sessionId,
      Value<int?> combinedRentalCentavos,
      required int shuttleUnitPriceCentavos,
      required int shuttleQuantity,
      Value<int> rowid,
    });
typedef $$SessionExpensesTableUpdateCompanionBuilder =
    SessionExpensesCompanion Function({
      Value<String> sessionId,
      Value<int?> combinedRentalCentavos,
      Value<int> shuttleUnitPriceCentavos,
      Value<int> shuttleQuantity,
      Value<int> rowid,
    });

final class $$SessionExpensesTableReferences
    extends
        BaseReferences<
          _$CourtQueueDatabase,
          $SessionExpensesTable,
          SessionExpense
        > {
  $$SessionExpensesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionsTable _sessionIdTable(_$CourtQueueDatabase db) =>
      db.sessions.createAlias('session_expenses__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionExpensesTableFilterComposer
    extends Composer<_$CourtQueueDatabase, $SessionExpensesTable> {
  $$SessionExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get combinedRentalCentavos => $composableBuilder(
    column: $table.combinedRentalCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shuttleUnitPriceCentavos => $composableBuilder(
    column: $table.shuttleUnitPriceCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shuttleQuantity => $composableBuilder(
    column: $table.shuttleQuantity,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionExpensesTableOrderingComposer
    extends Composer<_$CourtQueueDatabase, $SessionExpensesTable> {
  $$SessionExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get combinedRentalCentavos => $composableBuilder(
    column: $table.combinedRentalCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shuttleUnitPriceCentavos => $composableBuilder(
    column: $table.shuttleUnitPriceCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shuttleQuantity => $composableBuilder(
    column: $table.shuttleQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionExpensesTableAnnotationComposer
    extends Composer<_$CourtQueueDatabase, $SessionExpensesTable> {
  $$SessionExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get combinedRentalCentavos => $composableBuilder(
    column: $table.combinedRentalCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get shuttleUnitPriceCentavos => $composableBuilder(
    column: $table.shuttleUnitPriceCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get shuttleQuantity => $composableBuilder(
    column: $table.shuttleQuantity,
    builder: (column) => column,
  );

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionExpensesTableTableManager
    extends
        RootTableManager<
          _$CourtQueueDatabase,
          $SessionExpensesTable,
          SessionExpense,
          $$SessionExpensesTableFilterComposer,
          $$SessionExpensesTableOrderingComposer,
          $$SessionExpensesTableAnnotationComposer,
          $$SessionExpensesTableCreateCompanionBuilder,
          $$SessionExpensesTableUpdateCompanionBuilder,
          (SessionExpense, $$SessionExpensesTableReferences),
          SessionExpense,
          PrefetchHooks Function({bool sessionId})
        > {
  $$SessionExpensesTableTableManager(
    _$CourtQueueDatabase db,
    $SessionExpensesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<int?> combinedRentalCentavos = const Value.absent(),
                Value<int> shuttleUnitPriceCentavos = const Value.absent(),
                Value<int> shuttleQuantity = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionExpensesCompanion(
                sessionId: sessionId,
                combinedRentalCentavos: combinedRentalCentavos,
                shuttleUnitPriceCentavos: shuttleUnitPriceCentavos,
                shuttleQuantity: shuttleQuantity,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                Value<int?> combinedRentalCentavos = const Value.absent(),
                required int shuttleUnitPriceCentavos,
                required int shuttleQuantity,
                Value<int> rowid = const Value.absent(),
              }) => SessionExpensesCompanion.insert(
                sessionId: sessionId,
                combinedRentalCentavos: combinedRentalCentavos,
                shuttleUnitPriceCentavos: shuttleUnitPriceCentavos,
                shuttleQuantity: shuttleQuantity,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionExpensesTable, SessionExpense>(table),
                  $$SessionExpensesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable:
                                    $$SessionExpensesTableReferences
                                        ._sessionIdTable(db),
                                referencedColumn:
                                    $$SessionExpensesTableReferences
                                        ._sessionIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessionExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$CourtQueueDatabase,
      $SessionExpensesTable,
      SessionExpense,
      $$SessionExpensesTableFilterComposer,
      $$SessionExpensesTableOrderingComposer,
      $$SessionExpensesTableAnnotationComposer,
      $$SessionExpensesTableCreateCompanionBuilder,
      $$SessionExpensesTableUpdateCompanionBuilder,
      (SessionExpense, $$SessionExpensesTableReferences),
      SessionExpense,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$CourtExpensesTableCreateCompanionBuilder =
    CourtExpensesCompanion Function({
      required String sessionId,
      required String courtId,
      required int rentalCentavos,
      Value<int> rowid,
    });
typedef $$CourtExpensesTableUpdateCompanionBuilder =
    CourtExpensesCompanion Function({
      Value<String> sessionId,
      Value<String> courtId,
      Value<int> rentalCentavos,
      Value<int> rowid,
    });

class $$CourtExpensesTableFilterComposer
    extends Composer<_$CourtQueueDatabase, $CourtExpensesTable> {
  $$CourtExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get courtId => $composableBuilder(
    column: $table.courtId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rentalCentavos => $composableBuilder(
    column: $table.rentalCentavos,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CourtExpensesTableOrderingComposer
    extends Composer<_$CourtQueueDatabase, $CourtExpensesTable> {
  $$CourtExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get courtId => $composableBuilder(
    column: $table.courtId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rentalCentavos => $composableBuilder(
    column: $table.rentalCentavos,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CourtExpensesTableAnnotationComposer
    extends Composer<_$CourtQueueDatabase, $CourtExpensesTable> {
  $$CourtExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get courtId =>
      $composableBuilder(column: $table.courtId, builder: (column) => column);

  GeneratedColumn<int> get rentalCentavos => $composableBuilder(
    column: $table.rentalCentavos,
    builder: (column) => column,
  );
}

class $$CourtExpensesTableTableManager
    extends
        RootTableManager<
          _$CourtQueueDatabase,
          $CourtExpensesTable,
          CourtExpense,
          $$CourtExpensesTableFilterComposer,
          $$CourtExpensesTableOrderingComposer,
          $$CourtExpensesTableAnnotationComposer,
          $$CourtExpensesTableCreateCompanionBuilder,
          $$CourtExpensesTableUpdateCompanionBuilder,
          (
            CourtExpense,
            BaseReferences<
              _$CourtQueueDatabase,
              $CourtExpensesTable,
              CourtExpense
            >,
          ),
          CourtExpense,
          PrefetchHooks Function()
        > {
  $$CourtExpensesTableTableManager(
    _$CourtQueueDatabase db,
    $CourtExpensesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CourtExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CourtExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CourtExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<String> courtId = const Value.absent(),
                Value<int> rentalCentavos = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CourtExpensesCompanion(
                sessionId: sessionId,
                courtId: courtId,
                rentalCentavos: rentalCentavos,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required String courtId,
                required int rentalCentavos,
                Value<int> rowid = const Value.absent(),
              }) => CourtExpensesCompanion.insert(
                sessionId: sessionId,
                courtId: courtId,
                rentalCentavos: rentalCentavos,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CourtExpensesTable, CourtExpense>(table),
                  BaseReferences<
                    _$CourtQueueDatabase,
                    $CourtExpensesTable,
                    CourtExpense
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CourtExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$CourtQueueDatabase,
      $CourtExpensesTable,
      CourtExpense,
      $$CourtExpensesTableFilterComposer,
      $$CourtExpensesTableOrderingComposer,
      $$CourtExpensesTableAnnotationComposer,
      $$CourtExpensesTableCreateCompanionBuilder,
      $$CourtExpensesTableUpdateCompanionBuilder,
      (
        CourtExpense,
        BaseReferences<_$CourtQueueDatabase, $CourtExpensesTable, CourtExpense>,
      ),
      CourtExpense,
      PrefetchHooks Function()
    >;
typedef $$BillingMembersTableCreateCompanionBuilder =
    BillingMembersCompanion Function({
      required String playerSessionId,
      required EarlyLeaverPolicy policy,
      Value<int?> customCentavos,
      Value<int> rowid,
    });
typedef $$BillingMembersTableUpdateCompanionBuilder =
    BillingMembersCompanion Function({
      Value<String> playerSessionId,
      Value<EarlyLeaverPolicy> policy,
      Value<int?> customCentavos,
      Value<int> rowid,
    });

final class $$BillingMembersTableReferences
    extends
        BaseReferences<
          _$CourtQueueDatabase,
          $BillingMembersTable,
          BillingMember
        > {
  $$BillingMembersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlayerSessionsTable _playerSessionIdTable(_$CourtQueueDatabase db) =>
      db.playerSessions.createAlias(
        'billing_members__player_session_id__player_sessions__id',
      );

  $$PlayerSessionsTableProcessedTableManager get playerSessionId {
    final $_column = $_itemColumn<String>('player_session_id')!;

    final manager = $$PlayerSessionsTableTableManager(
      $_db,
      $_db.playerSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerSessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BillingMembersTableFilterComposer
    extends Composer<_$CourtQueueDatabase, $BillingMembersTable> {
  $$BillingMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<EarlyLeaverPolicy, EarlyLeaverPolicy, String>
  get policy => $composableBuilder(
    column: $table.policy,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get customCentavos => $composableBuilder(
    column: $table.customCentavos,
    builder: (column) => ColumnFilters(column),
  );

  $$PlayerSessionsTableFilterComposer get playerSessionId {
    final $$PlayerSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerSessionId,
      referencedTable: $db.playerSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerSessionsTableFilterComposer(
            $db: $db,
            $table: $db.playerSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillingMembersTableOrderingComposer
    extends Composer<_$CourtQueueDatabase, $BillingMembersTable> {
  $$BillingMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get policy => $composableBuilder(
    column: $table.policy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get customCentavos => $composableBuilder(
    column: $table.customCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlayerSessionsTableOrderingComposer get playerSessionId {
    final $$PlayerSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerSessionId,
      referencedTable: $db.playerSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.playerSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillingMembersTableAnnotationComposer
    extends Composer<_$CourtQueueDatabase, $BillingMembersTable> {
  $$BillingMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<EarlyLeaverPolicy, String> get policy =>
      $composableBuilder(column: $table.policy, builder: (column) => column);

  GeneratedColumn<int> get customCentavos => $composableBuilder(
    column: $table.customCentavos,
    builder: (column) => column,
  );

  $$PlayerSessionsTableAnnotationComposer get playerSessionId {
    final $$PlayerSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerSessionId,
      referencedTable: $db.playerSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.playerSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillingMembersTableTableManager
    extends
        RootTableManager<
          _$CourtQueueDatabase,
          $BillingMembersTable,
          BillingMember,
          $$BillingMembersTableFilterComposer,
          $$BillingMembersTableOrderingComposer,
          $$BillingMembersTableAnnotationComposer,
          $$BillingMembersTableCreateCompanionBuilder,
          $$BillingMembersTableUpdateCompanionBuilder,
          (BillingMember, $$BillingMembersTableReferences),
          BillingMember,
          PrefetchHooks Function({bool playerSessionId})
        > {
  $$BillingMembersTableTableManager(
    _$CourtQueueDatabase db,
    $BillingMembersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillingMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillingMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillingMembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> playerSessionId = const Value.absent(),
                Value<EarlyLeaverPolicy> policy = const Value.absent(),
                Value<int?> customCentavos = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BillingMembersCompanion(
                playerSessionId: playerSessionId,
                policy: policy,
                customCentavos: customCentavos,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String playerSessionId,
                required EarlyLeaverPolicy policy,
                Value<int?> customCentavos = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BillingMembersCompanion.insert(
                playerSessionId: playerSessionId,
                policy: policy,
                customCentavos: customCentavos,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillingMembersTable, BillingMember>(table),
                  $$BillingMembersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playerSessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (playerSessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.playerSessionId,
                                referencedTable: $$BillingMembersTableReferences
                                    ._playerSessionIdTable(db),
                                referencedColumn:
                                    $$BillingMembersTableReferences
                                        ._playerSessionIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BillingMembersTableProcessedTableManager =
    ProcessedTableManager<
      _$CourtQueueDatabase,
      $BillingMembersTable,
      BillingMember,
      $$BillingMembersTableFilterComposer,
      $$BillingMembersTableOrderingComposer,
      $$BillingMembersTableAnnotationComposer,
      $$BillingMembersTableCreateCompanionBuilder,
      $$BillingMembersTableUpdateCompanionBuilder,
      (BillingMember, $$BillingMembersTableReferences),
      BillingMember,
      PrefetchHooks Function({bool playerSessionId})
    >;

class $CourtQueueDatabaseManager {
  final _$CourtQueueDatabase _db;
  $CourtQueueDatabaseManager(this._db);
  $$AppliedCommandsTableTableManager get appliedCommands =>
      $$AppliedCommandsTableTableManager(_db, _db.appliedCommands);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$BillingSnapshotsTableTableManager get billingSnapshots =>
      $$BillingSnapshotsTableTableManager(_db, _db.billingSnapshots);
  $$PaymentTransactionsTableTableManager get paymentTransactions =>
      $$PaymentTransactionsTableTableManager(_db, _db.paymentTransactions);
  $$PlayersTableTableManager get players =>
      $$PlayersTableTableManager(_db, _db.players);
  $$PlayerProfileCommandsTableTableManager get playerProfileCommands =>
      $$PlayerProfileCommandsTableTableManager(_db, _db.playerProfileCommands);
  $$PlayerSessionsTableTableManager get playerSessions =>
      $$PlayerSessionsTableTableManager(_db, _db.playerSessions);
  $$CourtsTableTableManager get courts =>
      $$CourtsTableTableManager(_db, _db.courts);
  $$MatchesTableTableManager get matches =>
      $$MatchesTableTableManager(_db, _db.matches);
  $$SessionEventsTableTableManager get sessionEvents =>
      $$SessionEventsTableTableManager(_db, _db.sessionEvents);
  $$MatchPlayersTableTableManager get matchPlayers =>
      $$MatchPlayersTableTableManager(_db, _db.matchPlayers);
  $$PlayerGameHistoryTableTableManager get playerGameHistory =>
      $$PlayerGameHistoryTableTableManager(_db, _db.playerGameHistory);
  $$SchedulingConfigsTableTableManager get schedulingConfigs =>
      $$SchedulingConfigsTableTableManager(_db, _db.schedulingConfigs);
  $$SessionExpensesTableTableManager get sessionExpenses =>
      $$SessionExpensesTableTableManager(_db, _db.sessionExpenses);
  $$CourtExpensesTableTableManager get courtExpenses =>
      $$CourtExpensesTableTableManager(_db, _db.courtExpenses);
  $$BillingMembersTableTableManager get billingMembers =>
      $$BillingMembersTableTableManager(_db, _db.billingMembers);
}
