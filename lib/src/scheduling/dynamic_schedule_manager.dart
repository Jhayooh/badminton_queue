import '../events/session_event.dart';
import '../models/session_state.dart';
import '../models/skill.dart';
import '../rules/skill_compatibility_validator.dart';
import '../scoring/fairness_scoring_engine.dart';
import 'matchup_generator.dart';
import 'schedule_plan.dart';
import 'scheduling_config.dart';

class _Slot {
  _Slot(this.courtId, this.number, this.depth, this.start, this.freeNow);
  final String courtId;
  final int number;
  final int depth;
  final DateTime start;
  final bool freeNow;
  String get key => '$courtId:$depth';
}

class _Pick {
  _Pick(this.slot, this.candidate);
  final _Slot slot;
  final Candidate candidate;
}

class _Beam {
  _Beam(this.used, this.picks, this.cost);
  final Set<String> used;
  final List<_Pick> picks;
  final double cost;

  _Beam extend(_Slot s, Candidate c) => _Beam(
        {...used, ...c.teamA.map((p) => p.id), ...c.teamB.map((p) => p.id)},
        [...picks, _Pick(s, c)],
        cost + c.cost,
      );

  String get sig => picks.map((p) => p.candidate.key).join(';');
}

/// Pure, deterministic, event-scoped rescheduler.
/// Never touches completed, in-progress, locked or non-auto matches.
class DynamicScheduleManager {
  const DynamicScheduleManager();

