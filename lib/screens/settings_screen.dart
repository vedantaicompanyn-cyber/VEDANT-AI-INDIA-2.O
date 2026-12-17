import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/agents.dart';
import '../state/assistant_state.dart';
import '../state/chat_state.dart';
import '../theme.dart';
import '../widgets/orb.dart';
import '../widgets/premium_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Widget _h(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
        child: Text(t,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                color: AppColors.primary)),
      );

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatState>();
    final a = chat.agent;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          _h('AGENT CHUNO'),
          ...kAgents.map((ag) {
            final locked = ag.premium && !chat.premium;
            final sel = ag.id == a.id;
            return ListTile(
              leading: SizedBox(
                  width: 56,
                  height: 56,
                  child: Orb(state: OrbState.idle, agent: ag, size: 56)),
              title: Text('${ag.name}  •  ${ag.short}'),
              subtitle: Text(ag.tagline),
              trailing: locked
                  ? const Icon(Icons.lock, color: AppColors.gold)
                  : (sel ? Icon(Icons.check_circle, color: ag.c1) : null),
              onTap: () {
                if (locked) {
                  showUpgradeSheet(context);
                } else {
                  chat.setAgent(ag);
                }
              },
            );
          }),
          const Divider(),
          _h('AWAAZ (${a.name})'),
          ListTile(
            title: const Text('Speed'),
            subtitle: Slider(
              value: chat.rate.clamp(0.3, 0.8).toDouble(),
              min: 0.3,
              max: 0.8,
              activeColor: a.c1,
              onChanged: (v) => chat.setVoice(v, chat.pitch),
            ),
          ),
          ListTile(
            title: const Text('Pitch'),
            subtitle: Slider(
              value: chat.pitch.clamp(0.6, 1.5).toDouble(),
              min: 0.6,
              max: 1.5,
              activeColor: a.c1,
              onChanged: (v) => chat.setVoice(chat.rate, v),
            ),
          ),
          _h('JAWAB KI LAMBAI'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Chhota')),
                ButtonSegment(value: 1, label: Text('Normal')),
                ButtonSegment(value: 2, label: Text('Detail')),
              ],
              selected: {chat.replyStyle},
              onSelectionChanged: (s) => chat.setReplyStyle(s.first),
            ),
          ),
          _h('SUNNE KI BHASHA'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'hi_IN', label: Text('Hindi / Hinglish')),
                ButtonSegment(value: 'en_IN', label: Text('English')),
              ],
              selected: {chat.locale},
              onSelectionChanged: (s) => chat.setLocale(s.first),
            ),
          ),
          const Divider(height: 32),
          SwitchListTile(
            title: const Text('Premium (test mode)'),
            subtitle: const Text('Sab agents aur tools unlock'),
            value: chat.premium,
            activeColor: AppColors.gold,
            onChanged: (v) {
              chat.setPremium(v);
              if (!v && chat.agent.premium) chat.setAgent(kAgents.first);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_sweep_outlined),
            title: const Text('Saari chat history delete karo'),
            onTap: () {
              chat.sessions.toList().forEach(chat.deleteSession);
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('History saaf ho gayi')));
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
