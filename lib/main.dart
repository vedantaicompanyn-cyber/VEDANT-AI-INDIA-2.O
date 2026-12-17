import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_shell.dart';
import 'state/assistant_state.dart';
import 'state/chat_state.dart';
import 'theme.dart';

void main() {
  final chat = ChatState();
  final assistant = AssistantState(chat);
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider<ChatState>.value(value: chat),
      ChangeNotifierProvider<AssistantState>.value(value: assistant),
    ],
    child: const JarvisApp(),
  ));
}

class JarvisApp extends StatelessWidget {
  const JarvisApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Jarvis',
        debugShowCheckedModeBanner: false,
        theme: darkTheme(),
        home: const AppShell(),
      );
}
