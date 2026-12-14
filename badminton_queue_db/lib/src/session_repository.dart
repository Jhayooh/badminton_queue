import 'dart:convert';
import 'dart:math';

import 'package:badminton_queue/badminton_queue.dart';
import 'package:drift/drift.dart';

import '../badminton_queue_db.dart' hide SessionState;
import 'applied_commands.dart';
import 'scheduling_config_json.dart';

typedef SchedulingConfigSnapshot = ({
  SchedulingConfig config,
  int compatibilityRevision,
});

class StaleSuggestionPlan extends StateError {
  StaleSuggestionPlan()
    : super('The suggestion plan has a stale session version');
}

class SessionRepository {
  const SessionRepository(this._db);

  final CourtQueueDatabase _db;
  static final _random = Random.secure();

  Future<DraftExpenses?> getDraftExpenses(String sessionId) =>
      _db.transaction(() async {
        if (await _session(sessionId).getSingleOrNull() == null) return null;
        return _readDraftExpenses(sessionId);
      });

  Future<FinalizedBilling?> getFinalizedBilling(String sessionId) async {
    final row = await (_db.select(
      _db.billingSnapshots,
    )..where((row) => row.sessionId.equals(sessionId))).getSingleOrNull();
    if (row == null) return null;
    final dues = jsonDecode(row.duesJson) as List<dynamic>;
    return FinalizedBilling(
      sessionId: row.sessionId,
      finalizedAt: DateTime.fromMillisecondsSinceEpoch(
        row.finalizedAt,
        isUtc: true,
      ),
      courtTotal: row.courtTotal,
      shuttleTotal: row.shuttleTotal,
      expenseTotal: row.expenseTotal,
      billingCount: row.billingCount,
      billingCountOverride: row.billingCountOverride,
      adjustedTotalCentavos: BigInt.parse(row.adjustedTotalCentavos),
      shortfallCentavos: BigInt.parse(row.shortfallCentavos),
      surplusCentavos: BigInt.parse(row.surplusCentavos),
      dues: [
        for (final due in dues.cast<Map<String, dynamic>>())
          (
            membershipId: due['membershipId'] as String,
            playerName: due['playerName'] as String,
            policy: EarlyLeaverPolicy.values.byName(due['policy'] as String),
            customCentavos: due['customCentavos'] as int?,
            baseCentavos: due['baseCentavos'] as int,
            adjustedCentavos: due['adjustedCentavos'] as int,
          ),
      ],
    );
  }

  /// Returns balances in snapshot order, or null until billing is finalized.
  Future<List<PaymentBalance>?> getPaymentBalances(String sessionId) =>
      _db.transaction(() async {
        final snapshot = await getFinalizedBilling(sessionId);
        if (snapshot == null) return null;

        final totals = <String, int>{};
        final payments = _db.paymentTransactions;
        final rows = await (_db.select(
          payments,
        )..where((row) => row.sessionId.equals(sessionId))).get();
        for (final row in rows) {
          totals.update(
            row.membershipId,
            (paid) => paid + row.amountCentavos,
            ifAbsent: () => row.amountCentavos,
          );
        }

        const ledger = PaymentLedger();
        return List.unmodifiable(
          snapshot.dues.map((due) {
            final paid = totals[due.membershipId] ?? 0;
            return (
              due: due,
              paidCentavos: paid,
              outstandingCentavos: ledger.balance(due.adjustedCentavos, paid),
              status: ledger.status(due.adjustedCentavos, paid),
            );
          }),
        );
      });

  Future<void> recordPayment({
    required String cmdId,
    required String sessionId,
    required String membershipId,
    required int amountCentavos,
    required DateTime now,
  }) => _db.transaction(() async {
    if (!await claimCommand(_db, cmdId)) return;
    if (amountCentavos <= 0) {
      throw ArgumentError.value(
        amountCentavos,
        'amountCentavos',
        'Must be positive',
      );
    }

    final balances = await getPaymentBalances(sessionId);
    if (balances == null) throw StateError('Billing is not finalized');
    final balance = balances
        .where((row) => row.due.membershipId == membershipId)
        .firstOrNull;
    if (balance == null) {
      throw StateError('No finalized due for this membership');
    }
    if (amountCentavos > balance.outstandingCentavos) {
      throw ArgumentError.value(
        amountCentavos,
        'amountCentavos',
        'Exceeds the outstanding balance',
      );
    }

    await _db
        .into(_db.paymentTransactions)
        .insert(
          PaymentTransactionsCompanion.insert(
            cmdId: cmdId,
            sessionId: sessionId,
            membershipId: membershipId,
            amountCentavos: amountCentavos,
            recordedAt: now.millisecondsSinceEpoch,
          ),
        );
  });

