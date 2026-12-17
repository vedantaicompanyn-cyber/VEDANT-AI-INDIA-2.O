import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/agents.dart';
import '../state/assistant_state.dart';
import '../state/chat_state.dart';
import '../theme.dart';
import '../widgets/orb.dart';
import '../widgets/premium_sheet.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _labels = {
    OrbState.idle: 'Orb ya mic dabao',
    OrbState.listening: 'Sun raha hoon...',
    OrbState.thinking: 'Soch raha hoon...',
    OrbState.speaking: 'Bol raha hoon...',
  };

  Widget _agentRow(BuildContext context, ChatState chat) {
    return SizedBox(
      height: 96,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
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
            child: Container(
              width: 76,
              margin: const EdgeInsets.only(right: 8),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Opacity(
                        opacity: locked ? 0.45 : 1,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: sel
                                ? Border.all(color: ag.c1, width: 2)
                                : null,
                          ),
                          child: Orb(state: OrbState.idle, agent: ag, size: 64),
                        ),
                      ),
                      if (locked)
                        const Icon(Icons.lock, color: AppColors.gold, size: 18),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(ag.name,
                      style: TextStyle(
                          fontSize: 10.5,
                          color: sel ? ag.c1 : Colors.white54)),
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
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.settings),
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen())),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text('${a.name}  •  ${a.short}',
                          style: TextStyle(
                              color: a.c1,
                              fontSize: 17,
                              letterSpacing: 3,
                              fontWeight: FontWeight.bold)),
                      Text(a.tagline,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.white54)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_comment_outlined),
                  onPressed: chat.newChat,
                ),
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
          Text(_labels[s.orb]!,
              style: TextStyle(color: a.c1, letterSpacing: 1.5)),
          SizedBox(
            height: 72,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Center(
                child: Text(s.transcript,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15)),
              ),
            ),
          ),
          _agentRow(context, chat),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
