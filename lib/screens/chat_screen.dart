import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/agents.dart';
import '../state/assistant_state.dart';
import '../state/chat_state.dart';
import '../theme.dart';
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
                            horizontal: 12, vertical: 8),
                        children: kAgents.map((ag) {
                          final locked = ag.premium && !chat.premium;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              avatar: locked
                                  ? const Icon(Icons.lock,
                                      size: 14, color: AppColors.gold)
                                  : null,
                              label: Text(ag.name),
                              selected: chat.agent.id == ag.id,
                              selectedColor: ag.c1.withOpacity(0.28),
                              onSelected: (_) {
                                if (locked) {
                                  showUpgradeSheet(context);
                                } else {
                                  chat.setAgent(ag);
                                }
                              },
                            ),
                          );
                        }).toList(),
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
                        child: Text('${a.name} se kuch bhi poochho...',
                            style: const TextStyle(color: Colors.white54)))
                    : ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.all(12),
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
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        minLines: 1,
                        maxLines: 4,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          hintText: 'Message likho...',
                          filled: true,
                          fillColor: AppColors.glass,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.mic, color: a.c1),
                      onPressed: () =>
                          context.read<AssistantState>().toggleMic(),
                    ),
                    IconButton(
                      icon: Icon(Icons.send, color: a.c1),
                      onPressed: _send,
                    ),
                  ],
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
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: BoxDecoration(
          gradient: isUser
              ? LinearGradient(colors: [
                  agent.c2.withOpacity(0.9),
                  agent.c2.withOpacity(0.5),
                ])
              : null,
          color: isUser ? null : AppColors.glass,
          borderRadius: BorderRadius.circular(20),
          border:
              isUser ? null : Border.all(color: agent.c1.withOpacity(0.5)),
        ),
        child: SelectableText(text, style: const TextStyle(fontSize: 15)),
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
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
