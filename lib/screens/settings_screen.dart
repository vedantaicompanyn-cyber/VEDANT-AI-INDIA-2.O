import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/agents.dart';
import '../state/assistant_state.dart';
import '../state/chat_state.dart';
import '../theme.dart';
import '../widgets/glass.dart';
import '../widgets/orb.dart';
import '../widgets/premium_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Widget _section(String t, Color c) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
        child: Text(t, style: orbitron(size: 12, color: c, spacing: 2)),
      );

  Future<void> _test(BuildContext context, ChatState chat) async {
    final av = context.read<AssistantState>();
    await av.voice.init();
    final a = chat.agent;
    final text = chat.locale == 'hi_IN'
        ? 'नमस्ते, मैं ${a.name} हूँ।'
        : 'Hello, I am ${a.name}.';
    await av.voice.speak(text, rate: chat.rate, pitch: chat.pitch);
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatState>();
    final av = context.watch<AssistantState>();
    final a = chat.agent;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('SETTINGS')),
      body: AuroraBackground(
        c1: a.c1,
        c2: a.c2,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 56, 16, 28),
            children: [
              _section('AGENT CHUNO', a.c1),
              ...kAgents.map((ag) {
                final locked = ag.premium && !chat.premium;
                final sel = ag.id == a.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    radius: 22,
                    border: sel ? ag.c1 : null,
                    padding: const EdgeInsets.all(10),
                    gradient: sel
                        ? LinearGradient(colors: [
                            ag.c1.withOpacity(0.16),
                            Colors.transparent
                          ])
                        : null,
                    onTap: () {
                      if (locked) {
                        showUpgradeSheet(context);
                      } else {
                        chat.setAgent(ag);
                      }
                    },
                    child: Row(
                      children: [
                        SizedBox(
                          width: 60,
                          height: 60,
                          child: Opacity(
                            opacity: locked ? 0.5 : 1,
                            child:
                                Orb(state: OrbState.idle, agent: ag, size: 60),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(ag.name,
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: sel ? ag.c1 : Colors.white)),
                                  const SizedBox(width: 8),
                                  if (ag.premium) const ProBadge(),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(ag.tagline,
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.white54)),
                            ],
                          ),
                        ),
                        if (locked)
                          const Icon(Icons.lock,
                              color: AppColors.gold, size: 20)
                        else if (sel)
                          Icon(Icons.check_circle, color: ag.c1),
                      ],
                    ),
                  ),
                );
              }),
              _section('VOICE FEATURES', a.c1),
              GlassCard(
                radius: 22,
                border: a.c1,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  secondary: Icon(Icons.record_voice_over, color: a.c1),
                  title: const Text('Hands-free mode'),
                  subtitle: const Text(
                      'Jawab ke baad mic khud chalu. "Ruko" bolke band karo.'),
                  value: av.handsFree,
                  activeColor: a.c1,
                  onChanged: (v) => av.setHandsFree(v),
                ),
              ),
              const SizedBox(height: 10),
              GlassCard(
                radius: 22,
                padding: const EdgeInsets.all(16),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Voice commands',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text(
                      '• "WhatsApp kholo", "YouTube chalao", "Maps kholo"\n'
                      '• "Message bhejo ki main late hoon"\n'
                      '• "9876543210 ko message bhejo ki kal milte hain"\n'
                      '• "SMS bhejo ki call karna"\n'
                      '• "Yaad rakh meri car red hai"',
                      style: TextStyle(
                          color: Colors.white60, fontSize: 12.5, height: 1.5),
                    ),
                  ],
                ),
              ),
              _section('AWAAZ  •  ${a.name}', a.c1),
              GlassCard(
                radius: 22,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Text('Speed'),
                        const Spacer(),
                        Text(chat.rate.toStringAsFixed(2),
                            style: TextStyle(color: a.c1)),
                      ],
                    ),
                    Slider(
                      value: chat.rate.clamp(0.3, 0.8).toDouble(),
                      min: 0.3,
                      max: 0.8,
                      activeColor: a.c1,
                      inactiveColor: Colors.white24,
                      onChanged: (v) => chat.setVoice(v, chat.pitch),
                    ),
                    Row(
                      children: [
                        const Text('Pitch'),
                        const Spacer(),
                        Text(chat.pitch.toStringAsFixed(2),
                            style: TextStyle(color: a.c1)),
                      ],
                    ),
                    Slider(
                      value: chat.pitch.clamp(0.6, 1.5).toDouble(),
                      min: 0.6,
                      max: 1.5,
                      activeColor: a.c1,
                      inactiveColor: Colors.white24,
                      onChanged: (v) => chat.setVoice(chat.rate, v),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => _test(context, chat),
                        icon: Icon(Icons.volume_up, color: a.c1, size: 18),
                        label:
                            Text('Awaaz sunao', style: TextStyle(color: a.c1)),
                      ),
                    ),
                  ],
                ),
              ),
              _section('JAWAB KI LAMBAI', a.c1),
              SizedBox(
                width: double.infinity,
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
              _section('SUNNE KI BHASHA', a.c1),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                        value: 'hi_IN', label: Text('Hindi / Hinglish')),
                    ButtonSegment(value: 'en_IN', label: Text('English')),
                  ],
                  selected: {chat.locale},
                  onSelectionChanged: (s) => chat.setLocale(s.first),
                ),
              ),
              _section('PREMIUM', AppColors.gold),
              GlassCard(
                radius: 22,
                border: AppColors.gold,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                gradient: LinearGradient(colors: [
                  AppColors.gold.withOpacity(0.14),
                  Colors.transparent
                ]),
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  secondary: const Icon(Icons.workspace_premium,
                      color: AppColors.gold),
                  title: const Text('Premium (test mode)'),
                  subtitle: const Text('Sab agents aur tools unlock'),
                  value: chat.premium,
                  activeColor: AppColors.gold,
                  onChanged: (v) {
                    chat.setPremium(v);
                    if (!v && chat.agent.premium) chat.setAgent(kAgents.first);
                  },
                ),
              ),
              _section('DATA', a.c1),
              GlassCard(
                radius: 22,
                padding: const EdgeInsets.all(4),
                onTap: () {
                  chat.sessions.toList().forEach(chat.deleteSession);
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('History saaf ho gayi')));
                },
                child: const ListTile(
                  leading:
                      Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
                  title: Text('Saari chat history delete karo'),
                ),
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text('VEDANT AI  •  v1.0.0',
                    style: TextStyle(color: Colors.white30, fontSize: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
