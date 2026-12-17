import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/agents.dart';
import '../models/message.dart';
import '../state/chat_state.dart';
import '../theme.dart';

String _fmt(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(t.day)}/${two(t.month)}  ${two(t.hour)}:${two(t.minute)}';
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.watch<ChatState>().agent;
    return SafeArea(
      child: DefaultTabController(
        length: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text('HISTORY',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                      color: a.c1)),
            ),
            TabBar(
              indicatorColor: a.c1,
              labelColor: a.c1,
              unselectedLabelColor: Colors.white54,
              tabs: const [
                Tab(text: 'App History'),
                Tab(text: 'Smart Memory'),
              ],
            ),
            const Expanded(
              child: TabBarView(
                children: [_HistoryList(), MemoryView()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryList extends StatelessWidget {
  const _HistoryList();

  void _showChat(BuildContext context, ChatSession s) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0C1322),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: s.messages
              .map((m) => Align(
                    alignment:
                        m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(10),
                      constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75),
                      decoration: BoxDecoration(
                        color: m.isUser
                            ? AppColors.secondary.withOpacity(0.5)
                            : AppColors.glass,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(m.text),
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatState>();
    final hasCurrent = chat.messages.isNotEmpty;
    final items = <ChatSession>[
      if (hasCurrent)
        ChatSession(
          title: chat.messages
              .firstWhere((m) => m.isUser, orElse: () => chat.messages.first)
              .text,
          agentId: chat.agent.id,
          messages: chat.messages,
          time: chat.messages.last.time,
        ),
      ...chat.sessions,
    ];

    if (items.isEmpty) {
      return const Center(
          child: Text('Abhi koi history nahi',
              style: TextStyle(color: Colors.white54)));
    }

    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (_, i) {
        final s = items[i];
        final isCurrent = hasCurrent && i == 0;
        final ag = kAgents.firstWhere((x) => x.id == s.agentId,
            orElse: () => kAgents.first);
        final tile = ListTile(
          leading: CircleAvatar(
            backgroundColor: ag.c1.withOpacity(0.2),
            child: Text(ag.name[0], style: TextStyle(color: ag.c1)),
          ),
          title: Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(
              '${isCurrent ? "Abhi ki chat • " : ""}${ag.name} • ${_fmt(s.time)}'),
          onTap: () => _showChat(context, s),
        );
        if (isCurrent) return tile;
        return Dismissible(
          key: ObjectKey(s),
          background: Container(color: Colors.red.withOpacity(0.5)),
          onDismissed: (_) => chat.deleteSession(s),
          child: tile,
        );
      },
    );
  }
}

class MemoryScreen extends StatelessWidget {
  const MemoryScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Smart Memory')),
        body: const MemoryView(),
      );
}

class MemoryView extends StatelessWidget {
  const MemoryView({super.key});

  void _add(BuildContext context, ChatState chat) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (dctx) => AlertDialog(
        title: const Text('Nayi yaad'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Jaise: meri car red hai'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              chat.addMemory(ctrl.text);
              Navigator.pop(dctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatState>();
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            'Bolo: "yaad rakh meri car red hai" ya neeche + dabao.',
            style: TextStyle(color: Colors.white54, fontSize: 12.5),
          ),
        ),
        Row(
          children: [
            TextButton.icon(
              onPressed: () => _add(context, chat),
              icon: const Icon(Icons.add),
              label: const Text('Yaad jodo'),
            ),
            const Spacer(),
            if (chat.memories.isNotEmpty)
              TextButton(
                onPressed: chat.clearMemory,
                child: const Text('Clear all',
                    style: TextStyle(color: Colors.redAccent)),
              ),
          ],
        ),
        Expanded(
          child: chat.memories.isEmpty
              ? const Center(
                  child: Text('Abhi kuch yaad nahi',
                      style: TextStyle(color: Colors.white54)))
              : ListView(
                  children: chat.memories
                      .map((m) => ListTile(
                            leading: Icon(Icons.psychology_outlined,
                                color: chat.agent.c1),
                            title: Text(m),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => chat.removeMemory(m),
                            ),
                          ))
                      .toList(),
                ),
        ),
      ],
    );
  }
}
