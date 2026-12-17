import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/chat_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/tools_screen.dart';
import 'state/assistant_state.dart';
import 'state/chat_state.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _i = 0;

  static const _pages = [
    HomeScreen(),
    ChatScreen(),
    ToolsScreen(),
    HistoryScreen(),
  ];

  Widget _item(IconData icon, String label, int idx, Color c) {
    final sel = _i == idx;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _i = idx),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: sel ? c : Colors.white38),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    fontSize: 11, color: sel ? c : Colors.white38)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = context.watch<ChatState>().agent;
    final active = context.watch<AssistantState>().orb != OrbState.idle;

    return Scaffold(
      body: IndexedStack(index: _i, children: _pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0C1322),
          border: Border(top: BorderSide(color: Colors.white10)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: [
                _item(Icons.blur_circular, 'Home', 0, a.c1),
                _item(Icons.chat_bubble_outline, 'Chat', 1, a.c1),
                Expanded(
                  child: Center(
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _i = 0);
                        context.read<AssistantState>().toggleMic();
                      },
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: [a.c1, a.c2]),
                          boxShadow: [
                            BoxShadow(
                                color: a.c1.withOpacity(0.55), blurRadius: 18)
                          ],
                        ),
                        child: Icon(active ? Icons.stop : Icons.mic,
                            color: Colors.black, size: 28),
                      ),
                    ),
                  ),
                ),
                _item(Icons.apps, 'Tools', 2, a.c1),
                _item(Icons.history, 'History', 3, a.c1),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
