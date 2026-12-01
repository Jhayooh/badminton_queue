enum SkillLevel {
  beginner(1),
  lowIntermediate(2),
  highIntermediate(3),
  advanced(4);

  const SkillLevel(this.score);
  final int score;

  static SkillLevel fromScore(int s) =>
      values.firstWhere((v) => v.score == s);
}

/// Two-player team. Players are stored sorted by skill, so (1,3) == (3,1).
class Team {
  Team(SkillLevel x, SkillLevel y)
      : a = x.score <= y.score ? x : y,
        b = x.score <= y.score ? y : x;

  factory Team.parse(String key) {
    final p = key.split('-');
    return Team(
        SkillLevel.fromScore(int.parse(p[0])), SkillLevel.fromScore(int.parse(p[1])));
  }

  final SkillLevel a;
  final SkillLevel b;

  int get strength => a.score + b.score;
  int get gap => b.score - a.score;
  String get key => '${a.score}-${b.score}';

  @override
  bool operator ==(Object other) => other is Team && other.key == key;

  @override
  int get hashCode => key.hashCode;

  @override
  String toString() => 'Team($key)';
}
