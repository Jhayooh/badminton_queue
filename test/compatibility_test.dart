import 'package:badminton_queue/badminton_queue.dart';
import 'package:test/test.dart';

Team t(int x, int y) => Team(SkillLevel.fromScore(x), SkillLevel.fromScore(y));

void main() {
  final v = SkillCompatibilityValidator(CompatibilityMatrix.seed());

  test('Rule 1: same level vs same level allowed', () {
    for (var l = 1; l <= 4; l++) {
      expect(v.validate(t(l, l), t(l, l)).isAllowed, isTrue);
    }
  });

  test('Rule 2: same mixed type allowed, order irrelevant', () {
    expect(v.validate(t(1, 2), t(2, 1)).isAllowed, isTrue);
    expect(v.validate(t(2, 3), t(3, 2)).isAllowed, isTrue);
  });

  test('Rule 3: (1,3) vs (2,2) approved exception, both directions', () {
    expect(v.validate(t(1, 3), t(2, 2)).isAllowed, isTrue);
    expect(v.validate(t(2, 2), t(1, 3)).isAllowed, isTrue);
  });

  test('equal totals alone are not enough', () {
    // (2,4)=6 vs (3,3)=6: not an approved combination.
    final r = v.validate(t(2, 4), t(3, 3));
    expect(r.isAllowed, isFalse);
    expect(r.needsApproval, isTrue);
  });

  test('beginner+advanced team is forbidden even vs equal total', () {
    expect(v.validate(t(1, 4), t(2, 3)).isForbidden, isTrue);
  });

  test('large strength gap is forbidden', () {
    expect(v.validate(t(1, 1), t(4, 4)).isForbidden, isTrue);
    expect(v.validate(t(1, 1), t(3, 3)).isForbidden, isTrue);
  });

  test('exactly two players per team', () {
    final r = v.validatePlayers([SkillLevel.beginner], [SkillLevel.beginner]);
    expect(r.isForbidden, isTrue);
  });

  test('matrix JSON round-trip preserves behavior', () {
    final m = CompatibilityMatrix.fromJson(CompatibilityMatrix.seed().toJson());
    expect(m.evaluate(t(1, 3), t(2, 2)), Verdict.allowed);
    expect(m.evaluate(t(2, 4), t(3, 3)), Verdict.needsApproval);
  });

  test('custom rule can forbid a seeded exception', () {
    final seed = CompatibilityMatrix.seed();
    final m = CompatibilityMatrix(
      allowedTeamTypes: seed.allowedTeamTypes,
      rules: [const MatchupRule('1-3', '2-2', Verdict.forbidden)],
    );
    expect(m.evaluate(t(1, 3), t(2, 2)), Verdict.forbidden);
  });
}