  Future<void> finalizeBilling({
    required String cmdId,
    required String sessionId,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.finalizeBilling,
    now,
    () async {
      final existing = await (_db.select(
        _db.billingSnapshots,
      )..where((row) => row.sessionId.equals(sessionId))).getSingleOrNull();
      if (existing != null) throw StateError('Billing is already finalized');

      final estimate = (await _readExpenseEstimate(sessionId))!;
      if (!estimate.hasDraft) {
        throw StateError('Billing requires a saved draft');
      }
      if (estimate.automaticCount == 0) {
        throw StateError('Billing requires at least one participant');
      }
      if (estimate.billingCount != estimate.automaticCount) {
        throw StateError('Billing count must match the eligible participants');
      }

      final difference = estimate.adjustmentDifference!;
      final adjustedTotal = BigInt.from(estimate.total) + difference;
      await _db
          .into(_db.billingSnapshots)
          .insert(
            BillingSnapshotsCompanion.insert(
              sessionId: sessionId,
              finalizedAt: now.millisecondsSinceEpoch,
              courtTotal: estimate.courtTotal,
              shuttleTotal: estimate.shuttleTotal,
              expenseTotal: estimate.total,
              billingCount: estimate.billingCount,
              billingCountOverride: Value(estimate.billingCountOverride),
              adjustedTotalCentavos: adjustedTotal.toString(),
              shortfallCentavos:
                  (difference.isNegative ? -difference : BigInt.zero)
                      .toString(),
              surplusCentavos:
                  (difference.isNegative ? BigInt.zero : difference).toString(),
              duesJson: jsonEncode([
                for (final due in estimate.billingParticipants)
                  {
                    'membershipId': due.membershipId,
                    'playerName': due.playerName,
                    'policy': due.policy.name,
                    'customCentavos': due.customCentavos,
                    'baseCentavos': due.baseCentavos!,
                    'adjustedCentavos': due.adjustedCentavos!,
                  },
              ]),
            ),
          );
    },
  );

  Future<DraftExpenses?> _readDraftExpenses(String sessionId) async {
    final draft = await _readDraftExpenseRow(sessionId);
    if (draft == null) return null;
    final combined = draft.combinedRentalCentavos;
    if (combined != null) {
      return DraftExpenses.combined(
        rentalCentavos: combined,
        shuttleUnitPriceCentavos: draft.shuttleUnitPriceCentavos,
        shuttleQuantity: draft.shuttleQuantity,
      );
    }
    final courts = await (_db.select(
      _db.courtExpenses,
    )..where((row) => row.sessionId.equals(sessionId))).get();
    return DraftExpenses.perCourt(
      courtRentalCentavos: {
        for (final court in courts) court.courtId: court.rentalCentavos,
      },
      shuttleUnitPriceCentavos: draft.shuttleUnitPriceCentavos,
      shuttleQuantity: draft.shuttleQuantity,
    );
  }

  Stream<ExpenseEstimate?> watchExpenseEstimate(String sessionId) => _db
      .customSelect(
        'SELECT id FROM sessions WHERE id = ? AND deleted_at IS NULL',
        variables: [Variable.withString(sessionId)],
        readsFrom: {
          _db.sessions,
          _db.sessionExpenses,
          _db.courtExpenses,
          _db.playerSessions,
          _db.players,
          _db.billingMembers,
        },
      )
      .watch()
      .asyncMap((_) => _db.transaction(() => _readExpenseEstimate(sessionId)));

  Future<ExpenseEstimate?> _readExpenseEstimate(String sessionId) async {
    final session = await _session(sessionId).getSingleOrNull();
    if (session == null) return null;
    final draft = await _readDraftExpenses(sessionId);

    final members = _db.playerSessions;
    final players = _db.players;
    final billing = _db.billingMembers;
    final participants =
        await (_db.select(members).join([
                innerJoin(players, players.id.equalsExp(members.playerId)),
                leftOuterJoin(
                  billing,
                  billing.playerSessionId.equalsExp(members.id),
                ),
              ])
              ..where(members.sessionId.equals(sessionId) & members.everPresent)
              ..orderBy([OrderingTerm.asc(members.id)]))
            .get();

    final combined = draft?.combinedRentalCentavos;
    final prices = draft?.courtRentalCentavos.values.toList() ?? const <int>[];
    final shuttlePrice = draft?.shuttleUnitPriceCentavos ?? 0;
    final shuttleQuantity = draft?.shuttleQuantity ?? 0;
    // Draft fields fit SQLite integers individually, but their total may not.
    final exactRental = combined == null
        ? prices.fold(BigInt.zero, (sum, price) => sum + BigInt.from(price))
        : BigInt.from(combined);
    final exactTotal =
        exactRental + BigInt.from(shuttlePrice) * BigInt.from(shuttleQuantity);
    if (!exactTotal.isValidInt) {
      throw ExpenseEstimateOutOfRange(
        automaticCount: participants.length,
        billingCountOverride: session.billingCountOverride,
      );
    }

    final breakdown = const ExpenseCalculator().calculate(
      rental: combined == null
          ? PerCourtRental(prices)
          : CombinedRental(combined),
      shuttlePrice: shuttlePrice,
      shuttleQty: shuttleQuantity,
      attendedCount: participants.length,
      billingCountOverride: session.billingCountOverride,
    );
    final matchesAttendance = breakdown.billingCount == participants.length;
    final higherShareCount = breakdown.higherShareCount;
    final billingParticipants = <BillingParticipant>[];
    var adjustedTotal = BigInt.zero;
    for (final (index, row) in participants.indexed) {
      final record = row.readTableOrNull(billing);
      final policy = record?.policy ?? EarlyLeaverPolicy.full;
      final base = draft != null && matchesAttendance
          ? breakdown.shares[index]
          : null;
      final adjusted = base == null
          ? null
          : switch (policy) {
              EarlyLeaverPolicy.full => base,
              EarlyLeaverPolicy.waive => 0,
              EarlyLeaverPolicy.custom => record!.customCentavos!,
            };
      adjustedTotal += BigInt.from(adjusted ?? 0);
      billingParticipants.add((
        membershipId: row.readTable(members).id,
        playerName: row.readTable(players).name,
        policy: policy,
        customCentavos: record?.customCentavos,
        baseCentavos: base,
        adjustedCentavos: adjusted,
      ));
    }
    return ExpenseEstimate(
      courtTotal: breakdown.courtTotal,
      shuttleTotal: breakdown.shuttleTotal,
      total: breakdown.total,
      hasDraft: draft != null,
      automaticCount: participants.length,
      billingCountOverride: session.billingCountOverride,
      billingParticipants: List.unmodifiable(billingParticipants),
      adjustmentDifference: draft != null && matchesAttendance
          ? adjustedTotal - exactTotal
          : null,
      anonymousShares: List.unmodifiable([
        if (draft != null && !matchesAttendance) ...[
          if (higherShareCount > 0)
            (count: higherShareCount, centavos: breakdown.shares.first),
          (
            count: breakdown.billingCount - higherShareCount,
            centavos: breakdown.shares.last,
          ),
        ],
      ]),
      shares: List.unmodifiable([
        if (draft != null && matchesAttendance)
          for (final participant in billingParticipants)
            (
              membershipId: participant.membershipId,
              playerName: participant.playerName,
              centavos: participant.baseCentavos!,
            ),
      ]),
    );
  }

  Future<SessionExpense?> _readDraftExpenseRow(String sessionId) async {
    final draft = await (_db.select(
      _db.sessionExpenses,
    )..where((row) => row.sessionId.equals(sessionId))).getSingleOrNull();
    if (draft?.combinedRentalCentavos != null) {
      final court =
          await (_db.select(_db.courtExpenses)
                ..where((row) => row.sessionId.equals(sessionId))
                ..limit(1))
              .getSingleOrNull();
      if (court != null) {
        throw StateError(
          'Session $sessionId has both combined and per-court rental',
        );
      }
    }
    return draft;
  }

  Future<void> setBillingCountOverride({
    required String cmdId,
    required String sessionId,
    required int? count,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.setBillingCountOverride,
    now,
    () async {
      if (count != null && count <= 0) {
        throw ArgumentError.value(count, 'count', 'Must be positive');
      }
      await _writeSession(
        sessionId,
        SessionsCompanion(billingCountOverride: Value(count)),
      );
    },
  );

  Future<void> setEarlyLeaverPolicy({
    required String cmdId,
    required String sessionId,
    required String membershipId,
    required EarlyLeaverPolicy policy,
    int? customCentavos,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.setEarlyLeaverPolicy,
    now,
    () async {
      if (policy == EarlyLeaverPolicy.custom
          ? customCentavos == null || customCentavos < 0
          : customCentavos != null) {
        throw ArgumentError.value(customCentavos, 'customCentavos');
      }
      final members = _db.playerSessions;
      final member =
          await (_db.select(members)..where(
                (row) =>
                    row.id.equals(membershipId) &
                    row.sessionId.equals(sessionId) &
                    row.everPresent,
              ))
              .getSingleOrNull();
      if (member == null) {
        throw StateError('Membership is not eligible for draft billing');
      }
      await _db
          .into(_db.billingMembers)
          .insertOnConflictUpdate(
            BillingMembersCompanion.insert(
              playerSessionId: membershipId,
              policy: policy,
              customCentavos: Value(customCentavos),
            ),
          );
    },
  );

  Future<void> replaceDraftExpenses({
    required String cmdId,
    required String sessionId,
    required DraftExpenses draft,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.replaceDraftExpenses,
    now,
    () async {
      await _readDraftExpenseRow(sessionId);
      final rentals = draft.courtRentalCentavos;
      if ((draft.combinedRentalCentavos ?? 0) < 0 ||
          draft.shuttleUnitPriceCentavos < 0 ||
          draft.shuttleQuantity < 0 ||
          rentals.values.any((amount) => amount < 0)) {
        throw ArgumentError('Expense amounts and quantity must be nonnegative');
      }
      if (rentals.isNotEmpty) {
        final courts =
            await (_db.select(_db.courts)..where(
                  (row) =>
                      row.sessionId.equals(sessionId) &
                      row.id.isIn(rentals.keys),
                ))
                .get();
        if (courts.length != rentals.length) {
          throw ArgumentError('Every rental court must belong to the session');
        }
      }
      await (_db.delete(
        _db.courtExpenses,
      )..where((row) => row.sessionId.equals(sessionId))).go();
      await _db
          .into(_db.sessionExpenses)
          .insertOnConflictUpdate(
            SessionExpensesCompanion.insert(
              sessionId: sessionId,
              combinedRentalCentavos: Value(draft.combinedRentalCentavos),
              shuttleUnitPriceCentavos: draft.shuttleUnitPriceCentavos,
              shuttleQuantity: draft.shuttleQuantity,
            ),
          );
      await _db.batch((batch) {
        batch.insertAll(_db.courtExpenses, [
          for (final rental in rentals.entries)
            CourtExpensesCompanion.insert(
              sessionId: sessionId,
              courtId: rental.key,
              rentalCentavos: rental.value,
            ),
        ]);
      });
    },
  );

  /// Refills the court recorded by a committed completion. A successful
  /// refill, including an empty plan, is idempotent for that completion.
  /// Returns the scheduler's explanation when the court has no suggestion.
  Future<String?> refillFreedCourt({
    required String sessionId,
    required String completionCmdId,
    required DateTime now,
  }) async {
    final cmdId = 'refill:$completionCmdId';
    for (var attempt = 0; ; attempt++) {
      final snapshot = await _db.transaction(() async {
        final applied = await (_db.select(
          _db.appliedCommands,
        )..where((row) => row.cmdId.equals(cmdId))).getSingleOrNull();
        if (applied != null) return null;

        final completion =
            await (_db.select(_db.sessionEvents)..where(
                  (row) =>
                      row.cmdId.equals(completionCmdId) &
                      row.sessionId.equals(sessionId) &
                      row.kind.equalsValue(SessionCommandKind.completeMatch),
                ))
                .getSingleOrNull();
        if (completion == null) {
          throw StateError('Refill requires a committed match completion');
        }
        final session = await _session(sessionId).getSingle();
        if (session.status == SessionStatus.ended) return null;
        final state = (await _readSessionState(sessionId))!;
        final courtId = state.matches
            .firstWhere((match) => match.id == completion.matchId)
            .courtId;
        final court = state.courts
            .where((court) => court.id == courtId && court.isOperational)
            .firstOrNull;
        if (court == null ||
            state.matches.any(
              (match) => match.courtId == courtId && match.isActive,
            )) {
          return null;
        }
        return (
          court: court,
          state: state,
          version: session.version,
          config: (await getSchedulingConfig(sessionId))!,
        );
      });
      if (snapshot == null) return null;

      final state = snapshot.state;
      final courtId = snapshot.court.id;
      // Keep every match in the input so assignments on other courts still
      // reserve their players. Only the freed court supplies candidate slots.
      final plan = const DynamicScheduleManager().reschedule(
        SessionState(
          players: state.players,
          courts: [snapshot.court],
          matches: state.matches,
          defaultMatchDuration: state.defaultMatchDuration,
        ),
        CourtFreed(courtId),
        snapshot.config,
        now,
      );
      try {
        await applySuggestions(
          cmdId: cmdId,
          sessionId: sessionId,
          courtId: courtId,
          sessionVersion: snapshot.version,
          plan: plan,
          now: now,
        );
        if (plan.upserts.isEmpty &&
            plan.explanations.isNotEmpty &&
            !state.matches.any(
              (match) =>
                  match.courtId == courtId &&
                  match.isAutoSuggestion &&
                  !plan.removals.contains(match.id),
            )) {
          return 'Court ${snapshot.court.number}: ${plan.explanations.join(' ')}';
        }
        return null;
      } on StaleSuggestionPlan {
        if (attempt == 1) rethrow;
      }
    }
  }

  /// Applies the engine's court diff. Flags and explanations are advisory.
  Future<void> applySuggestions({
    required String cmdId,
    required String sessionId,
    required String courtId,
    required int sessionVersion,
    required SchedulePlan plan,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.applySuggestions,
    now,
    () async {
      final session = await _session(sessionId).getSingle();
      if (session.version != sessionVersion) {
        throw StaleSuggestionPlan();
      }
      if (session.status == SessionStatus.ended) {
        throw StateError('Session $sessionId has ended');
      }
      await _requireOperationalCourt(sessionId, courtId, 'Suggestion plan');

      final matches = await _readMatches(sessionId);
      final byId = {for (final match in matches) match.id: match};
      final removals = plan.removals.toSet();
      for (final id in removals) {
        final match = byId[id];
        if (match == null ||
            match.courtId != courtId ||
            !match.isAutoSuggestion) {
          throw StateError(
            'Match $id is outside the scope of editable suggestions',
          );
        }
      }
      final assignments = _db.matchPlayers;
      final removedAssignments = assignments.matchId.isIn(removals);
      if (removals.isNotEmpty &&
          await (_db.select(assignments)
                    ..where(
                      (row) => removedAssignments & row.isLocked.equals(true),
                    )
                    ..limit(1))
                  .getSingleOrNull() !=
              null) {
        throw StateError('The plan removes a locked suggestion');
      }

      final surviving = matches.where(
        (match) => match.isOpen && !removals.contains(match.id),
      );
      final occupiedSlots = {
        for (final match in surviving)
          if (match.courtId == courtId && !match.isActive) match.queuePosition,
      };
      final occupiedMembers = {
        for (final match in surviving) ...match.playerIds,
      };
      final newMatches = <MatchesCompanion>[];
      final newAssignments = <MatchPlayersCompanion>[];
      if (plan.upserts.isNotEmpty) {
        final members = _db.playerSessions;
        final players = _db.players;
        final roster =
            await (_db.select(members).join([
                  innerJoin(players, players.id.equalsExp(members.playerId)),
                ])..where(
                  members.sessionId.equals(sessionId) &
                      members.removedAt.isNull() &
                      members.status.isInValues([
                        AttendanceStatus.present,
                        AttendanceStatus.waiting,
                      ]),
                ))
                .get();
        final skills = {
          for (final row in roster)
            row.readTable(members).id: SkillLevel.fromScore(
              row.readTable(players).skillLevel,
            ),
        };
        final config = (await getSchedulingConfig(sessionId))!;
        final validator = SkillCompatibilityValidator(config.matrix);
        for (final proposal in plan.upserts) {
          if (proposal.courtId != courtId ||
              proposal.queuePosition < 0 ||
              !occupiedSlots.add(proposal.queuePosition)) {
            throw StateError(
              'The proposal needs a free slot on court $courtId',
            );
          }
          if (proposal.teamA.length != 2 || proposal.teamB.length != 2) {
            throw StateError('The proposal requires two teams of two');
          }
          for (final id in [...proposal.teamA, ...proposal.teamB]) {
            if (!skills.containsKey(id) || !occupiedMembers.add(id)) {
              throw StateError('Player $id is ineligible or already assigned');
            }
          }
          final validation = validator.validatePlayers(
            [for (final id in proposal.teamA) skills[id]!],
            [for (final id in proposal.teamB) skills[id]!],
          );
          if (validation.isForbidden ||
              (validation.needsApproval && !config.allowNeedsApproval)) {
            throw StateError(validation.reason);
          }
          final id = _newSuggestionId();
          newMatches.add(
            MatchesCompanion.insert(
              id: id,
              sessionId: sessionId,
              courtId: Value(courtId),
              status: MatchStatus.suggested,
              origin: MatchOrigin.auto,
              queuePosition: Value(proposal.queuePosition),
              expectedDurationSec: session.defaultMatchDurationMinutes * 60,
            ),
          );
          newAssignments.addAll([
            for (final (team, ids) in [
              (MatchTeam.a, proposal.teamA),
              (MatchTeam.b, proposal.teamB),
            ])
              for (final memberId in ids)
                MatchPlayersCompanion.insert(
                  matchId: id,
                  playerSessionId: memberId,
                  team: team,
                ),
          ]);
        }
      }

      await _db.batch((batch) {
        if (removals.isNotEmpty) {
          batch.deleteWhere(assignments, (_) => removedAssignments);
          batch.deleteWhere(_db.matches, (row) => row.id.isIn(removals));
        }
        batch.insertAll(_db.matches, newMatches);
        batch.insertAll(assignments, newAssignments);
      });
    },
  );

  /// Assigns the court's existing editable queue positions in the given order.
  Future<void> reorderCourtSuggestions({
    required String cmdId,
    required String sessionId,
    required String courtId,
    required int sessionVersion,
    required List<String> orderedMatchIds,
    required DateTime now,
  }) {
    final ids = List<String>.of(orderedMatchIds);
    return _runCommand(
      cmdId,
      sessionId,
      SessionCommandKind.reorderCourtSuggestions,
      now,
      () async {
        final session = await _session(sessionId).getSingle();
        if (session.version != sessionVersion) {
          throw StateError('The reorder has a stale session version');
        }
        if (session.status == SessionStatus.ended) {
          throw StateError('Session $sessionId has ended');
        }
        final court =
            await (_db.select(_db.courts)..where(
                  (row) =>
                      row.id.equals(courtId) & row.sessionId.equals(sessionId),
                ))
                .getSingleOrNull();
        if (court == null) {
          throw StateError('Court $courtId is missing from session $sessionId');
        }

        final matches = _db.matches;
        final assignments = _db.matchPlayers;
        final lockedMatches = _db.selectOnly(assignments)
          ..addColumns([assignments.matchId])
          ..where(assignments.isLocked.equals(true));
        final suggestions =
            await (_db.select(matches)
                  ..where(
                    (row) =>
                        row.sessionId.equals(sessionId) &
                        row.courtId.equals(courtId) &
                        row.status.equalsValue(MatchStatus.suggested) &
                        row.origin.equalsValue(MatchOrigin.auto) &
                        row.id.isNotInQuery(lockedMatches),
                  )
                  ..orderBy([(row) => OrderingTerm.asc(row.queuePosition)]))
                .get();
        final positions = {
          for (final row in suggestions) row.id: row.queuePosition,
        };
        if (ids.length != positions.length ||
            ids.toSet().length != positions.length ||
            !ids.every(positions.containsKey)) {
          throw StateError(
            'The reorder must include each editable suggestion on court $courtId exactly once',
          );
        }
        if (positions.values.toSet().length != positions.length) {
          throw StateError(
            'Editable suggestions on court $courtId share a queue position',
          );
        }

        await _db.batch((batch) {
          for (final (index, id) in ids.indexed) {
            final position = suggestions[index].queuePosition;
            if (positions[id] == position) continue;
            batch.update(
              matches,
              MatchesCompanion(queuePosition: Value(position)),
              where: (row) => row.id.equals(id),
            );
          }
        });
      },
    );
  }

  static String _newSuggestionId() {
    final bytes = List.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  Stream<List<Session>> watchSessions() =>
      (_db.select(_db.sessions)
            ..where((row) => row.deletedAt.isNull())
            ..orderBy([
              (row) => OrderingTerm.desc(row.plannedStartAt),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .watch();

  Stream<Session?> watchSession(String sessionId) =>
      _session(sessionId).watchSingleOrNull();

  /// Returns null for missing or soft-deleted sessions.
  /// Missing or malformed config for an existing session fails the read.
  Future<SchedulingConfig?> getSchedulingConfig(String sessionId) async =>
      (await getSchedulingConfigSnapshot(sessionId))?.config;

  Stream<SchedulingConfig?> watchSchedulingConfig(String sessionId) =>
      watchSchedulingConfigSnapshot(
        sessionId,
      ).map((snapshot) => snapshot?.config);

  Future<SchedulingConfigSnapshot?> getSchedulingConfigSnapshot(
    String sessionId,
  ) async => _readSchedulingConfig(
    await _schedulingConfig(sessionId).getSingleOrNull(),
  );

  Stream<SchedulingConfigSnapshot?> watchSchedulingConfigSnapshot(
    String sessionId,
  ) => _schedulingConfig(
    sessionId,
  ).watchSingleOrNull().map(_readSchedulingConfig);

  JoinedSelectStatement<HasResultSet, dynamic> _schedulingConfig(
    String sessionId,
  ) {
    final sessions = _db.sessions;
    final configs = _db.schedulingConfigs;
    return _session(
      sessionId,
    ).join([leftOuterJoin(configs, configs.sessionId.equalsExp(sessions.id))]);
  }

  SchedulingConfigSnapshot? _readSchedulingConfig(TypedResult? result) {
    if (result == null) return null;
    final session = result.readTable(_db.sessions);
    final config = result.readTableOrNull(_db.schedulingConfigs);
    if (config == null) {
      throw StateError('Missing scheduling config for session ${session.id}');
    }
    return (
      config: decodeSchedulingConfig(config.configJson),
      compatibilityRevision: config.compatibilityRevision,
    );
  }

  /// Watches persisted roster, courts, matches and game history for a session.
  /// Missing and soft-deleted sessions emit null.
  Stream<SessionState?> watchSessionState(String sessionId) {
    // Drift invalidates the stream on committed writes to any source table.
    // Read the projections in one transaction to avoid multiplying roster
    // rows by match assignments while keeping all reads on the same snapshot.
    return _db
        .customSelect(
          'SELECT id FROM sessions WHERE id = ? AND deleted_at IS NULL',
          variables: [Variable.withString(sessionId)],
          readsFrom: {
            _db.sessions,
            _db.playerSessions,
            _db.players,
            _db.courts,
            _db.matches,
            _db.matchPlayers,
            _db.playerGameHistory,
          },
        )
        .watch()
        .asyncMap((_) => _db.transaction(() => _readSessionState(sessionId)));
  }

  Future<SessionState?> _readSessionState(String sessionId) async {
    final sessions = _db.sessions;
    final members = _db.playerSessions;
    final players = _db.players;
    final query = _session(sessionId).join([
      leftOuterJoin(
        members,
        members.sessionId.equalsExp(sessions.id) & members.removedAt.isNull(),
      ),
      leftOuterJoin(players, players.id.equalsExp(members.playerId)),
    ])..orderBy([OrderingTerm.asc(members.id)]);

    final rows = await query.get();
    if (rows.isEmpty) return null;

    final courts =
        await (_db.select(_db.courts)
              ..where((row) => row.sessionId.equals(sessionId))
              ..orderBy([
                (row) => OrderingTerm.asc(row.number),
                (row) => OrderingTerm.asc(row.id),
              ]))
            .get();
    final history = await _readGameHistory(sessionId);
    return SessionState(
      players: List.unmodifiable([
        for (final row in rows)
          if (row.readTableOrNull(members) case final member?)
            _mapPlayer(member, row.readTable(players), history[member.id]),
      ]),
      courts: List.unmodifiable([
        for (final court in courts)
          Court(
            id: court.id,
            number: court.number,
            isOperational: court.isOperational,
          ),
      ]),
      matches: await _readMatches(sessionId),
      version: rows.first.readTable(sessions).version,
      defaultMatchDuration: Duration(
        minutes: rows.first.readTable(sessions).defaultMatchDurationMinutes,
      ),
    );
  }

  Future<List<Match>> _readMatches(String sessionId) async {
    final matches = _db.matches;
    final assignments = _db.matchPlayers;
    final query =
        (_db.select(
            matches,
          )..where((row) => row.sessionId.equals(sessionId))).join([
            leftOuterJoin(
              assignments,
              assignments.matchId.equalsExp(matches.id),
            ),
          ])
          ..orderBy([
            OrderingTerm.asc(matches.courtId),
            OrderingTerm.asc(matches.queuePosition),
            OrderingTerm.asc(matches.id),
            OrderingTerm.asc(assignments.playerSessionId),
          ]);
    final byMatch = <MatchRow, List<MatchPlayer>>{};
    for (final row in await query.get()) {
      final teamMembers = byMatch.putIfAbsent(row.readTable(matches), () => []);
      if (row.readTableOrNull(assignments) case final assignment?) {
        teamMembers.add(assignment);
      }
    }
    return List.unmodifiable([
      for (final MapEntry(key: match, value: members) in byMatch.entries)
        Match(
          id: match.id,
          teamA: List.unmodifiable([
            for (final member in members)
              if (member.team == MatchTeam.a) member.playerSessionId,
          ]),
          teamB: List.unmodifiable([
            for (final member in members)
              if (member.team == MatchTeam.b) member.playerSessionId,
          ]),
          status: match.status,
          origin: match.origin,
          courtId: match.courtId,
          queuePosition: match.queuePosition,
          actualStart: _utcTime(match.actualStartAt),
          pausedAt: _utcTime(match.pausedAt),
          pausedTotalMs: match.pausedTotalMs,
          playedDurationMs: match.playedDurationMs,
          expectedDurationSec: match.expectedDurationSec,
          hasLockedAssignments: members.any((member) => member.isLocked),
        ),
    ]);
  }

  Future<Map<String, _PlayerHistory>> _readGameHistory(String sessionId) async {
    final matches = _db.matches;
    final history = _db.playerGameHistory;
    final members = _db.playerSessions;
    final query =
        _db.select(history).join([
            innerJoin(matches, matches.id.equalsExp(history.matchId)),
            innerJoin(members, members.id.equalsExp(history.playerSessionId)),
          ])
          ..where(
            matches.sessionId.equals(sessionId) &
                members.sessionId.equals(sessionId) &
                matches.status.equalsValue(MatchStatus.completed),
          )
          ..orderBy([
            OrderingTerm.asc(matches.actualEndAt),
            OrderingTerm.asc(matches.id),
            OrderingTerm.asc(history.playerSessionId),
          ]);

    // A streak is participation in the latest consecutive recorded completions.
    // Legacy completed matches with no history have no recorded participants.
    final games = <MatchRow, List<PlayerGameHistoryData>>{};
    for (final row in await query.get()) {
      games
          .putIfAbsent(row.readTable(matches), () => [])
          .add(row.readTable(history));
    }

    final totals = <String, _PlayerHistory>{};
    var gameIndex = 0;
    for (final MapEntry(key: match, value: participants) in games.entries) {
      for (final player in participants) {
        final stats = totals.putIfAbsent(
          player.playerSessionId,
          _PlayerHistory.new,
        );
        stats.completedGames++;
        stats.playedMs += match.playedDurationMs ?? 0;
        stats.consecutiveGames = stats.lastGameIndex == gameIndex - 1
            ? stats.consecutiveGames + 1
            : 1;
        stats.lastGameIndex = gameIndex;
        for (final peer in participants) {
          if (peer.playerSessionId == player.playerSessionId) continue;
          final counts = peer.team == player.team
              ? stats.teammateCounts
              : stats.opponentCounts;
          counts.update(
            peer.playerSessionId,
            (count) => count + 1,
            ifAbsent: () => 1,
          );
        }
      }
      gameIndex++;
    }
    for (final stats in totals.values) {
      if (stats.lastGameIndex != gameIndex - 1) stats.consecutiveGames = 0;
    }
    return totals;
  }

  PlayerInfo _mapPlayer(
    PlayerSession member,
    Player player,
    _PlayerHistory? history,
  ) => PlayerInfo(
    id: member.id,
    name: player.name,
    skill: SkillLevel.fromScore(player.skillLevel),
    status: switch (member.status) {
      AttendanceStatus.expected => PlayerStatus.expected,
      AttendanceStatus.present => PlayerStatus.present,
      AttendanceStatus.waiting => PlayerStatus.waiting,
      AttendanceStatus.playing => PlayerStatus.playing,
      AttendanceStatus.onBreak => PlayerStatus.temporarilyUnavailable,
      AttendanceStatus.departed => PlayerStatus.departed,
    },
    waitingSince: _utcTime(member.waitingSince),
    expectedDeparture: _utcTime(member.expectedDepartureAt),
    completedGames: history?.completedGames ?? 0,
    consecutiveGames: history?.consecutiveGames ?? 0,
    playMinutes: Duration(milliseconds: history?.playedMs ?? 0).inMinutes,
    teammateCounts: history == null
        ? const {}
        : Map.unmodifiable(history.teammateCounts),
    opponentCounts: history == null
        ? const {}
        : Map.unmodifiable(history.opponentCounts),
  );

  DateTime? _utcTime(int? milliseconds) => milliseconds == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);

  /// Reads retained memberships, including those of a deleted session.
  /// Set [includeRemoved] to include players removed from the roster.
  Stream<List<PlayerSession>> watchRoster(
    String sessionId, {
    bool includeRemoved = false,
  }) {
    final query = _db.select(_db.playerSessions)
      ..where((row) {
        final inSession = row.sessionId.equals(sessionId);
        return includeRemoved ? inSession : inSession & row.removedAt.isNull();
      })
      ..orderBy([(row) => OrderingTerm.asc(row.id)]);
    return query.watch();
  }

  Future<void> createSession({
    required String cmdId,
    required String sessionId,
    required SessionDetails details,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.createSession,
    now,
    () async {
      await _db
          .into(_db.sessions)
          .insert(_details(details).copyWith(id: Value(sessionId)));
    },
  );

  Future<void> updateSession({
    required String cmdId,
    required String sessionId,
    required SessionDetails details,
    required DateTime now,
    bool preserveLifecycle = false,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.updateSession,
    now,
    () async {
      final changes = _details(details);
      await _writeSession(
        sessionId,
        preserveLifecycle
            ? changes.copyWith(
                status: const Value.absent(),
                actualStartAt: const Value.absent(),
                actualEndAt: const Value.absent(),
              )
            : changes,
      );
    },
  );

  Future<void> startSession({
    required String cmdId,
    required String sessionId,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.startSession,
    now,
    () => _writeSession(
      sessionId,
      SessionsCompanion(
        status: const Value(SessionStatus.active),
        actualStartAt: Value(now.millisecondsSinceEpoch),
      ),
    ),
  );

  Future<void> deleteSession({
    required String cmdId,
    required String sessionId,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.deleteSession,
    now,
    () async {
      await _writeSession(
        sessionId,
        SessionsCompanion(deletedAt: Value(now.millisecondsSinceEpoch)),
      );
    },
  );

  /// Restores a removed membership with its original ID and attendance history.
  Future<void> addPlayer({
    required String cmdId,
    required String sessionId,
    required String membershipId,
    required String playerId,
    required DateTime now,
    DateTime? expectedArrivalAt,
    DateTime? expectedDepartureAt,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.addPlayer,
    now,
    () async {
      final memberships = _db.playerSessions;
      final existing =
          await (_db.select(memberships)..where(
                (row) =>
                    row.sessionId.equals(sessionId) &
                    row.playerId.equals(playerId),
              ))
              .getSingleOrNull();
      final timing = _expectedTimes(expectedArrivalAt, expectedDepartureAt);
      if (existing == null) {
        await _db
            .into(memberships)
            .insert(
              timing.copyWith(
                id: Value(membershipId),
                sessionId: Value(sessionId),
                playerId: Value(playerId),
                status: const Value(AttendanceStatus.expected),
              ),
            );
      } else {
        if (existing.removedAt == null) {
          throw StateError('Player $playerId is already on the roster');
        }
        await _writeMember(
          sessionId,
          existing.id,
          timing.copyWith(
            status: const Value(AttendanceStatus.expected),
            removedAt: const Value(null),
            waitingSince: const Value(null),
          ),
        );
      }
    },
  );

  Future<void> updateExpectedTimes({
    required String cmdId,
    required String sessionId,
    required String membershipId,
    required DateTime now,
    DateTime? expectedArrivalAt,
    DateTime? expectedDepartureAt,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.updateExpectedTimes,
    now,
    () async {
      await _requireMember(sessionId, membershipId);
      await _writeMember(
        sessionId,
        membershipId,
        _expectedTimes(expectedArrivalAt, expectedDepartureAt),
      );
    },
  );

  /// Sets or clears expected departure while preserving the stored arrival.
  Future<void> updateExpectedDeparture({
    required String cmdId,
    required String sessionId,
    required String membershipId,
    required DateTime? expectedDepartureAt,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.updateExpectedTimes,
    now,
    () async {
      await _requireMember(sessionId, membershipId);
      await _writeMember(
        sessionId,
        membershipId,
        PlayerSessionsCompanion(
          expectedDepartureAt: Value(
            expectedDepartureAt?.millisecondsSinceEpoch,
          ),
        ),
      );
    },
  );

  Future<void> setPlayerStatus({
    required String cmdId,
    required String sessionId,
    required String membershipId,
    required AttendanceStatus status,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.setPlayerStatus,
    now,
    () async {
      final member = await _requireMember(sessionId, membershipId);
      final at = now.millisecondsSinceEpoch;
      await _writeMember(
        sessionId,
        membershipId,
        PlayerSessionsCompanion(
          status: Value(status),
          everPresent: Value(member.everPresent || status.isPresent),
          actualArrivalAt: Value(
            member.actualArrivalAt ?? (status.isPresent ? at : null),
          ),
          actualDepartureAt:
              status == AttendanceStatus.departed &&
                  member.status != AttendanceStatus.departed
              ? Value(at)
              : const Value.absent(),
          waitingSince: Value(
            status.isWaiting ? member.waitingSince ?? at : null,
          ),
        ),
      );
    },
  );

  Future<void> removePlayer({
    required String cmdId,
    required String sessionId,
    required String membershipId,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.removePlayer,
    now,
    () async {
      await _requireMember(sessionId, membershipId);
      await _writeMember(
        sessionId,
        membershipId,
        PlayerSessionsCompanion(
          removedAt: Value(now.millisecondsSinceEpoch),
          waitingSince: const Value(null),
        ),
      );
    },
  );

  Future<void> addCourt({
    required String cmdId,
    required String sessionId,
    required String courtId,
    required int number,
    required DateTime now,
  }) =>
      _runCommand(cmdId, sessionId, SessionCommandKind.addCourt, now, () async {
        if (number <= 0) {
          throw ArgumentError.value(number, 'number', 'Must be positive');
        }
        // The command claim has already acquired SQLite's single writer lock.
        final courts = _db.courts;
        final existing =
            await (_db.select(courts)
                  ..where(
                    (row) =>
                        row.sessionId.equals(sessionId) &
                        row.number.equals(number),
                  )
                  ..limit(1))
                .getSingleOrNull();
        if (existing != null) throw DuplicateCourtNumberException(number);
        await _db
            .into(courts)
            .insert(
              CourtsCompanion.insert(
                id: courtId,
                sessionId: sessionId,
                number: number,
              ),
            );
      });

  /// Confirms and locks a manual doubles matchup without starting play.
  /// Team IDs refer to session memberships, not player profiles.
  Future<void> confirmManualMatch({
    required String cmdId,
    required String sessionId,
    required String matchId,
    required String courtId,
    required List<String> teamA,
    required List<String> teamB,
    required DateTime now,
    ManualMatchApproval? approval,
  }) {
    final assignments = {
      for (final id in teamA) id: MatchTeam.a,
      for (final id in teamB) id: MatchTeam.b,
    };
    final hasTwoTeams = teamA.length == 2 && teamB.length == 2;
    return _runCommand(
      cmdId,
      sessionId,
      SessionCommandKind.confirmManualMatch,
      now,
      () async {
        if (!now.isUtc) {
          throw ArgumentError.value(now, 'now', 'Must be UTC');
        }
        if (!hasTwoTeams || assignments.length != 4) {
          throw ArgumentError(
            'Match requires two teams of two distinct members',
          );
        }
        await _requireOperationalCourt(sessionId, courtId, matchId);

        final (current, validation) = await _validateConfirmationLineup(
          sessionId,
          matchId,
          assignments.keys.toList(),
        );
        if (approval != null && approval != current) {
          throw StaleManualMatchApproval();
        }
        if (validation.isForbidden ||
            (validation.needsApproval && approval == null)) {
          throw StateError(validation.reason);
        }

        final session = await _session(sessionId).getSingle();
        await _db
            .into(_db.matches)
            .insert(
              MatchesCompanion.insert(
                id: matchId,
                sessionId: sessionId,
                courtId: Value(courtId),
                status: MatchStatus.confirmed,
                origin: MatchOrigin.manual,
                expectedDurationSec: session.defaultMatchDurationMinutes * 60,
              ),
            );
        await _db.batch((batch) {
          batch.insertAll(_db.matchPlayers, [
            for (final entry in assignments.entries)
              MatchPlayersCompanion.insert(
                matchId: matchId,
                playerSessionId: entry.key,
                team: entry.value,
                isLocked: const Value(true),
              ),
          ]);
        });
      },
      eventMatchId: matchId,
    );
  }

  /// Confirms a stored suggestion and locks its existing assignments.
  Future<void> confirmSuggestion({
    required String cmdId,
    required String sessionId,
    required String matchId,
    required String courtId,
    required ManualMatchApproval reviewedLineup,
    required bool approved,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.confirmSuggestion,
    now,
    () async {
      if (!now.isUtc) {
        throw ArgumentError.value(now, 'now', 'Must be UTC');
      }
      final matches = _db.matches;
      final filter =
          matches.id.equals(matchId) & matches.sessionId.equals(sessionId);
      final match = await (_db.select(
        matches,
      )..where((_) => filter)).getSingleOrNull();
      if (match == null ||
          match.status != MatchStatus.suggested ||
          match.origin != MatchOrigin.auto ||
          match.courtId != courtId) {
        throw StateError(
          'The reviewed court suggestion is no longer available',
        );
      }
      await _requireOperationalCourt(sessionId, courtId, matchId);

      final assignments = _db.matchPlayers;
      final roster =
          await (_db.select(assignments)
                ..where((row) => row.matchId.equals(matchId))
                ..orderBy([(row) => OrderingTerm.asc(row.playerSessionId)]))
              .get();
      final teamA = roster.where((row) => row.team == MatchTeam.a);
      final teamB = roster.where((row) => row.team == MatchTeam.b);
      if (teamA.length != 2 ||
          teamB.length != 2 ||
          roster.any((row) => row.isLocked)) {
        throw StateError('The suggestion requires two unlocked teams of two');
      }
      final (current, validation) = await _validateConfirmationLineup(
        sessionId,
        matchId,
        [
          for (final row in [...teamA, ...teamB]) row.playerSessionId,
        ],
      );
      if (current != reviewedLineup) throw StaleManualMatchApproval();
      if (validation.isForbidden || (validation.needsApproval && !approved)) {
        throw StateError(validation.reason);
      }

      await (_db.update(matches)..where((_) => filter)).write(
        const MatchesCompanion(
          status: Value(MatchStatus.confirmed),
          origin: Value(MatchOrigin.confirmed),
        ),
      );
      // The partial unique index rejects a player locked by another match.
      await (_db.update(assignments)
            ..where((row) => row.matchId.equals(matchId)))
          .write(const MatchPlayersCompanion(isLocked: Value(true)));
    },
    eventMatchId: matchId,
  );

  Future<(ManualMatchApproval, MatchValidation)> _validateConfirmationLineup(
    String sessionId,
    String matchId,
    List<String> ids,
  ) async {
    final members = _db.playerSessions;
    final players = _db.players;
    final roster =
        await (_db.select(members).join([
              innerJoin(players, players.id.equalsExp(members.playerId)),
            ])..where(
              members.sessionId.equals(sessionId) &
                  members.id.isIn(ids) &
                  members.removedAt.isNull(),
            ))
            .get();
    if (roster.length != 4 ||
        roster.any((row) => !row.readTable(members).status.isWaiting)) {
      throw StateError(
        'Match $matchId requires four present or waiting players',
      );
    }
    final skills = {
      for (final row in roster)
        row.readTable(members).id: SkillLevel.fromScore(
          row.readTable(players).skillLevel,
        ),
    };
    ManualMatchPlayer player(String id) =>
        (membershipId: id, skill: skills[id]!);
    final snapshot = (await getSchedulingConfigSnapshot(sessionId))!;
    final current = (
      teamA: (player(ids[0]), player(ids[1])),
      teamB: (player(ids[2]), player(ids[3])),
      compatibilityRevision: snapshot.compatibilityRevision,
    );
    return (
      current,
      validateManualMatch(
        [current.teamA.$1.skill, current.teamA.$2.skill],
        [current.teamB.$1.skill, current.teamB.$2.skill],
        matrix: snapshot.config.matrix,
      ),
    );
  }

  /// Starts a previously confirmed doubles match using its stored assignments.
  Future<void> startMatch({
    required String cmdId,
    required String sessionId,
    required String matchId,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.startMatch,
    now,
    () async {
      if (!now.isUtc) {
        throw ArgumentError.value(now, 'now', 'Must be UTC');
      }

      final matches = _db.matches;
      final match =
          await (_db.select(matches)..where(
                (row) =>
                    row.id.equals(matchId) & row.sessionId.equals(sessionId),
              ))
              .getSingleOrNull();
      if (match == null ||
          (match.status != MatchStatus.confirmed &&
              match.status != MatchStatus.ready)) {
        throw StateError('Match $matchId must be confirmed or ready');
      }

      final courtId = match.courtId;
      await _requireOperationalCourt(sessionId, courtId, matchId);

      final assignments = _db.matchPlayers;
      final roster = await (_db.select(
        assignments,
      )..where((row) => row.matchId.equals(matchId))).get();
      // The assignment primary key guarantees distinct members within a match.
      if (roster.length != 4 ||
          roster.where((assignment) => assignment.team == MatchTeam.a).length !=
              2) {
        throw StateError('Match $matchId requires two teams of two');
      }
      final memberIds = roster.map((assignment) => assignment.playerSessionId);
      final members = _db.playerSessions;
      final eligible =
          await (_db.select(members)..where(
                (row) =>
                    row.id.isIn(memberIds) &
                    row.sessionId.equals(sessionId) &
                    row.removedAt.isNull(),
              ))
              .get();
      if (eligible.length != 4 ||
          eligible.any((member) => !member.status.isWaiting)) {
        throw StateError(
          'Match $matchId requires four present or waiting players',
        );
      }

      await (_db.update(matches)..where((row) => row.id.equals(matchId))).write(
        MatchesCompanion(
          status: const Value(MatchStatus.inProgress),
          actualStartAt: Value(now.millisecondsSinceEpoch),
        ),
      );
      await (_db.update(assignments)
            ..where((row) => row.matchId.equals(matchId)))
          .write(const MatchPlayersCompanion(isLocked: Value(true)));
      await (_db.update(members)..where((row) => row.id.isIn(memberIds))).write(
        const PlayerSessionsCompanion(
          status: Value(AttendanceStatus.playing),
          waitingSince: Value(null),
        ),
      );
    },
  );

  /// Freezes the elapsed play time of a running match at [now].
  Future<void> pauseMatch({
    required String cmdId,
    required String sessionId,
    required String matchId,
    required DateTime now,
  }) => _changeMatchPause(cmdId, sessionId, matchId, now, resume: false);

  /// Resumes a paused match at [now], accumulating its closed pause interval.
  Future<void> resumeMatch({
    required String cmdId,
    required String sessionId,
    required String matchId,
    required DateTime now,
  }) => _changeMatchPause(cmdId, sessionId, matchId, now, resume: true);

  Future<void> _changeMatchPause(
    String cmdId,
    String sessionId,
    String matchId,
    DateTime now, {
    required bool resume,
  }) => _runCommand(
    cmdId,
    sessionId,
    resume ? SessionCommandKind.resumeMatch : SessionCommandKind.pauseMatch,
    now,
    () async {
      if (!now.isUtc) {
        throw ArgumentError.value(now, 'now', 'Must be UTC');
      }

      final matches = _db.matches;
      final matchFilter =
          matches.id.equals(matchId) & matches.sessionId.equals(sessionId);
      final match = await (_db.select(
        matches,
      )..where((_) => matchFilter)).getSingleOrNull();
      if (match == null || match.status != MatchStatus.inProgress) {
        throw StateError('Match $matchId must be in progress');
      }

      final pausedAt = match.pausedAt;
      if (resume != (pausedAt != null)) {
        throw StateError(
          resume
              ? 'Match $matchId must be paused'
              : 'Match $matchId must be running',
        );
      }

      final at = now.millisecondsSinceEpoch;
      final start = match.actualStartAt;
      final playUntil = pausedAt ?? at;
      if (start == null ||
          match.actualEndAt != null ||
          playUntil < start ||
          playUntil > at ||
          match.pausedTotalMs < 0 ||
          match.pausedTotalMs > playUntil - start) {
        throw StateError('Match $matchId has invalid pause timestamps');
      }

      await _requireAtOrAfterLatestResume(sessionId, matchId, playUntil);

      await (_db.update(matches)..where((_) => matchFilter)).write(
        MatchesCompanion(
          pausedAt: Value(resume ? null : at),
          pausedTotalMs: resume
              ? Value(match.pausedTotalMs + (at - playUntil))
              : const Value.absent(),
        ),
      );
    },
    eventMatchId: matchId,
  );

  Future<void> _requireAtOrAfterLatestResume(
    String sessionId,
    String matchId,
    int playUntil,
  ) async {
    // Accumulated pause duration cannot establish when the last pause ended.
    final lastResume =
        await (_db.select(_db.sessionEvents)
              ..where(
                (row) =>
                    row.sessionId.equals(sessionId) &
                    row.matchId.equals(matchId) &
                    row.kind.equalsValue(SessionCommandKind.resumeMatch),
              )
              ..orderBy([(row) => OrderingTerm.desc(row.occurredAt)])
              ..limit(1))
            .getSingleOrNull();
    if (lastResume != null && playUntil < lastResume.occurredAt) {
      throw StateError('Match $matchId play cutoff precedes its latest resume');
    }
  }

  /// Completes a live doubles match. The completion event carries the match
  /// ID and end time; its retained match row identifies the freed court.
  Future<void> completeMatch({
    required String cmdId,
    required String sessionId,
    required String matchId,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.completeMatch,
    now,
    () async {
      if (!now.isUtc) {
        throw ArgumentError.value(now, 'now', 'Must be UTC');
      }

      final matches = _db.matches;
      final matchQuery = _db.select(matches)
        ..where(
          (row) => row.id.equals(matchId) & row.sessionId.equals(sessionId),
        );
      final match = await matchQuery.getSingleOrNull();
      if (match == null || match.status != MatchStatus.inProgress) {
        throw StateError('Match $matchId must be in progress');
      }

      final end = now.millisecondsSinceEpoch;
      final start = match.actualStartAt;
      final playUntil = match.pausedAt ?? end;
      final paused = match.pausedTotalMs;
      if (start == null ||
          match.actualEndAt != null ||
          playUntil < start ||
          playUntil > end ||
          paused < 0 ||
          paused > playUntil - start) {
        throw StateError('Match $matchId has invalid completion timestamps');
      }
      await _requireAtOrAfterLatestResume(sessionId, matchId, playUntil);

      final assignments = _db.matchPlayers;
      final roster = await (_db.select(
        assignments,
      )..where((row) => row.matchId.equals(matchId))).get();
      if (roster.length != 4 ||
          roster.where((row) => row.team == MatchTeam.a).length != 2 ||
          roster.any((row) => !row.isLocked)) {
        throw StateError('Match $matchId requires two locked teams of two');
      }
      final memberIds = roster.map((row) => row.playerSessionId);
      final members = _db.playerSessions;
      final inMatch =
          members.id.isIn(memberIds) & members.sessionId.equals(sessionId);
      if ((await (_db.select(members)..where((_) => inMatch)).get()).length !=
          4) {
        throw StateError(
          'Match $matchId requires four members of session $sessionId',
        );
      }

      await (_db.update(matches)..where((row) => row.id.equals(matchId))).write(
        MatchesCompanion(
          status: const Value(MatchStatus.completed),
          actualEndAt: Value(end),
          playedDurationMs: Value(playUntil - start - paused),
          pausedAt: const Value(null),
          pausedTotalMs: Value(paused + (end - playUntil)),
        ),
      );
      await _db.batch((batch) {
        batch.insertAll(_db.playerGameHistory, [
          for (final assignment in roster)
            PlayerGameHistoryCompanion.insert(
              matchId: matchId,
              playerSessionId: assignment.playerSessionId,
              team: assignment.team,
            ),
        ]);
      });
      await (_db.update(assignments)
            ..where((row) => row.matchId.equals(matchId)))
          .write(const MatchPlayersCompanion(isLocked: Value(false)));
      // Preserve attendance changes recorded while the match was in progress.
      await (_db.update(members)..where(
            (row) => inMatch & row.status.equalsValue(AttendanceStatus.playing),
          ))
          .write(
            PlayerSessionsCompanion(
              status: const Value(AttendanceStatus.waiting),
              waitingSince: Value(end),
            ),
          );
    },
    eventMatchId: matchId,
  );

  /// Cancels a confirmed, ready, or live match and retains its teams for audit.
  Future<void> cancelMatch({
    required String cmdId,
    required String sessionId,
    required String matchId,
    required DateTime now,
  }) => _runCommand(
    cmdId,
    sessionId,
    SessionCommandKind.cancelMatch,
    now,
    () async {
      if (!now.isUtc) {
        throw ArgumentError.value(now, 'now', 'Must be UTC');
      }

      final matches = _db.matches;
      final matchFilter =
          matches.id.equals(matchId) & matches.sessionId.equals(sessionId);
      final match = await (_db.select(
        matches,
      )..where((_) => matchFilter)).getSingleOrNull();
      if (match == null ||
          (match.status != MatchStatus.confirmed &&
              match.status != MatchStatus.ready &&
              match.status != MatchStatus.inProgress)) {
        throw StateError(
          'Match $matchId must be confirmed, ready, or in progress',
        );
      }

      final at = now.millisecondsSinceEpoch;
      final isLive = match.status == MatchStatus.inProgress;
      final assignments = _db.matchPlayers;
      final inMatch = assignments.matchId.equals(matchId);
      var pausedTotal = match.pausedTotalMs;
      if (isLive) {
        final start = match.actualStartAt;
        final playUntil = match.pausedAt ?? at;
        if (start == null ||
            match.actualEndAt != null ||
            playUntil < start ||
            playUntil > at ||
            pausedTotal > playUntil - start) {
          throw StateError(
            'Match $matchId has invalid cancellation timestamps',
          );
        }
        await _requireAtOrAfterLatestResume(sessionId, matchId, playUntil);
        pausedTotal += at - playUntil;

        // Only this match's locked players can be released from play.
        final lockedMembers = _db.selectOnly(assignments)
          ..addColumns([assignments.playerSessionId])
          ..where(inMatch & assignments.isLocked.equals(true));
        await (_db.update(_db.playerSessions)..where(
              (row) =>
                  row.id.isInQuery(lockedMembers) &
                  row.sessionId.equals(sessionId) &
                  row.removedAt.isNull() &
                  row.status.equalsValue(AttendanceStatus.playing),
            ))
            .write(
              PlayerSessionsCompanion(
                status: const Value(AttendanceStatus.waiting),
                waitingSince: Value(at),
              ),
            );
      }

      await (_db.update(matches)..where((_) => matchFilter)).write(
        MatchesCompanion(
          status: const Value(MatchStatus.cancelled),
          actualEndAt: isLive ? Value(at) : const Value.absent(),
          pausedAt: isLive ? const Value(null) : const Value.absent(),
          pausedTotalMs: Value(pausedTotal),
        ),
      );
      await (_db.update(assignments)..where((_) => inMatch)).write(
        const MatchPlayersCompanion(isLocked: Value(false)),
      );
    },
    eventMatchId: matchId,
  );

  SimpleSelectStatement<$SessionsTable, Session> _session(String id) =>
      _db.select(_db.sessions)
        ..where((row) => row.id.equals(id) & row.deletedAt.isNull());

  Future<void> _requireOperationalCourt(
    String sessionId,
    String? courtId,
    String matchId,
  ) async {
    final court = courtId == null
        ? null
        : await (_db.select(_db.courts)..where(
                (row) =>
                    row.id.equals(courtId) & row.sessionId.equals(sessionId),
              ))
              .getSingleOrNull();
    if (court == null || !court.isOperational) {
      throw StateError('Match $matchId requires an operational court');
    }
  }

  Future<void> _writeSession(String id, SessionsCompanion changes) async {
    await (_db.update(
      _db.sessions,
    )..where((row) => row.id.equals(id))).write(changes);
  }

  Future<PlayerSession> _requireMember(String sessionId, String id) async {
    final row =
        await (_db.select(_db.playerSessions)..where(
              (row) =>
                  row.sessionId.equals(sessionId) &
                  row.id.equals(id) &
                  row.removedAt.isNull(),
            ))
            .getSingleOrNull();
    if (row == null) {
      throw StateError('Membership $id is missing from session $sessionId');
    }
    return row;
  }

  Future<void> _writeMember(
    String sessionId,
    String id,
    PlayerSessionsCompanion changes,
  ) async {
    await (_db.update(_db.playerSessions)
          ..where((row) => row.sessionId.equals(sessionId) & row.id.equals(id)))
        .write(changes);
  }

  Future<void> _runCommand(
    String cmdId,
    String sessionId,
    SessionCommandKind kind,
    DateTime now,
    Future<void> Function() action, {
    String? eventMatchId,
  }) => _db.transaction(() async {
    if (!await claimCommand(_db, cmdId)) return;

    if (kind != SessionCommandKind.createSession) {
      final session = await _session(sessionId).getSingleOrNull();
      if (session == null) {
        throw StateError('Session $sessionId does not exist');
      }
      if (kind == SessionCommandKind.startSession &&
          session.status != SessionStatus.planned) {
        throw StateError('Only a planned session can be started');
      }
      if (kind == SessionCommandKind.addCourt &&
          session.status == SessionStatus.ended) {
        throw StateError('Session $sessionId has ended');
      }
      if ((kind == SessionCommandKind.startMatch ||
              kind == SessionCommandKind.confirmManualMatch ||
              kind == SessionCommandKind.confirmSuggestion) &&
          session.status != SessionStatus.active) {
        throw StateError('Session $sessionId is not active');
      }
      await action();
      await _writeSession(
        sessionId,
        SessionsCompanion(version: Value(session.version + 1)),
      );
    } else {
      await action();
    }

    await _db
        .into(_db.sessionEvents)
        .insert(
          SessionEventsCompanion.insert(
            cmdId: cmdId,
            sessionId: sessionId,
            kind: kind,
            occurredAt: now.millisecondsSinceEpoch,
            matchId: Value.absentIfNull(eventMatchId),
          ),
        );
  });

  SessionsCompanion _details(SessionDetails details) => SessionsCompanion(
    name: Value(details.name),
    status: Value(details.status),
    plannedStartAt: Value(details.plannedStartAt.millisecondsSinceEpoch),
    plannedEndAt: Value(details.plannedEndAt.millisecondsSinceEpoch),
    actualStartAt: Value(details.actualStartAt?.millisecondsSinceEpoch),
    actualEndAt: Value(details.actualEndAt?.millisecondsSinceEpoch),
    defaultMatchDurationMinutes: Value(details.defaultMatchDurationMinutes),
  );

  PlayerSessionsCompanion _expectedTimes(
    DateTime? arrival,
    DateTime? departure,
  ) => PlayerSessionsCompanion(
    expectedArrivalAt: Value(arrival?.millisecondsSinceEpoch),
    expectedDepartureAt: Value(departure?.millisecondsSinceEpoch),
  );
}

class _PlayerHistory {
  int completedGames = 0;
  int consecutiveGames = 0;
  int playedMs = 0;
  int? lastGameIndex;
  final teammateCounts = <String, int>{};
  final opponentCounts = <String, int>{};
}
