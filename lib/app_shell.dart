import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/chat_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/tools_screen.dart';
import 'state/assistant_state.dart';
import 'state/chat_state.dart';
import 'widgets/glass.dart';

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
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _i = idx),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: sel ? c.withOpacity(0.16) : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: sel ? c : Colors.white38),
                const SizedBox(height: 2),
                Text(label,
                    style: TextStyle(
                        fontSize: 10.5,
                        color: sel ? c : Colors.white38,
                        fontWeight: sel ? FontWeight.w600 : FontWeight.w400)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = context.watch<ChatState>().agent;
    final active = context.watch<AssistantState>().orb != OrbState.idle;

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: AuroraBackground(
        c1: a.c1,
        c2: a.c2,
        child: IndexedStack(index: _i, children: _pages),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFF0C1322).withOpacity(0.72),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                ),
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
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: active ? 62 : 56,
                            height: active ? 62 : 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [a.c1, a.c2]),
                              boxShadow: [
                                BoxShadow(
                                    color: a.c1.withOpacity(active ? 0.8 : 0.5),
                                    blurRadius: active ? 28 : 18,
                                    spreadRadius: active ? 3 : 0)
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
        ),
      ),
    );
  }
}
