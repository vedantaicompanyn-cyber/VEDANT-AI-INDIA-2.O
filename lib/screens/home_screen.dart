import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/agents.dart';
import '../state/assistant_state.dart';
import '../state/chat_state.dart';
import '../theme.dart';
import '../widgets/glass.dart';
import '../widgets/orb.dart';
import '../widgets/premium_sheet.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _labels = {
    OrbState.idle: 'Ready',
    OrbState.listening: 'Listening...',
    OrbState.thinking: 'Thinking...',
    OrbState.speaking: 'Speaking...',
  };

  Widget _iconBtn(IconData icon, VoidCallback onTap) => GlassCard(
        radius: 16,
        padding: const EdgeInsets.all(10),
        onTap: onTap,
        child: Icon(icon, size: 20),
      );

  Widget _agentRow(BuildContext context, ChatState chat) {
    return SizedBox(
      height: 112,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        children: kAgents.map((ag) {
          final locked = ag.premium && !chat.premium;
          final sel = ag.id == chat.agent.id;
          return GestureDetector(
            onTap: () {
              if (locked) {
                showUpgradeSheet(context);
              } else {
                chat.setAgent(ag);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 88,
              margin: const EdgeInsets.only(right: 10, bottom: 4, top: 4),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: sel ? ag.c1 : Colors.white.withOpacity(0.12),
                    width: sel ? 1.6 : 1),
                boxShadow: sel
                    ? [BoxShadow(color: ag.c1.withOpacity(0.35), blurRadius: 16)]
                    : [],
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Opacity(
                        opacity: locked ? 0.45 : 1,
                        child: Orb(state: OrbState.idle, agent: ag, size: 54),
                      ),
                      if (locked)
                        const Icon(Icons.lock, color: AppColors.gold, size: 16),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(ag.name,
                      style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: sel ? ag.c1 : Colors.white60)),
                  const SizedBox(height: 3),
                  if (ag.premium)
                    const ProBadge()
                  else
                    const SizedBox(height: 14),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatState>();
    final s = context.watch<AssistantState>();
    final a = chat.agent;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
            child: Row(
              children: [
                _iconBtn(
                    Icons.tune,
                    () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const SettingsScreen()))),
                Expanded(
                  child: Column(
                    children: [
                      Text(a.name, style: orbitron(size: 20, color: a.c1)),
                      const SizedBox(height: 2),
                      Text(a.tagline,
                          style: const TextStyle(
                              fontSize: 11.5, color: Colors.white54)),
                    ],
                  ),
                ),
                _iconBtn(Icons.add_comment_outlined, chat.newChat),
              ],
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (_, box) {
                final size = min(box.maxWidth, box.maxHeight);
                return GestureDetector(
                  onTap: () => context.read<AssistantState>().toggleMic(),
                  child: Center(
                    child: Orb(state: s.orb, agent: a, size: size),
                  ),
                );
              },
            ),
          ),
          GlassCard(
            radius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            border: a.c1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: a.c1,
                    boxShadow: [
                      BoxShadow(color: a.c1.withOpacity(0.8), blurRadius: 8)
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(_labels[s.orb]!,
                    style: TextStyle(
                        color: a.c1, letterSpacing: 1.5, fontSize: 12.5)),
              ],
            ),
          ),
          SizedBox(
            height: 84,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
              child: Center(
                child: Text(s.transcript,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, height: 1.3)),
              ),
            ),
          ),
          _agentRow(context, chat),
          const SizedBox(height: 2),
        ],
      ),
    );
  }
}
