import 'dart:ui';

/// Decorative court coordinates in metres, in roster order within each team.
enum RallyPlayer {
  a1(Offset(2, 1.2), true, 1, 2.40),
  a2(Offset(4.55, 4.55), true, 1, 1.10),
  b1(Offset(8.65, 1.60), false, -1, 1.56),
  b2(Offset(12.65, 4.75), false, -1, 2.42);

  const RallyPlayer(this.feet, this.teamA, this.reach, this.contactHeight);

  final Offset feet;
  final bool teamA;
  final double reach;
  final double contactHeight;

  Offset get contact => feet.translate(teamA ? .49 : -.49, reach * .92);
}

/// Samples the four flights from a single repeating animation phase.
abstract final class CourtRally {
  static const duration = Duration(milliseconds: 5210);
  static const _shots = [
    (
      from: RallyPlayer.a1,
      to: RallyPlayer.b2,
      start: 0,
      end: 1950,
      lift: 1.65,
      ease: .20,
    ),
    (
      from: RallyPlayer.b2,
      to: RallyPlayer.a2,
      start: 1950,
      end: 2670,
      lift: .30,
      ease: .10,
    ),
    (
      from: RallyPlayer.a2,
      to: RallyPlayer.b1,
      start: 2670,
      end: 3890,
      lift: 1.54,
      ease: .16,
    ),
    (
      from: RallyPlayer.b1,
      to: RallyPlayer.a1,
      start: 3890,
      end: 5210,
      lift: 1.44,
      ease: .13,
    ),
  ];

  static double _time(double phase) => (phase % 1) * duration.inMilliseconds;

  static ({Offset ground, double height, RallyPlayer from, RallyPlayer to})
  shuttle(double phase) {
    final time = _time(phase);
    final shot = _shots.firstWhere((shot) => time < shot.end);
    final u = (time - shot.start) / (shot.end - shot.start);
    final p = u + shot.ease * u * (1 - u);
    return (
      from: shot.from,
      to: shot.to,
      ground: Offset.lerp(shot.from.contact, shot.to.contact, p)!,
      height:
          lerpDouble(shot.from.contactHeight, shot.to.contactHeight, p)! +
          4 * shot.lift * p * (1 - p),
    );
  }

  static double extension(RallyPlayer player, double phase) {
    final start = _shots.firstWhere((shot) => shot.from == player).start;
    final half = duration.inMilliseconds / 2;
    final offset = (_time(phase) - start + half) % (2 * half) - half;
    final stroke = (1 - offset.abs() / (offset < 0 ? 360 : 420)).clamp(
      0.0,
      1.0,
    );
    return stroke * stroke * (3 - 2 * stroke);
  }

  static Offset racketHead(
    RallyPlayer player,
    double phase,
    Offset ready,
    Offset contact,
  ) => Offset.lerp(ready, contact, extension(player, phase))!;
}
