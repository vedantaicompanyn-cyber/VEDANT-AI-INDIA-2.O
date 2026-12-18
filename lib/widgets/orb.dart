import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../models/agents.dart';
import '../state/assistant_state.dart';

class _D extends ChangeNotifier {
  double sec = 0, halo = 0, swirl = 0, mL = 0, mT = 0, mS = 0;
  AgentSkin skin = kAgents.first.skin;
  String kind = 'vedant';
  bool lite = false;
  void tick() => notifyListeners();
}

class Orb extends StatefulWidget {
  final OrbState state;
  final Agent agent;
  final double size;
  const Orb(
      {super.key,
      required this.state,
      required this.agent,
      this.size = 320});

  @override
  State<Orb> createState() => _OrbWidgetState();
}

class _OrbWidgetState extends State<Orb> with SingleTickerProviderStateMixin {
  final _d = _D();
  late final Ticker _tk;
  double _last = 0;
  bool _first = true;

  @override
  void initState() {
    super.initState();
    _tk = createTicker(_onTick)..start();
  }

  void _onTick(Duration el) {
    final s = el.inMicroseconds / 1e6;
    final dt = math.min(0.1, s - _last);
    _last = s;
    _step(dt, s);
  }

  void _step(double dt, double s) {
    final st = widget.state;
    final k = math.min(1.0, dt / 0.3);
    _d.mL += ((st == OrbState.listening ? 1.0 : 0.0) - _d.mL) * k;
    _d.mT += ((st == OrbState.thinking ? 1.0 : 0.0) - _d.mT) * k;
    _d.mS += ((st == OrbState.speaking ? 1.0 : 0.0) - _d.mS) * k;

    final target = widget.agent.skin;
    _d.kind = target.kind;
    _d.skin = AgentSkin.lerp(_d.skin, target, math.min(1.0, dt * 6));
    _d.lite = widget.size < 120;
    _d.sec = s;
    _d.halo += dt * (1 + 2.0 * _d.mT + 0.2 * _d.mL + 0.6 * _d.mS);
    _d.swirl += dt * 2 * math.pi / (16 - 10 * _d.mL);
    _d.tick();
  }

  @override
  void dispose() {
    _tk.dispose();
    _d.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    _tk.muted = reduce;
    if (_first || reduce) {
      _d.skin = widget.agent.skin;
      _d.kind = widget.agent.skin.kind;
      _d.mL = widget.state == OrbState.listening ? 1 : 0;
      _d.mT = widget.state == OrbState.thinking ? 1 : 0;
      _d.mS = widget.state == OrbState.speaking ? 1 : 0;
      _d.lite = widget.size < 120;
      _first = false;
    }
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _OrbPainter(_d),
        ),
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  final _D d;
  _OrbPainter(this.d) : super(repaint: d);

  Paint _stroke(Color c, double w, {StrokeCap cap = StrokeCap.butt}) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = cap
    ..color = c;

  void _dash(Canvas c, double r, List<double> pat, double rot, Paint p) {
    final circ = 2 * math.pi * r;
    final rect = Rect.fromCircle(center: Offset.zero, radius: r);
    var pos = 0.0;
    var i = 0;
    while (pos < circ) {
      final len = pat[i % pat.length];
      if (i.isEven) {
        c.drawArc(rect, rot + pos / r, math.min(len, circ - pos) / r, false, p);
      }
      pos += len;
      i++;
    }
  }

  void _hex(Canvas c, double r, double rot, Paint p) {
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final a = rot + i * math.pi / 3;
      final pt = Offset(math.cos(a) * r, math.sin(a) * r);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    c.drawPath(path, p);
  }

  void _petals(Canvas c, double rot, int n, double dist, double rx, double ry,
      Color a, Color b, double op) {
    final rect = Rect.fromCenter(
        center: Offset.zero, width: rx * 2, height: ry * 2);
    final p = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [a.withOpacity(op), b.withOpacity(0.05)],
      ).createShader(rect);
    for (var i = 0; i < n; i++) {
      c.save();
      c.rotate(rot + i * 2 * math.pi / n);
      c.translate(0, -dist);
      c.drawO
