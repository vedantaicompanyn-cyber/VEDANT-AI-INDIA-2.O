import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../services/gemini_service.dart';
import '../state/assistant_state.dart';
import '../state/chat_state.dart';
import '../theme.dart';
import '../widgets/glass.dart';

class VisionScreen extends StatefulWidget {
  const VisionScreen({super.key});
  @override
  State<VisionScreen> createState() => _VisionScreenState();
}

class _VisionScreenState extends State<VisionScreen>
    with SingleTickerProviderStateMixin {
  final _picker = ImagePicker();
  final _q = TextEditingController();
  Uint8List? _bytes;
  String _mime = 'image/jpeg';
  String _answer = '';
  bool _busy = false;

  late final AnimationController _scan = AnimationController(
      vsync: this, duration: const Duration(seconds: 2))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _scan.dispose();
    _q.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource src) async {
    try {
      final x = await _picker.pickImage(
          source: src, maxWidth: 1280, imageQuality: 85);
      if (x == null) return;
      final b = await x.readAsBytes();
      setState(() {
        _bytes = b;
        _answer = '';
        _mime = x.mimeType ??
            (x.path.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg');
      });
    } catch (e) {
      setState(() => _answer = 'Photo nahi mili: $e');
    }
  }

  Future<void> _ask() async {
    if (_bytes == null || _busy) return;
    FocusScope.of(context).unfocus();
    final chat = context.read<ChatState>();
    setState(() {
      _busy = true;
      _answer = '';
    });
    final q = _q.text.trim().isEmpty
        ? 'Is photo me kya hai? Hinglish me saaf samjhao.'
        : _q.text.trim();
    final out = await GeminiService().askImage(
      bytes: _bytes!,
      mime: _mime,
      question: q,
      systemPrompt:
          '${chat.agent.prompt}\nAnswer about the image clearly and briefly. Reply in the same language as the question (Hindi, English or Hinglish).',
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _answer = out;
    });
  }

  Future<void> _speak() async {
    final chat = context.read<ChatState>();
    final av = context.read<AssistantState>();
    await av.voice.init();
    await av.voice.speak(_answer, rate: chat.rate, pitch: chat.pitch);
  }

  Widget _srcButton(IconData icon, String label, ImageSource src, Color c) {
    return Expanded(
      child: GlassCard(
        radius: 18,
        border: c,
        padding: const EdgeInsets.symmetric(vertical: 14),
        onTap: () => _pick(src),
        child: Column(
          children: [
            Icon(icon, color: c),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: c, fontSize: 12.5)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = context.watch<ChatState>().agent;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('CAMERA VISION')),
      body: AuroraBackground(
        c1: a.c1,
        c2: a.c2,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 56, 16, 28),
            children: [
              GlassCard(
                radius: 24,
                border: a.c1,
                padding: EdgeInsets.zero,
                child: SizedBox(
                  height: 280,
                  child: _bytes == null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.center_focus_strong,
                                  size: 56, color: a.c1.withOpacity(0.7)),
                              const SizedBox(height: 8),
                              const Text('Photo lo ya gallery se chuno',
                                  style: TextStyle(color: Colors.white54)),
                            ],
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.memory(_bytes!, fit: BoxFit.cover),
                              if (_busy)
                                AnimatedBuilder(
                                  animation: _scan,
                                  builder: (_, __) => Align(
                                    alignment:
                                        Alignment(0, -1 + 2 * _scan.value),
                                    child: Container(
                                      height: 3,
                                      decoration: BoxDecoration(
                                        color: a.c1,
                                        boxShadow: [
                                          BoxShadow(
                                              color: a.c1.withOpacity(0.9),
                                              blurRadius: 14)
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _srcButton(
                      Icons.photo_camera, 'Camera', ImageSource.camera, a.c1),
                  const SizedBox(width: 12),
                  _srcButton(Icons.photo_library_outlined, 'Gallery',
                      ImageSource.gallery, a.c2),
                ],
              ),
              const SizedBox(height: 14),
              GlassCard(
                radius: 20,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: TextField(
                  controller: _q,
                  minLines: 1,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Kya poochna hai? (khali = "ye kya hai?")',
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [a.c1, a.c2]),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(color: a.c1.withOpacity(0.35), blurRadius: 16)
                    ],
                  ),
                  child: TextButton.icon(
                    onPressed: (_bytes == null || _busy) ? null : _ask,
                    icon: const Icon(Icons.auto_awesome, color: Colors.black),
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(_busy ? 'Dekh raha hoon...' : 'Poochho',
                          style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ),
              if (_answer.isNotEmpty) ...[
                const SizedBox(height: 16),
                GlassCard(
                  radius: 22,
                  border: a.c1,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectableText(_answer,
                          style: const TextStyle(fontSize: 15, height: 1.4)),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _speak,
                          icon: Icon(Icons.volume_up, color: a.c1, size: 18),
                          label: Text('Bol ke sunao',
                              style: TextStyle(color: a.c1)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
