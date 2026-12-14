// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../domain/session_dashboard_provider.dart';
import 'court_fallback.dart';
import 'court_rally.dart';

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
const _sceneHeight = 409.0;
const _ivory = Color(0xfff5f3e6);
const _charcoal = Color(0xff171918);
const _aqua = Color(0xff86e3d3);
const _lavender = Color(0xffd2b2ff);
const _teamA = [RallyPlayer.a1, RallyPlayer.a2];
const _teamB = [RallyPlayer.b1, RallyPlayer.b2];

Offset _project(double x, double y, [double z = 0]) =>
    Offset(25 + 48 * x + 17 * y, 261 - 12.5 * x + 17 * y - 49 * z);

/// The card summary supplies the semantic equivalent of the illustration.
class IsometricCourt extends StatefulWidget {
  const IsometricCourt({super.key, required this.court});

  final CourtDashboard court;

  @override
  State<IsometricCourt> createState() => _IsometricCourtState();
}

class _IsometricCourtState extends State<IsometricCourt>
    with SingleTickerProviderStateMixin {
  late final _rally = AnimationController(
    vsync: this,
    duration: CourtRally.duration,
  );
  late final AppLifecycleListener _lifecycle;
  ScrollPosition? _scrollPosition;
  bool _intersectsViewport = true;
  bool _viewportCheckPending = false;
  bool _visible = false;
  bool _reduceMotion = false;

  bool get _hasDoubles =>
      widget.court.activeMatch != null &&
      widget.court.teamAPlayers.length == _teamA.length &&
      widget.court.teamBPlayers.length == _teamB.length;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: (_) => _updatePlayback());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A window resize can change the vertical clip without resizing the art.
    MediaQuery.sizeOf(context);
    final position = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (_scrollPosition != position) {
      _scrollPosition?.removeListener(_scheduleViewportCheck);
      _scrollPosition = position;
      _intersectsViewport = position == null;
      position?.addListener(_scheduleViewportCheck);
    }
    final routeIsCurrent = ModalRoute.isCurrentOf(context) ?? true;
    final tickerEnabled = TickerMode.valuesOf(context).enabled;
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _visible = routeIsCurrent && tickerEnabled && !_reduceMotion;
    _scheduleViewportCheck();
    _updatePlayback();
  }

  @override
  void didUpdateWidget(covariant IsometricCourt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.court.activeMatch?.id != widget.court.activeMatch?.id) {
      _rally.reset();
    }
    _scheduleViewportCheck();
    _updatePlayback();
  }

  void _scheduleViewportCheck() {
    if (_viewportCheckPending) return;
    _viewportCheckPending = true;
    // Scroll offsets can change before layout and paint update the transform.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewportCheckPending = false;
      if (!mounted) return;

      final box = context.findRenderObject()! as RenderBox;
      final viewport = _scrollPosition == null
          ? null
          : RenderAbstractViewport.maybeOf(box);
      if (viewport == null) {
        _intersectsViewport = true;
      } else {
        final clip = viewport.paintBounds;
        final illustration = MatrixUtils.transformRect(
          box.getTransformTo(viewport),
          Offset.zero & box.size,
        );
        _intersectsViewport =
            !clip.isEmpty &&
            !illustration.isEmpty &&
            clip.overlaps(illustration);
      }
      _updatePlayback();
    });
  }

  void _updatePlayback() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final play =
        _visible &&
        _intersectsViewport &&
        _hasDoubles &&
        (lifecycle == null || lifecycle == AppLifecycleState.resumed);
    if (play && !_rally.isAnimating) {
      _rally.repeat();
    } else if (!play && _rally.isAnimating) {
      _rally.stop();
    }
  }

  @override
  void dispose() {
    _scrollPosition?.removeListener(_scheduleViewportCheck);
    _lifecycle.dispose();
    _rally.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final court = widget.court;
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
              _scheduleViewportCheck();
              final scale = constraints.maxWidth / _sceneWidth;
              final labelWidth = constraints.maxWidth * .2;

              Widget label(CourtPlayer player, RallyPlayer slot, bool teamA) {
                final feet = _project(slot.feet.dx, slot.feet.dy) * scale;
                final color = teamA ? _aqua : _lavender;
                // Anchor A1's badge just past the head so its right edge
                // stays clear of the overhead racket at the loop contact.
                final isA1 = slot == RallyPlayer.a1;
                final rightEdge = feet.dx + 17 * scale;
                final left =
                    (isA1 ? rightEdge - labelWidth : feet.dx - labelWidth / 2)
                        .clamp(0.0, constraints.maxWidth - labelWidth);
                return Positioned(
                  key: ValueKey(player.id),
                  left: left,
                  bottom: constraints.maxHeight - feet.dy + 93 * scale,
                  width: isA1 ? rightEdge - left : labelWidth,
                  child: Align(
                    alignment: isA1 ? Alignment.centerRight : Alignment.center,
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
                      painter: _CourtPainter(
                        a.length,
                        b.length,
                        _hasDoubles && !_reduceMotion ? _rally : null,
                      ),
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
  _CourtPainter(this.teamACount, this.teamBCount, this.rally)
    : super(repaint: rally);

  final int teamACount;
  final int teamBCount;
  final Animation<double>? rally;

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
    final phase = rally?.value;
    final shuttle = phase == null ? null : CourtRally.shuttle(phase);
    if (shuttle != null) {
      _oval(
        canvas,
        _project(shuttle.ground.dx, shuttle.ground.dy),
        8,
        4,
        const Color(0x991f261b),
      );
    }
    for (var i = teamBCount - 1; i >= 0; i--) {
      _player(canvas, _teamB[i], rear: i == 1, phase: phase);
    }
    _net(canvas);
    for (var i = 0; i < teamACount; i++) {
      _player(canvas, _teamA[i], rear: i == 0, phase: phase);
    }
    if (phase != null && shuttle != null) {
      final point = _project(
        shuttle.ground.dx,
        shuttle.ground.dy,
        shuttle.height,
      );
      final next = CourtRally.shuttle(phase + .0001);
      final ahead = _project(next.ground.dx, next.ground.dy, next.height);
      canvas.save();
      canvas.translate(point.dx, point.dy);
      canvas.rotate((ahead - point).direction);
      canvas.drawPath(
        _polygon(const [Offset(-11, -4), Offset.zero, Offset(-11, 4)]),
        Paint()..color = _ivory,
      );
      _oval(canvas, Offset.zero, 5, 5, const Color(0xffffe5a0));
      canvas.restore();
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
    RallyPlayer slot, {
    required bool rear,
    required double? phase,
  }) {
    final feet = _project(slot.feet.dx, slot.feet.dy);
    final teamA = slot.teamA;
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

    var elbow = rear && teamA ? const Offset(18, -74) : const Offset(14, -54);
    var hand = rear && teamA ? const Offset(25, -84) : const Offset(24, -62);
    var racket = rear && teamA ? const Offset(36, -98) : const Offset(42, -66);
    const shoulder = Offset(9, -63);
    if (phase != null) {
      final worldContact = _project(
        slot.contact.dx,
        slot.contact.dy,
        slot.contactHeight,
      );
      final contact = Offset(
        (worldContact.dx - feet.dx) * (teamA ? 1 : -1),
        worldContact.dy - feet.dy - crouch,
      );
      racket = CourtRally.racketHead(slot, phase, racket, contact);
      final reach = racket - shoulder;
      hand = racket - reach / reach.distance * 18;
      elbow = Offset.lerp(shoulder, hand, .55)!.translate(-4, 4);
    }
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
      teamBCount != oldDelegate.teamBCount ||
      rally != oldDelegate.rally;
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
