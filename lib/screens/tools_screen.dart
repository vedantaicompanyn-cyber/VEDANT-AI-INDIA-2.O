import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/chat_state.dart';
import '../theme.dart';
import '../widgets/glass.dart';
import '../widgets/premium_sheet.dart';
import 'builder_screen.dart';
import 'history_screen.dart';
import 'open_apps_screen.dart';
import 'theme_picker_screen.dart';
import 'vision_screen.dart';

const double _tau = 2 * pi;

class ToolDef {
  final String id, title, sub;
  final Color color;
  final bool premium;
  const ToolDef(this.id, this.title, this.sub, this.color,
      {this.premium = false});
}

const _tools = <ToolDef>[
  ToolDef('vision', 'Camera Vision', 'Photo dikha ke pucho', AppColors.primary,
      premium: true),
  ToolDef('app', 'App Builder', 'Idea se app code', AppColors.secondary,
      premium: true),
  ToolDef('web', 'Website Builder', 'Website + live preview', AppColors.accent,
      premium: true),
  ToolDef('phone', 'Phone Control', 'Wi-Fi, brightness, DND', Color(0xFF7CFFCB)),
  ToolDef('media', 'Media Control', 'Play, pause, volume', AppColors.accent),
  ToolDef('messages', 'Messages', 'SMS, WhatsApp, Instagram', Color(0xFF25D366)),
  ToolDef('apps', 'Open Apps', 'App turant kholo', AppColors.secondary),
  ToolDef('memory', 'Smart Memory', 'Yaadein dekho / mitao', AppColors.primary),
  ToolDef('theme', 'Theme', 'Neon, AMOLED, Minimal', AppColors.gold),
];

class ToolsScreen extends StatefulWidget {
  const ToolsScreen({super.key});
  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(seconds: 3))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _open(BuildContext context, ToolDef t, bool premiumUser) {
    if (t.premium && !premiumUser) {
      showUpgradeSheet(context);
      return;
    }
    Widget page;
    switch (t.id) {
      case 'vision':
        page = const VisionScreen();
        break;
      case 'app':
        page = const BuilderScreen(isWeb: false);
        break;
      case 'web':
        page = const BuilderScreen(isWeb: true);
        break;
      case 'apps':
      case 'messages':
        page = const OpenAppsScreen();
        break;
      case 'memory':
        page = const MemoryScreen();
        break;
      case 'theme':
        page = const ThemePickerScreen();
        break;
      default:
        page = _SoonScreen(tool: t);
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatState>();
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 2),
            child: Text('TOOLS', style: orbitron(size: 22, color: chat.agent.c1)),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Text('Tumhare AI ke superpowers',
                style: TextStyle(color: Colors.white54, fontSize: 12.5)),
          ),
          if (!chat.premium)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: GlassCard(
                radius: 20,
                border: AppColors.gold,
                padding: const EdgeInsets.all(14),
                gradient: LinearGradient(colors: [
                  AppColors.gold.withOpacity(0.18),
                  Colors.transparent
                ]),
                onTap: () => showUpgradeSheet(context),
                child: const Row(
                  children: [
                    Icon(Icons.workspace_premium, color: AppColors.gold),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Premium unlock karo',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          Text('Sab agents aur builders ek saath',
                              style: TextStyle(
                                  fontSize: 11.5, color: Colors.white60)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: AppColors.gold),
                  ],
                ),
              ),
            ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.95,
              ),
              itemCount: _tools.length,
              itemBuilder: (_, i) {
                final t = _tools[i];
                final locked = t.premium && !chat.premium;
                return GlassCard(
                  radius: 24,
                  border: t.color,
                  padding: const EdgeInsets.all(14),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [t.color.withOpacity(0.18), Colors.transparent],
                  ),
                  onTap: () => _open(context, t, chat.premium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: t.color.withOpacity(0.12),
                              boxShadow: [
                                BoxShadow(
                                    color: t.color.withOpacity(0.25),
                                    blurRadius: 14)
                              ],
                            ),
                            child: AnimatedBuilder(
                              animation: _c,
                              builder: (_, __) => CustomPaint(
                                size: const Size(56, 56),
                                painter: ToolPainter(t.id, _c.value, t.color),
                              ),
                            ),
                          ),
                          if (t.premium) const ProBadge(),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Text(t.title,
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w600)),
                          ),
                          if (locked)
                            const Icon(Icons.lock,
                                color: AppColors.gold, size: 16),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(t.sub,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 11.5, color: Colors.white54)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SoonScreen extends StatelessWidget {
  final ToolDef tool;
  const _SoonScreen({required this.tool});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tool.title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.construction, size: 64, color: tool.color),
              const SizedBox(height: 14),
              Text('${tool.title} agle update me aayega',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17)),
              const SizedBox(height: 8),
              const Text(
                  'Iske liye phone ki khaas permissions chahiye, jo alag charan me judengi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54)),
            ],
          ),
        ),
      ),
    );
  }
}

