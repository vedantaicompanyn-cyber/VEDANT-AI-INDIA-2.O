import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../models/agents.dart';
import '../state/assistant_state.dart';

class _Driver extends ChangeNotifier {
  double sec = 0, phase = 0, energy = 0.25, speed = 1;
  int st = 0;
  Color c1 = Colors.cyan, c2 = Colors.purple;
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
      this.size = 260});

  @override
  State<Orb> createState() => _OrbWidgetState();
}

class _OrbWidgetState extends State<Orb> with SingleTickerProviderStateMixin {
  final _d = _Driver();
  late final Ticker _tk;
  double _last = 0;

  @override
  void initState() {
    super.initState();
    _tk = createTicker(_onTick)..start();
  }

  void _onTick(Duration el) {
    final s = el.inMicroseconds / 1e6;
    final dt = math.min(0.1, s - _last);
    _last = s;

    double te = 0.25, ts = 1.0;
    int st = 0;
    switch (widget.state) {
      case OrbState.idle:
        break;
      case OrbState.listening:
        te = 0.75;
        ts = 1.7;
        st = 1;
        break;
      case OrbState.thinking:
        te = 0.55;
        ts = 3.4;
        st = 2;
        break;
      case OrbState.speaking:
        te = 0.95;
        ts = 2.2;
        st = 3;
        break;
    }
    _d
      ..sec = s
      ..st = st
      ..lite = widget.size < 120
      ..c1 = widget.agent.c1
      ..c2 = widget.agent.c2;
    _d.energy += (te - _d.energy) * math.min(1.0, dt * 4);
    _d.speed += (ts - _d.speed) * math.min(1.0, dt * 3);
    _d.phase += dt * _d.speed;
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
  final _Driver d;
  _OrbPainter(this.d) : super(repaint: d);

  double _frac(double x) => x - x.floorToDouble();

  void _ring(Canvas cv, Offset o, double r, int n, double gap, double w,
      Color col, double rot) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..color = col;
    final step = 2 * math.pi / n;
    for (var i = 0; i < n; i++) {
      cv.drawArc(Rect.fromCircle(center: o, radius: r), rot + i * step,
          step * (1 - gap), false, p);
    }
  }

  @override
  void paint(Canvas cv, Size size) {
    final o = size.center(Offset.zero);
    final R = size.shortestSide / 2;
    final e = d.energy, ph = d.phase, sec = d.sec;
    final c1 = d.c1, c2 = d.c2;

    cv.drawCircle(
      o,
      R,
      Paint()
        ..shader = RadialGradient(
          colors: [
            c1.withOpacity(0.30 * (0.5 + e)),
            c2.withOpacity(0.10 * e),
            Colors.transparent,
          ],
          stops: const [0.35, 0.7, 1.0],
        ).createShader(Rect.fromCircle(center: o, radius: R)),
    );

    _ring(cv, o, R * 0.93, 36, 0.35, R * 0.018, c1.withOpacity(0.85), ph * 0.5);
    if (!d.lite) {
      _ring(cv, o, R * 0.84, 24, 0.5, R * 0.012, c2.withOpacity(0.8), -ph * 0.8);
      _ring(cv, o, R * 0.75, 48, 0.6, R * 0.008,
          Colors.white.withOpacity(0.45), ph * 1.2);
    }

    if (d.st == 2) {
      final sweep = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = R * 0.035
        ..color = c1;
      final rect = Rect.fromCircle(center: o, radius: R * 0.66);
      cv.drawArc(rect, ph * 3, math.pi / 2, false, sweep);
      cv.drawArc(rect, ph * 3 + math.pi, math.pi / 2, false,
          sweep..color = c2);
    }

    if (!d.lite) {
      const n = 72;
      final r0 = R * 0.52;
      final bar = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = R * 0.012;
      for (var i = 0; i < n; i++) {
        final ang = i * 2 * math.pi / n + ph * 0.2;
        final w1 = (math.sin(sec * 3.1 + i * 0.55) +
                math.sin(sec * 1.7 - i * 0.31) +
                2) /
            4;
        final len = R * (0.03 + 0.20 * e * w1);
        final dir = Offset(math.cos(ang), math.sin(ang));
        bar.color = Color.lerp(c1, c2, (math.sin(ang + ph) + 1) / 2)!
            .withOpacity(0.55 + 0.4 * w1);
        cv.drawLine(o + dir * r0, o + dir * (r0 + len), bar);
      }

      for (var i = 0; i < 26; i++) {
        final rr = R * (0.45 + 0.45 * _frac(i * 0.618));
        final dir = i.isEven ? 1.0 : -1.0;
        final ang = ph * (0.15 + 0.25 * _frac(i * 0.37)) * dir + i * 2.4;
        final pos = o + Offset(math.cos(ang), math.sin(ang)) * rr;
        final op = 0.3 + 0.5 * (math.sin(sec * 2 + i) + 1) / 2;
        cv.drawCircle(
          pos,
          R * (0.006 + 0.010 * _frac(i * 0.77)),
          Paint()..color = (i.isEven ? c1 : c2).withOpacity(op),
        );
      }
    }

    final pulse = d.st == 3 ? 9.0 : 3.0;
    final coreR = R * 0.40 * (1 + 0.06 * e * math.sin(sec * pulse));
    if (!d.lite) {
      cv.drawCircle(
        o,
        coreR * 1.15,
        Paint()
          ..color = c1.withOpacity(0.5 * e)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, R * 0.08),
      );
    }
    final coreRect = Rect.fromCircle(center: o, radius: coreR);
    cv.drawCircle(
      o,
      coreR,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.3),
          colors: [
            Colors.white.withOpacity(0.95),
            c1,
            c2,
            c2.withOpacity(0.1),
          ],
          stops: const [0.0, 0.35, 0.8, 1.0],
        ).createShader(coreRect),
    );
    cv.drawCircle(
      o,
      coreR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = c1.withOpacity(0.6),
    );
  }

  @override
  bool shouldRepaint(covariant _OrbPainter old) => true;
}
