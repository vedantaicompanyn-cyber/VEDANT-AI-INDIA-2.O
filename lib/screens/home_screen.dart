import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import '../state/assistant_state.dart';
import '../state/chat_state.dart';
import '../theme.dart';
import '../widgets/glass.dart';
import '../widgets/orb.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _t = ValueNotifier(0);
  late final Ticker _tk;

  @override
  void initState() {
    super.initState();
    _tk = createTicker((d) => _t.value = d.inMicroseconds / 1e6)..start();
  }

  @override
  void dispose() {
    _tk.dispose();
    _t.dispose();
    super.dispose();
  }

  String _label(OrbState s) {
    switch (s) {
      case OrbState.idle:
        return 'STANDBY';
      case OrbState.listening:
        return 'LISTENING';
      case OrbState.thinking:
        return 'THINKING';
      case OrbState.speaking:
        return 'SPEAKING';
    }
  }

  String _status(AssistantState av) {
    switch (av.orb) {
      case OrbState.idle:
        return av.wakeMode
            ? 'Bolo "Jarvis" ya "Friday"...'
            : 'Orb ko tap karo aur bolo';
      case OrbState.listening:
        return av.transcript.isEmpty ? 'Sun raha hoon...' : av.transcript;
      case OrbState.thinking:
        return 'Soch raha hoon...';
      case OrbState.speaking:
        return av.transcript;
    }
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatState>();
    final av = context.watch<AssistantState>();
    final a = chat.agent;
    final active = av.orb != OrbState.idle;
    final w = MediaQuery.of(context).size.width;
    final orbSize = (w * 0.86).clamp(240.0, 360.0).toDouble();

    return AuroraBackground(
      c1: a.c1,
      c2: a.c2,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('VEDANT AI',
                            style: orbitron(size: 20, color: a.c1)),
                        Text(
                          chat.premium ? 'PREMIUM  •  ${a.name}' : a.name,
                          style: const TextStyle(
                              fontSize: 11.5,
                              color: Colors.white54,
                              letterSpacing: 1.2),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const SettingsScreen())),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _HudPainter(_t, a.c1, a.c2, av.orb),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: av.toggleMic,
                    child: AnimatedScale(
                      scale: active ? 1.08 : 1.0,
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutBack,
                      child: Orb(state: av.orb, agent: a, size: orbSize),
                    ),
                  ),
                ],
              ),
            ),
            Text(_label(av.orb),
                style: orbitron(size: 12, color: a.c1, spacing: 3)),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: SizedBox(
                height: 66,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      _status(av),
                      key: ValueKey('${av.orb}${av.transcript.length ~/ 12}'),
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15.5, height: 1.35),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: av.toggleMic,
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [a.c1, a.c2]),
                  boxShadow: [
                    BoxShadow(
                        color: a.c1.withOpacity(active ? 0.7 : 0.4),
                        blurRadius: active ? 30 : 18,
                        spreadRadius: active ? 4 : 0)
                  ],
                ),
                child: Icon(active ? Icons.stop_rounded : Icons.mic,
                    color: Colors.black, size: 32),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GlassCard(
                  radius: 20,
                  border: a.c1,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SettingsScreen())),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.face_retouching_natural,
                          size: 16, color: a.c1),
                      const SizedBox(width: 6),
                      Text(a.name,
                          style: TextStyle(fontSize: 12.5, color: a.c1)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                GlassCard(
                  radius: 20,
                  border: av.wakeMode ? const Color(0xFF39FF88) : null,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  onTap: () => av.setWakeMode(!av.wakeMode),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.hearing,
                          size: 16,
                          color: av.wakeMode
                              ? const Color(0xFF39FF88)
                              : Colors.white54),
                      const SizedBox(width: 6),
                      Text(av.wakeMode ? 'Wake: ON' : 'Wake: OFF',
                          style: TextStyle(
                              fontSize: 12.5,
                              color: av.wakeMode
                                  ? const Color(0xFF39FF88)
                                  : Colors.white54)),
                      if (av.wakeListening) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF39FF88)),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }
}

class _HudPainter extends CustomPainter {
  final ValueNotifier<double> t;
  final Color c1, c2;
  final OrbState state;
  _HudPainter(this.t, this.c1, this.c2, this.state) : super(repaint: t);

  @override
  void paint(Canvas cv, Size size) {
    final o = size.center(Offset.zero);
    final base = size.shortestSide / 2 * 0.98;
    final sec = t.value;
    final active = state != OrbState.idle;

    final thin = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = c1.withOpacity(active ? 0.35 : 0.18);
    cv.drawCircle(o, base, thin);
    cv.drawCircle(o, base * 0.88, thin..color = c2.withOpacity(0.12));

    final rot = sec * (active ? 0.5 : 0.15);
    final tick = Paint()
      ..strokeWidth = 1.4
      ..color = c1.withOpacity(active ? 0.7 : 0.35);
    for (var i = 0; i < 60; i++) {
      final ang = rot + i * 2 * math.pi / 60;
      final len = i % 5 == 0 ? 9.0 : 4.0;
      final dir = Offset(math.cos(ang), math.sin(ang));
      cv.drawLine(o + dir * (base - len), o + dir * base, tick);
    }

    if (active) {
      for (var i = 0; i < 3; i++) {
        final p = (sec * 0.5 + i / 3) % 1;
        cv.drawCircle(
          o,
          base * (0.55 + 0.45 * p),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = c1.withOpacity((1 - p) * 0.35),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HudPainter old) =>
      old.state != state || old.c1 != c1 || old.c2 != c2;
}
