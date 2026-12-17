import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/agents.dart';
import '../state/assistant_state.dart';
import '../state/chat_state.dart';
import '../theme.dart';
import '../widgets/glass.dart';
import '../widgets/orb.dart';
import '../widgets/premium_sheet.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent + 80,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _send() async {
    final text = _ctrl.text;
    _ctrl.clear();
    final f = context.read<ChatState>().sendMessage(text);
    _scrollDown();
    await f;
    _scrollDown();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Widget _agentPill(ChatState chat, Agent ag) {
    final locked = ag.premium && !chat.premium;
    final sel = chat.agent.id == ag.id;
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
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: sel ? ag.c1.withOpacity(0.2) : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: sel ? ag.c1 : Colors.white.withOpacity(0.14)),
        ),
        child: Row(
          children: [
            if (locked) ...[
              const Icon(Icons.lock, size: 13, color: AppColors.gold),
              const SizedBox(width: 4),
            ],
            Text(ag.name,
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: sel ? ag.c1 : Colors.white70)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatState>();
    final orb = context.watch<AssistantState>();
    final a = chat.agent;

    return SafeArea(
      child: Stack(
        children: [
          Column(
            children: [
              SizedBox(
                height: 56,
                child: Row(
                  children: [
                    Expanded(
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        children:
                            kAgents.map((ag) => _agentPill(chat, ag)).toList(),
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
                child: chat.messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Orb(state: OrbState.idle, agent: a, size: 190),
                            Text(a.name, style: orbitron(size: 18, color: a.c1)),
                            const SizedBox(height: 6),
                            Text('${a.name} se kuch bhi poochho...',
                                style: const TextStyle(color: Colors.white54)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.all(14),
                        itemCount: chat.messages.length + (chat.loading ? 1 : 0),
                        itemBuilder: (_, i) {
                          if (i == chat.messages.length) {
                            return _TypingDots(color: a.c1);
                          }
                          final m = chat.messages[i];
                          return _Bubble(
                              text: m.text, isUser: m.isUser, agent: a);
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: GlassCard(
                  radius: 30,
                  border: a.c1,
                  padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          minLines: 1,
                          maxLines: 4,
                          onSubmitted: (_) => _send(),
                          decoration: const InputDecoration(
                            hintText: 'Message likho...',
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.mic, color: a.c1),
                        onPressed: () =>
                            context.read<AssistantState>().toggleMic(),
                      ),
                      GestureDetector(
                        onTap: _send,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient:
                                LinearGradient(colors: [a.c1, a.c2]),
                            boxShadow: [
                              BoxShadow(
                                  color: a.c1.withOpacity(0.4), blurRadius: 12)
                            ],
                          ),
                          child: const Icon(Icons.arrow_upward,
                              color: Colors.black, size: 22),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (orb.orb != OrbState.idle)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => context.read<AssistantState>().stop(),
                child: Container(
                  color: AppColors.bg.withOpacity(0.94),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Orb(state: orb.orb, agent: a, size: 300),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(orb.transcript,
                            textAlign: TextAlign.center,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 16)),
                      ),
                      const SizedBox(height: 8),
                      const Text('Band karne ke liye tap karo',
                          style: TextStyle(color: Colors.white38)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final String text;
  final bool isUser;
  final Agent agent;
  const _Bubble(
      {required this.text, required this.isUser, required this.agent});

  @override
  Widget build(BuildContext context) {
    final maxW = MediaQuery.of(context).size.width * 0.78;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
        constraints: BoxConstraints(maxWidth: maxW),
        decoration: BoxDecoration(
          gradient: isUser
              ? LinearGradient(colors: [
                  agent.c1.withOpacity(0.55),
                  agent.c2.withOpacity(0.55),
                ])
              : null,
          color: isUser ? null : Colors.white.withOpacity(0.07),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isUser ? 20 : 5),
            bottomRight: Radius.circular(isUser ? 5 : 20),
          ),
          border: Border.all(
              color: isUser
                  ? Colors.white.withOpacity(0.2)
                  : agent.c1.withOpacity(0.4)),
          boxShadow: [
            BoxShadow(
                color: (isUser ? agent.c2 : agent.c1).withOpacity(0.15),
                blurRadius: 14)
          ],
        ),
        child: SelectableText(text,
            style: const TextStyle(fontSize: 15, height: 1.35)),
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  final Color color;
  const _TypingDots({required this.color});
  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              final v = ((_c.value * 3 - i) % 3).clamp(0.0, 1.0);
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withOpacity(0.3 + 0.7 * (1 - v)),
                  boxShadow: [
                    BoxShadow(
                        color: widget.color.withOpacity(0.5), blurRadius: 6)
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
