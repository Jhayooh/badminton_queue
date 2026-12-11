import 'dart:convert';
import 'dart:io';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:badminton_queue_db/src/scheduling_config_json.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  final seed = encodeSchedulingConfig(SchedulingConfig.seed());
  final now = DateTime.utc(2026);

  Future<void> createSession(SessionRepository sessions, String id) =>
      sessions.createSession(
        cmdId: 'create-$id',
        sessionId: id,
        details: SessionDetails(
          name: id,
          status: SessionStatus.planned,
          plannedStartAt: now,
          plannedEndAt: now.add(const Duration(hours: 2)),
          defaultMatchDurationMinutes: 15,
        ),
        now: now,
      );

  test(
    'v7 upgrade preserves sessions and persists the approved seed',
    () async {
      final dir = await Directory.systemTemp.createTemp('scheduling_config_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/courtqueue.sqlite');
      final legacy = CourtQueueDatabase(NativeDatabase(file));
      final oldSessions = SessionRepository(legacy);
      late final Session original;
      try {
        await createSession(oldSessions, 'legacy');
        original = (await oldSessions.watchSession('legacy').first)!;
        await legacy.customStatement(
          'DROP TRIGGER seed_session_scheduling_config',
        );
        await legacy.customStatement('DROP TABLE scheduling_config');
        await legacy.customStatement('DROP TABLE court_expenses');
        await legacy.customStatement('DROP TABLE session_expenses');
        await legacy.customStatement('DROP TABLE billing_members');
        await legacy.customStatement(
          'DROP TABLE IF EXISTS payment_transactions',
        );
        await legacy.customStatement('DROP TABLE billing_snapshots');
        await legacy.customStatement(
          'ALTER TABLE sessions DROP COLUMN billing_count_override',
        );
        await legacy.customStatement('PRAGMA user_version = 7');
      } finally {
        await legacy.close();
      }

      final db = CourtQueueDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final sessions = SessionRepository(db);
      expect(await sessions.watchSession('legacy').first, original);
      expect(
        (await db.select(db.schedulingConfigs).getSingle()).configJson,
        seed,
      );
      expect(
        encodeSchedulingConfig((await sessions.getSchedulingConfig('legacy'))!),
        seed,
      );
      await createSession(sessions, 'new');
      expect(
        encodeSchedulingConfig((await sessions.getSchedulingConfig('new'))!),
        seed,
      );
      expect(await sessions.getSchedulingConfig('unknown'), isNull);
    },
  );

  test(
    'v8 upgrade preserves custom config and tracks matrix changes only',
    () async {
      final dir = await Directory.systemTemp.createTemp(
        'compatibility_revision_',
      );
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/courtqueue.sqlite');
      final legacy = CourtQueueDatabase(NativeDatabase(file));
      final json = jsonDecode(seed) as Map<String, dynamic>;
      json['lookahead'] = 1;
      final custom = jsonEncode(json);
      try {
        await createSession(SessionRepository(legacy), 'legacy');
        await legacy
            .update(legacy.schedulingConfigs)
            .write(SchedulingConfigsCompanion(configJson: Value(custom)));
        await legacy.customStatement(
          'DROP TRIGGER revise_session_compatibility',
        );
        await legacy.customStatement(
          'ALTER TABLE scheduling_config DROP COLUMN compatibility_revision',
        );
        await legacy.customStatement('DROP TABLE court_expenses');
        await legacy.customStatement('DROP TABLE session_expenses');
        await legacy.customStatement('DROP TABLE billing_members');
        await legacy.customStatement(
          'DROP TABLE IF EXISTS payment_transactions',
        );
        await legacy.customStatement('DROP TABLE billing_snapshots');
        await legacy.customStatement(
          'ALTER TABLE sessions DROP COLUMN billing_count_override',
        );
        await legacy.customStatement('PRAGMA user_version = 8');
      } finally {
        await legacy.close();
      }

      final db = CourtQueueDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final sessions = SessionRepository(db);
      Future<SchedulingConfigSnapshot> read() async =>
          (await sessions.getSchedulingConfigSnapshot('legacy'))!;
      final initial = await read();
      expect(encodeSchedulingConfig(initial.config), custom);
      expect(initial.compatibilityRevision, 0);
      Future<void> write(String config) => db
          .update(db.schedulingConfigs)
          .write(SchedulingConfigsCompanion(configJson: Value(config)));
      final weights = json['weights'] as Map<String, dynamic>;
      weights['waitTime'] = 2;
      await write(jsonEncode(json));
      expect((await read()).compatibilityRevision, 0);
      final matrix = json['matrix'] as Map<String, dynamic>;
      matrix['maxStrengthDiff'] = 0;
      await write(jsonEncode(json));
      expect((await read()).compatibilityRevision, 1);
      await write(custom);
      expect((await read()).compatibilityRevision, 2);
    },
  );

  test(
    'typed reads round-trip per-session JSON, including custom weights',
    () async {
      final db = CourtQueueDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final sessions = SessionRepository(db);
      await createSession(sessions, 'custom');
      await createSession(sessions, 'default');
      final config = SchedulingConfig(
        matrix: const CompatibilityMatrix(
          allowedTeamTypes: {'1-1', '2-2'},
          rules: [],
          maxStrengthDiff: 2,
          maxIntraTeamGap: 1,
        ),
        weights: const FairnessWeights(
          strengthImbalance: 1.25,
          gamesDeficit: 2.25,
          waitTime: 3.25,
          consecutiveGames: 4.25,
          repeatTeammate: 5.25,
          repeatOpponent: 6.25,
          playMinutesGap: 7.25,
          departureRisk: 8.25,
          needsApproval: 9.25,
          keepExisting: 10.25,
        ),
        lookahead: 1,
        candidateWindow: 8,
        beamWidth: 2,
        catchUpCap: 1.5,
        waitCapMinutes: 12,
        allowNeedsApproval: false,
      );
      final encoded = encodeSchedulingConfig(config);
      final updates = expectLater(
        sessions
            .watchSchedulingConfig('custom')
            .map((config) => encodeSchedulingConfig(config!)),
        emitsInOrder([seed, encoded]),
      );
      // Wait for the initial emission before updating the row.
      await sessions.watchSchedulingConfig('custom').first;
      await (db.update(db.schedulingConfigs)
            ..where((row) => row.sessionId.equals('custom')))
          .write(SchedulingConfigsCompanion(configJson: Value(encoded)));
      await updates;
      expect(
        encodeSchedulingConfig((await sessions.getSchedulingConfig('custom'))!),
        encoded,
      );
      expect(
        encodeSchedulingConfig(
          (await sessions.getSchedulingConfig('default'))!,
        ),
        seed,
      );
    },
  );

  test(
    'invalid persisted config fails reads without overwriting data',
    () async {
      final db = CourtQueueDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final sessions = SessionRepository(db);
      await createSession(sessions, 'invalid');
      final json = jsonDecode(seed) as Map<String, dynamic>;
      for (final invalid in [
        '{',
        jsonEncode({...json, 'beamWidth': 0}),
        jsonEncode({
          ...json,
          'weights': {'waitTime': -1},
        }),
        jsonEncode({
          ...json,
          'matrix': {
            ...json['matrix'] as Map,
            'allowedTeamTypes': ['8-9'],
          },
        }),
      ]) {
        await db
            .update(db.schedulingConfigs)
            .write(SchedulingConfigsCompanion(configJson: Value(invalid)));
        await expectLater(
          sessions.getSchedulingConfig('invalid'),
          throwsFormatException,
        );
        expect(
          (await db.select(db.schedulingConfigs).getSingle()).configJson,
          invalid,
        );
      }
      await db.delete(db.schedulingConfigs).go();
      await expectLater(
        sessions.getSchedulingConfig('invalid'),
        throwsStateError,
      );
    },
  );
}