  SchedulePlan reschedule(
    SessionState state,
    SessionEvent event,
    SchedulingConfig cfg,
    DateTime now,
  ) {
    final byId = {for (final p in state.players) p.id: p};
    final autos = state.matches.where((m) => m.isAutoSuggestion).toList();
    Set<String> idsOf(Iterable<Match> ms) => ms.map((m) => m.id).toSet();

    // 1. Scope: which auto suggestions get regenerated.
    final dropIds = switch (event) {
      InitialSchedule() ||
      PlayerArrived() ||
      PlayerReturned() ||
      CourtsChanged() ||
      ManualChange() =>
        idsOf(autos),
      PlayerUnavailable(:final playerId) ||
      ExpectedDepartureChanged(:final playerId) =>
        idsOf(autos.where((m) => m.playerIds.contains(playerId))),
      CourtFreed(:final courtId) =>
        idsOf(autos.where((m) => m.courtId == courtId)),
    };
    final dropped = autos.where((m) => dropIds.contains(m.id)).toList();

    // 2. Pool: available players not in any surviving open match.
    final blocked = <String>{
      for (final m in state.matches)
        if (m.isOpen && !dropIds.contains(m.id)) ...m.playerIds,
    };
    final pool = state.players
        .where((p) => p.isAvailable && !blocked.contains(p.id))
        .toList();

    final scoring = FairnessScoringEngine(
        state.players.where((p) => p.inSession), now, cfg);
    final generator = MatchupGenerator(cfg);
    final validator = SkillCompatibilityValidator(cfg.matrix);
    final duration = state.defaultMatchDuration;

    // 3. Slots: open queue depths per operational court.
    final slots = <_Slot>[];
    for (final court in state.courts.where((c) => c.isOperational)) {
      final onCourt =
          state.matches.where((m) => m.courtId == court.id && m.isOpen).toList();
      final active = onCourt.where((m) => m.isActive).firstOrNull;
      final occupied = onCourt
          .where((m) => !m.isActive && !dropIds.contains(m.id))
          .map((m) => m.queuePosition)
          .toSet();
      var base = now;
      if (active != null && active.actualStart != null) {
        final end = active.actualStart!
            .add(Duration(seconds: active.expectedDurationSec));
        if (end.isAfter(now)) base = end; // overtime => free "now"
      }
      var depth = 0, added = 0;
      while (added < cfg.lookahead) {
        if (!occupied.contains(depth)) {
          slots.add(_Slot(court.id, court.number, depth,
              base.add(duration * depth), active == null));
          added++;
        }
        depth++;
      }
    }
    slots.sort((a, b) {
      var c = a.depth.compareTo(b.depth);
      if (c == 0) c = (a.freeNow ? 0 : 1).compareTo(b.freeNow ? 0 : 1);
      return c != 0 ? c : a.number.compareTo(b.number);
    });

    // 4-7. Beam search over slots (hard filter + scoring inside generator).
    final oldKeyBySlot = {
      for (final m in dropped) '${m.courtId}:${m.queuePosition}': m.key,
    };
    var beams = [_Beam({}, [], 0)];
    for (final slot in slots) {
      final next = <_Beam>[];
      for (final b in beams) {
        final remaining = pool.where((p) => !b.used.contains(p.id)).toList();
        final cands = generator.generate(
          pool: remaining,
          scoring: scoring,
          matchEnd: slot.start.add(duration),
          preferKey: oldKeyBySlot[slot.key],
        );
        if (cands.isEmpty) {
          next.add(b);
          continue;
        }
        for (final c in cands.take(cfg.beamWidth)) {
          next.add(b.extend(slot, c));
        }
      }
      next.sort((a, b) {
        var c = b.picks.length.compareTo(a.picks.length);
        if (c == 0) c = a.cost.compareTo(b.cost);
        return c != 0 ? c : a.sig.compareTo(b.sig);
      });
      beams = next.take(cfg.beamWidth).toList();
    }
    final best = beams.first;

    // 8. Diff: unchanged suggestions are neither removed nor rewritten.
    final pickBySlot = {for (final p in best.picks) p.slot.key: p};
    final unchangedSlots = <String>{};
    final removals = <String>[];
    for (final m in dropped) {
      final slotKey = '${m.courtId}:${m.queuePosition}';
      if (pickBySlot[slotKey]?.candidate.key == m.key) {
        unchangedSlots.add(slotKey);
      } else {
        removals.add(m.id);
      }
    }
    final upserts = <MatchProposal>[];
    for (final p in best.picks) {
      if (unchangedSlots.contains(p.slot.key)) continue;
      final c = p.candidate;
      final end = p.slot.start.add(duration);
      final warnings = <String>[
        if (c.verdict.name == 'needsApproval')
          'Organizer approval needed for this skill combination.',
        for (final pl in [...c.teamA, ...c.teamB])
          if (scoring.atRisk(pl, end))
            '${pl.name} may need to leave before this match ends.',
      ];
      upserts.add(MatchProposal(
        courtId: p.slot.courtId,
        queuePosition: p.slot.depth,
        teamA: c.teamA.map((x) => x.id).toList(),
        teamB: c.teamB.map((x) => x.id).toList(),
        verdict: c.verdict,
        cost: c.cost,
        warnings: warnings,
      ));
    }

    // Flags on protected matches (never edited, only flagged).
    final flags = <PlanFlag>[];
    if (event is PlayerUnavailable) {
      final who = byId[event.playerId];
      for (final m in state.matches
          .where((m) => m.isLocked && m.playerIds.contains(event.playerId))) {
        if (m.isActive) {
          if (who != null && who.status != PlayerStatus.leavingAfterMatch) {
            flags.add(PlanFlag(
              kind: PlanFlagKind.activeMatchPlayerUnavailable,
              matchId: m.id,
              playerId: event.playerId,
              message: '${who.name} is in an active match: '
                  'finish the match or leave now?',
            ));
          }
        } else {
          flags.add(PlanFlag(
            kind: PlanFlagKind.lockedMatchPlayerUnavailable,
            matchId: m.id,
            playerId: event.playerId,
            message: 'A confirmed match has an unavailable player.',
            replacementPlayerId:
                _replacement(m, event.playerId, pool, byId, scoring, validator),
          ));
        }
      }
    }

    // 9. Explanations when slots cannot be filled.
    final explanations = <String>[];
    if (slots.isEmpty) explanations.add('No operational court has an open slot.');
    final filled = best.picks.map((p) => p.slot.key).toSet();
    final unfilled = slots.where((s) => s.depth == 0 && !filled.contains(s.key));
    if (unfilled.isNotEmpty) {
      final left = pool.length - best.used.length;
      explanations.add(left < 4
          ? 'Only $left available player(s) left for ${unfilled.length} open '
              'court slot(s); 4 are needed per match.'
          : 'No skill-compatible matchup exists among the $left remaining '
              'players. Wait for more arrivals, relax the compatibility '
              'rules, or create a manual matchup.');
    }

    return SchedulePlan(
      upserts: upserts,
      removals: removals,
      flags: flags,
      explanations: explanations,
    );
  }

  String? _replacement(
    Match m,
    String leaving,
    List<PlayerInfo> pool,
    Map<String, PlayerInfo> byId,
    FairnessScoringEngine scoring,
    SkillCompatibilityValidator validator,
  ) {
    final sorted = [...pool]..sort((a, b) {
        final c = scoring.priority(b).compareTo(scoring.priority(a));
        return c != 0 ? c : a.id.compareTo(b.id);
      });
    for (final cand in sorted) {
      if (cand.id == leaving || m.playerIds.contains(cand.id)) continue;
      List<String> swap(List<String> t) =>
          [for (final id in t) id == leaving ? cand.id : id];
      final ta = swap(m.teamA), tb = swap(m.teamB);
      final v = validator.validate(
        Team(byId[ta[0]]!.skill, byId[ta[1]]!.skill),
        Team(byId[tb[0]]!.skill, byId[tb[1]]!.skill),
      );
      if (!v.isForbidden) return cand.id;
    }
    return null;
  }
}