class ToolPainter extends CustomPainter {
  final String kind;
  final double t;
  final Color color;
  ToolPainter(this.kind, this.t, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final c = Offset(w / 2, h / 2);
    final tt = t * _tau;
    final st = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = color;
    final fill = Paint()..color = color;

    switch (kind) {
      case 'vision':
        final r = Rect.fromLTWH(w * .15, h * .15, w * .7, h * .7);
        const l = 10.0;
        canvas.drawLine(r.topLeft, r.topLeft + const Offset(l, 0), st);
        canvas.drawLine(r.topLeft, r.topLeft + const Offset(0, l), st);
        canvas.drawLine(r.topRight, r.topRight + const Offset(-l, 0), st);
        canvas.drawLine(r.topRight, r.topRight + const Offset(0, l), st);
        canvas.drawLine(r.bottomLeft, r.bottomLeft + const Offset(l, 0), st);
        canvas.drawLine(r.bottomLeft, r.bottomLeft + const Offset(0, -l), st);
        canvas.drawLine(r.bottomRight, r.bottomRight + const Offset(-l, 0), st);
        canvas.drawLine(r.bottomRight, r.bottomRight + const Offset(0, -l), st);
        final y = c.dy + h * .28 * sin(tt);
        canvas.drawLine(Offset(r.left + 4, y), Offset(r.right - 4, y), st);
        canvas.drawCircle(c, 4, fill);
        break;
      case 'app':
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(w * .28, h * .06, w * .44, h * .88),
                const Radius.circular(8)),
            st);
        for (int i = 0; i < 3; i++) {
          final op = 0.3 + 0.7 * ((sin(tt - i * 1.3) + 1) / 2);
          canvas.drawRRect(
              RRect.fromRectAndRadius(
                  Rect.fromLTWH(w * .36, h * (.18 + i * .24), w * .28, h * .16),
                  const Radius.circular(4)),
              Paint()..color = color.withOpacity(op));
        }
        break;
      case 'web':
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(w * .06, h * .15, w * .88, h * .7),
                const Radius.circular(6)),
            st);
        canvas.drawLine(Offset(w * .06, h * .3), Offset(w * .94, h * .3), st);
        for (int i = 0; i < 3; i++) {
          canvas.drawCircle(Offset(w * .15 + i * 7, h * .225), 2, fill);
        }
        final prog = (t * 1.5) % 1;
        for (int i = 0; i < 3; i++) {
          final f = (prog * 3 - i).clamp(0.0, 1.0).toDouble();
          final y = h * (.45 + i * .12);
          canvas.drawLine(
              Offset(w * .16, y), Offset(w * .16 + w * .6 * f, y), st);
        }
        break;
      case 'phone':
        for (int i = 0; i < 3; i++) {
          final p = (t + i / 3) % 1;
          canvas.drawCircle(
              c,
              p * w * .48,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2
                ..color = color.withOpacity(1 - p));
        }
        canvas.drawCircle(c, 5, fill);
        break;
      case 'media':
        for (int i = 0; i < 5; i++) {
          final bh = h * (0.2 + 0.7 * sin(tt + i * 1.1).abs());
          final x = w * (.14 + i * .17);
          canvas.drawRRect(
              RRect.fromRectAndRadius(
                  Rect.fromLTWH(x, h - bh - h * .1, 7, bh),
                  const Radius.circular(3)),
              fill);
        }
        break;
      case 'messages':
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(w * .08, h * .18, w * .55, h * .3),
                const Radius.circular(10)),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = color.withOpacity(0.4 + 0.6 * ((sin(tt) + 1) / 2)));
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(w * .37, h * .54, w * .55, h * .3),
                const Radius.circular(10)),
            Paint()
              ..color =
                  color.withOpacity(0.3 + 0.6 * ((sin(tt + pi) + 1) / 2)));
        break;
      case 'apps':
        for (int i = 0; i < 3; i++) {
          for (int j = 0; j < 3; j++) {
            canvas.drawCircle(Offset(w * (.2 + i * .3), h * (.2 + j * .3)),
                3.5 + 2.5 * sin(tt - (i + j) * 0.9), fill);
          }
        }
        break;
      case 'memory':
        final pts = List.generate(5, (i) {
          final a = tt * .5 + i * _tau / 5;
          return c + Offset(cos(a), sin(a)) * (w * .32);
        });
        final thin = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = color.withOpacity(0.5);
        for (final p in pts) {
          canvas.drawLine(c, p, thin);
        }
        for (int i = 0; i < 5; i++) {
          canvas.drawLine(pts[i], pts[(i + 1) % 5], thin);
          canvas.drawCircle(pts[i], 3 + 1.5 * sin(tt + i), fill);
        }
        canvas.drawCircle(c, 5, fill);
        break;
      case 'theme':
        for (int i = 0; i < 6; i++) {
          final p = Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 7
            ..color = HSVColor.fromAHSV(1, i * 60.0, 0.8, 1).toColor();
          canvas.drawArc(Rect.fromCircle(center: c, radius: w * .3),
              tt + i * _tau / 6, _tau / 6 - 0.08, false, p);
        }
        break;
      default:
        canvas.drawCircle(c, w * .3, st);
    }
  }

  @override
  bool shouldRepaint(ToolPainter old) => true;
}
