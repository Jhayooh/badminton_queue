// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../domain/session_dashboard_provider.dart';
import 'court_fallback.dart';

class DashboardCourt extends StatefulWidget {
  const DashboardCourt({super.key, required this.court});

  final CourtDashboard court;

  @override
  State<DashboardCourt> createState() => _DashboardCourtState();
}

class _DashboardCourtState extends State<DashboardCourt> {
  bool _show2D = false;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final supportsIllustration =
          constraints.maxWidth >= 320 &&
          MediaQuery.textScalerOf(context).scale(14) <= 17.5;
      final court = widget.court;
      if (!supportsIllustration) return CourtFallback(court: court);

      final action = TextButton(
        onPressed: () => setState(() => _show2D = !_show2D),
        child: Text(_show2D ? 'Show isometric view' : 'Show 2D view'),
      );
      if (_show2D) return CourtFallback(court: court, viewAction: action);

      return CourtSummary(
        court: court,
        viewAction: action,
        illustration: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: IsometricCourt(court: court),
        ),
      );
    },
  );
}

const _sceneWidth = 800.0;
const _sceneHeight = 385.0;
const _ivory = Color(0xfff5f3e6);
const _charcoal = Color(0xff171918);
const _aqua = Color(0xff86e3d3);
const _lavender = Color(0xffd2b2ff);
const _teamA = [Offset(2, 1.2), Offset(4.55, 4.55)];
const _teamB = [Offset(8.65, 1.6), Offset(12.65, 4.75)];

Offset _project(double x, double y, [double z = 0]) =>
    Offset(25 + 48 * x + 17 * y, 237 - 12.5 * x + 17 * y - 49 * z);

/// The card summary supplies the semantic equivalent of the illustration.
class IsometricCourt extends StatelessWidget {
  const IsometricCourt({super.key, required this.court});

  final CourtDashboard court;

