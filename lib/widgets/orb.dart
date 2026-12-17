import 'dart:math';
import 'package:flutter/material.dart';
import '../models/agents.dart';
import '../state/assistant_state.dart';

const double _tau = 2 * pi;

class Orb extends StatefulWidget {
  final OrbState state;
  final Agent agent;
  final double size;
  const Orb(
      {super.key, required this.state, required this.agent, this.size = 300});

  @override
  State<Orb> createState() => _OrbWidgetState();
}

class _OrbWidgetState extends State<Orb> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(seconds: 6))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
            painter: _OrbPainter(_c.value, widget.agent, widget.state)),
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  final double t;
  final Agent a;
  final OrbState s;
  _OrbPainter(this.t, this.a, this.s);

  Path _hex(Offset c, double rad, double rot) {
    final p = Path();
    for (int i = 0; i < 6; i++) {
      final ang = rot + i * _tau / 6;
      final pt = c + Offset(cos(ang), sin(ang)) * rad;
      if (i == 0) {
        p.moveTo(pt.dx, pt.dy);
      } else {
        p.lineTo(pt.dx, pt.dy);
      }
    }
    p.close();
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final active = s != OrbState.idle;
    final sp = s == OrbState.thinking ? 3 : (s == OrbState.speaking ? 2 : 1);
    final pulse = 1 +
        (s == OrbState.speaking
            ? 0.05 * sin(t * _tau * 8)
            : 0.02 * sin(t * _tau));
    final r = size.width * 0.24 * pulse;

    canvas.drawCircle(
      c,
      r * 2.4,
      Paint()
        ..shader = RadialGradient(colors: [
          a.c1.withOpacity(active ? 0.45 : 0.28),
          a.c2.withOpacity(0.10),
          Colors.transparent,
        ]).createShader(Rect.fromCircle(center: c, radius: r * 2.4)),
    );

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = a.c1.withOpacity(0.9);
    final soft = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = a.c2.withOpacity(0.8);

    switch (a.style) {
      case OrbStyle.petals:
        for (int i = 0; i < 8; i++) {
          canvas.save();
          canvas.translate(c.dx, c.dy);
          canvas.rotate(t * _tau * sp + i * _tau / 8);
          canvas.drawOval(
            Rect.fromCenter(
                center: Offset(0, -r * 0.95), width: r * 0.55, height: r * 1.2),
            i.isEven ? line : soft,
          );
          canvas.restore();
        }
        break;
      case OrbStyle.rings:
        for (int i = 0; i < 3; i++) {
          final rr = r * (1.15 + i * 0.3);
          final dir = i.isEven ? 1 : -1;
          final start = t * _tau * sp * dir + i;
          final paint = i == 1 ? soft : line;
          canvas.drawArc(Rect.fromCircle(center: c, radius: rr), start,
              _tau * 0.35, false, paint);
          canvas.drawArc(Rect.fromCircle(center: c, radius: rr), start + pi,
              _tau * 0.35, false, paint);
        }
        break;
      case OrbStyle.bars:
        for (int i = 0; i < 48; i++) {
          final ang = i * _tau / 48;
          final wave = active
              ? (0.5 + 0.5 * sin(t * _tau * sp * 2 + i * 0.6))
              : 0.15 + 0.1 * sin(t * _tau + i);
          final dir = Offset(cos(ang), sin(ang));
          final p1 = c + dir * (r * 1.15);
          final p2 = c + dir * (r * 1.15 + r * (0.15 + 0.55 * wave));
          canvas.drawLine(p1, p2, i.isEven ? line : soft);
        }
        break;
      case OrbStyle.spikes:
        final path = Path();
        const n = 56;
        for (int i = 0; i < n; i++) {
          final ang = i * _tau / n + t * _tau;
          final rad = i.isEven
              ? r * 1.1
              : r * (1.1 + 0.35 * (0.6 + 0.4 * sin(t * _tau * sp * 3 + i)));
          final pt = c + Offset(cos(ang), sin(ang)) * rad;
          if (i == 0) {
            path.moveTo(pt.dx, pt.dy);
          } else {
            path.lineTo(pt.dx, pt.dy);
          }
        }
        path.close();
        canvas.drawPath(path, Paint()..color = a.c2.withOpacity(0.25));
        canvas.drawPath(path, line);
        break;
      case OrbStyle.gem:
        canvas.drawPath(_hex(c, r * 1.3, t * _tau * sp), line);
        canvas.drawPath(_hex(c, r * 0.95, -t * _tau * sp), soft);
        canvas.drawPath(_hex(c, r * 1.3, t * _tau * sp),
            Paint()..color = a.c2.withOpacity(0.12));
        break;
      case OrbStyle.scan:
        canvas.drawCircle(c, r * 1.2, line);
        canvas.save();
        canvas.clipPath(
            Path()..addOval(Rect.fromCircle(center: c, radius: r * 1.2)));
        for (int i = -6; i <= 6; i++) {
          final y = c.dy + i * r * 0.2;
          canvas.drawLine(
              Offset(c.dx - r * 1.3, y), Offset(c.dx + r * 1.3, y), soft);
        }
        final sy = c.dy - r * 1.2 + 2.4 * r * ((t * sp) % 1);
        canvas.drawLine(Offset(c.dx - r * 1.3, sy), Offset(c.dx + r * 1.3, sy),
            line..strokeWidth = 3.5);
        canvas.restore();
        break;
    }

    canvas.drawCircle(
      c,
      r * 0.7,
      Paint()
        ..color = a.c1.withOpacity(0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
    );
    canvas.drawCircle(
      c,
      r * 0.62,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white, a.c1, a.c2.withOpacity(0.5)],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: c, radius: r * 0.62)),
    );
  }

  @override
  bool shouldRepaint(_OrbPainter old) => true;
}