  @override
  Widget build(BuildContext context) {
    final a = court.activeMatch == null
        ? const <CourtPlayer>[]
        : court.teamAPlayers.take(_teamA.length).toList();
    final b = court.activeMatch == null
        ? const <CourtPlayer>[]
        : court.teamBPlayers.take(_teamB.length).toList();
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: _sceneWidth / _sceneHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scale = constraints.maxWidth / _sceneWidth;
              final labelWidth = constraints.maxWidth * .2;

              Widget label(CourtPlayer player, Offset slot, bool teamA) {
                final feet = _project(slot.dx, slot.dy) * scale;
                final color = teamA ? _aqua : _lavender;
                return Positioned(
                  key: ValueKey(player.id),
                  left: (feet.dx - labelWidth / 2).clamp(
                    0.0,
                    constraints.maxWidth - labelWidth,
                  ),
                  bottom: constraints.maxHeight - feet.dy + 93 * scale,
                  width: labelWidth,
                  child: Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: _charcoal,
                        border: Border.all(color: color),
                        borderRadius: BorderRadius.circular(teamA ? 14 : 4),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Text(
                          player.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: color,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }

              return Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    child: CustomPaint(
                      painter: _CourtPainter(a.length, b.length),
                    ),
                  ),
                  for (var i = 0; i < a.length; i++)
                    label(a[i], _teamA[i], true),
                  for (var i = 0; i < b.length; i++)
                    label(b[i], _teamB[i], false),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CourtPainter extends CustomPainter {
  const _CourtPainter(this.teamACount, this.teamBCount);

  final int teamACount;
  final int teamBCount;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _sceneWidth, size.height / _sceneHeight);
    final scene = Offset.zero & const Size(_sceneWidth, _sceneHeight);
    canvas.drawRect(
      scene,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, .4),
          radius: .75,
          colors: [Color(0xff353d29), _charcoal],
        ).createShader(scene),
    );
    _floor(canvas);
    for (var i = teamBCount - 1; i >= 0; i--) {
      _player(canvas, _teamB[i], teamA: false, rear: i == 1);
    }
    _net(canvas);
    for (var i = 0; i < teamACount; i++) {
      _player(canvas, _teamA[i], teamA: true, rear: i == 0);
    }
    canvas.restore();
  }

  void _floor(Canvas canvas) {
    final corners = [
      const Offset(-.32, -.32),
      const Offset(13.72, -.32),
      const Offset(13.72, 6.42),
      const Offset(-.32, 6.42),
    ];
    final top = [for (final p in corners) _project(p.dx, p.dy)];
    final base = [for (final p in corners) _project(p.dx, p.dy, -.26)];
    canvas.drawShadow(_polygon(base), Colors.black, 10, false);
    canvas.drawPath(
      _polygon([top[0], top[3], base[3], base[0]]),
      Paint()..color = const Color(0xff343b1f),
    );
    canvas.drawPath(
      _polygon([top[3], top[2], base[2], base[3]]),
      Paint()..color = const Color(0xff424a23),
    );
    final surface = _polygon(top);
    canvas.drawPath(
      surface,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xff515e2d), Color(0xff65743a), Color(0xff505e2b)],
        ).createShader(surface.getBounds()),
    );

    // BWF doubles markings in metres, with inset singles sidelines.
    for (final y in [0.0, .46, 5.64, 6.1]) {
      _line(canvas, _project(0, y), _project(13.4, y), _ivory, 2);
    }
    for (final x in [0.0, .76, 4.72, 8.68, 12.64, 13.4]) {
      _line(canvas, _project(x, 0), _project(x, 6.1), _ivory, 2);
    }
    _line(canvas, _project(0, 3.05), _project(4.72, 3.05), _ivory, 2);
    _line(canvas, _project(8.68, 3.05), _project(13.4, 3.05), _ivory, 2);
  }

  void _net(Canvas canvas) {
    Offset at(double y, [double drop = 0]) {
      final distance = 2 * y / 6.1 - 1;
      return _project(6.7, y, 1.524 + .026 * distance * distance - drop);
    }

    canvas.drawPath(
      _polygon([at(0), at(6.1), at(6.1, .76), at(0, .76)]),
      Paint()..color = const Color(0x60121c16),
    );
    const mesh = Color(0x80afc1aa);
    for (var i = 0; i <= 32; i++) {
      final y = 6.1 * i / 32;
      _line(canvas, at(y), at(y, .76), mesh, .8);
    }
    for (var row = 0; row <= 6; row++) {
      final drop = .76 * row / 6;
      for (var i = 0; i < 8; i++) {
        _line(
          canvas,
          at(6.1 * i / 8, drop),
          at(6.1 * (i + 1) / 8, drop),
          row == 0 ? _ivory : mesh,
          row == 0 ? 3 : .8,
        );
      }
    }
    for (final y in [0.0, 6.1]) {
      _line(canvas, _project(6.7, y), at(y), _ivory, 5);
    }
  }

  void _player(
    Canvas canvas,
    Offset slot, {
    required bool teamA,
    required bool rear,
  }) {
    final feet = _project(slot.dx, slot.dy);
    final shirt = teamA ? _aqua : _lavender;
    final shade = teamA ? const Color(0xff37a997) : const Color(0xff9b74cf);
    final shorts = teamA ? const Color(0xff1a3531) : const Color(0xff362b4c);
    final skin = rear ? const Color(0xffb88160) : const Color(0xffdca37c);

    canvas.save();
    canvas.translate(feet.dx, feet.dy);
    _oval(canvas, const Offset(6, 1), 43, 11, const Color(0xba232c1d));
    if (!teamA) canvas.scale(-1, 1);
    final crouch = rear ? 0.0 : 5.0;
    canvas.translate(0, crouch);

    void limb(Offset a, Offset b, Color color, double width) =>
        _line(canvas, a, b, color, width);

    final backFoot = Offset(-16, -4 - crouch);
    final frontFoot = Offset(18, -4 - crouch);
    limb(const Offset(-6, -38), const Offset(-11, -21), shorts, 11);
    limb(const Offset(6, -38), const Offset(13, -22), shorts, 11);
    limb(const Offset(-11, -21), backFoot, skin, 6);
    limb(const Offset(13, -22), frontFoot, skin, 7);
    limb(backFoot.translate(1, -4), backFoot, _ivory, 6);
    limb(frontFoot.translate(-1, -4), frontFoot, _ivory, 6);
    limb(backFoot.translate(-4, 1), backFoot.translate(4, 1), _ivory, 5);
    limb(frontFoot, frontFoot.translate(7, 0), _ivory, 5);

    const freeElbow = Offset(-16, -52);
    limb(const Offset(-9, -64), freeElbow, skin, 6);
    limb(freeElbow, const Offset(-23, -56), skin, 5);
    limb(const Offset(-8, -64), const Offset(-12, -59), shade, 9);
    canvas.drawPath(
      _polygon(const [
        Offset(-10, -67),
        Offset(10, -66),
        Offset(7, -38),
        Offset(-7, -38),
      ]),
      Paint()..color = shade,
    );
    canvas.drawPath(
      _polygon(const [
        Offset(-9, -66),
        Offset(6, -65),
        Offset(2, -40),
        Offset(-7, -39),
      ]),
      Paint()..color = shirt,
    );
    limb(const Offset(2, -76), const Offset(2, -67), skin, 5);
    _oval(canvas, const Offset(2, -80), 12, 15, skin);
    _oval(canvas, const Offset(1, -84), 11, 8, const Color(0xff28231f));

    final elbow = rear && teamA ? const Offset(18, -74) : const Offset(14, -54);
    final hand = rear && teamA ? const Offset(25, -84) : const Offset(24, -62);
    final racket = rear && teamA
        ? const Offset(36, -98)
        : const Offset(42, -66);
    const shoulder = Offset(9, -63);
    limb(shoulder, elbow, skin, 6);
    limb(elbow, hand, skin, 5);
    limb(shoulder, Offset.lerp(shoulder, elbow, .5)!, shirt, 9);
    limb(hand, racket, _ivory, 2);
    canvas.translate(racket.dx, racket.dy);
    canvas.rotate((racket - hand).direction);
    _oval(canvas, Offset.zero, 17, 10, const Color(0xffd7e3ce));
    _oval(canvas, Offset.zero, 13, 6, const Color(0xff354233));
    limb(const Offset(-5, 0), const Offset(5, 0), meshString, 1);
    limb(const Offset(0, -3), const Offset(0, 3), meshString, 1);
    canvas.restore();
  }

  static const meshString = Color(0xffb6c8af);

  @override
  bool shouldRepaint(_CourtPainter oldDelegate) =>
      teamACount != oldDelegate.teamACount ||
      teamBCount != oldDelegate.teamBCount;
}

Path _polygon(List<Offset> points) => Path()..addPolygon(points, true);

void _line(Canvas canvas, Offset a, Offset b, Color color, double width) {
  canvas.drawLine(
    a,
    b,
    Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round,
  );
}

void _oval(
  Canvas canvas,
  Offset center,
  double width,
  double height,
  Color color,
) {
  canvas.drawOval(
    Rect.fromCenter(center: center, width: width, height: height),
    Paint()..color = color,
  );
}
