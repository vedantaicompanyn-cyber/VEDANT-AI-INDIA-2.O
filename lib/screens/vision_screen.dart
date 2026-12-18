import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../state/assistant_state.dart';
import '../state/chat_state.dart';
import '../theme.dart';
import '../widgets/glass.dart';

class VisionScreen extends StatefulWidget {
  const VisionScreen({super.key});
  @override
  State<VisionScreen> createState() => _VisionScreenState();
}

class _VisionScreenState extends State<VisionScreen> {
  static const String _key = String.fromEnvironment('GEMINI_API_KEY');
  final _picker = ImagePicker();
  final _q = TextEditingController(text: 'Is image me kya hai? Hinglish me batao.');
  File? _img;
  bool _busy = false;
  String _answer = '';

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource src) async {
    try {
      final x = await _picker.pickImage(
          source: src, maxWidth: 1280, imageQuality: 80);
      if (x == null) return;
      setState(() {
        _img = File(x.path);
        _answer = '';
      });
    } catch (e) {
      setState(() => _answer = 'Image nahi mili: $e');
    }
  }

  Future<void> _ask() async {
    if (_img == null || _busy) return;
    if (_key.isEmpty) {
      setState(() => _answer = 'GEMINI_API_KEY set nahi hai.');
      return;
    }
    setState(() {
      _busy = true;
      _answer = '';
    });
    try {
      final bytes = await _img!.readAsBytes();
      final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$_key');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': _q.text.trim()},
                    {
                      'inline_data': {
                        'mime_type': 'image/jpeg',
                        'data': base64Encode(bytes),
                      }
                    },
                  ]
                }
              ]
            }),
          )
          .timeout(const Duration(seconds: 60));
      if (res.statusCode != 200) {
        setState(() => _answer = 'Error ${res.statusCode}: ${res.body}');
      } else {
        final j = jsonDecode(res.body);
        final t = j['candidates']?[0]?['content']?['parts']?[0]?['text'];
        setState(() => _answer = (t ?? 'Jawab nahi mila').toString().trim());
      }
    } catch (e) {
      setState(() => _answer = 'Network error: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _speak() async {
    if (_answer.isEmpty) return;
    final chat = context.read<ChatState>();
    final av = context.read<AssistantState>();
    await av.voice.init();
    await av.voice.speak(_answer, rate: chat.rate, pitch: chat.pitch);
  }

  @override
  Widget build(BuildContext context) {
    final a = context.watch<ChatState>().agent;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AuroraBackground(
        c1: a.c1,
        c2: a.c2,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
            children: [
              Row(
                children: [
                  Pressable(
                    minSize: 44,
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.08),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.18)),
                      ),
                      child: const Icon(Icons.arrow_back_rounded, size: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('Camera Vision',
                      style: sora(size: 20, weight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 16),
              GlassCard(
                radius: AppRadius.card,
                padding: EdgeInsets.zero,
                child: SizedBox(
                  height: 320,
                  width: double.infinity,
                  child: _img == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_search_rounded,
                                size: 56, color: a.c1),
                            const SizedBox(height: 10),
                            Text('Photo chuno ya kheencho',
                                style: inter(
                                    size: 14,
                                    color: AppColors.textSecondary)),
                          ],
                        )
                      : ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppRadius.card),
                          child: Image.file(_img!, fit: BoxFit.cover),
                        ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: GlassPill(
                      onTap: () => _pick(ImageSource.camera),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.photo_camera_outlined, size: 18),
                          const SizedBox(width: 8),
                          Text('Camera',
                              style: inter(
                                  size: 14, weight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GlassPill(
                      onTap: () => _pick(ImageSource.gallery),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.photo_library_outlined, size: 18),
                          const SizedBox(width: 8),
                          Text('Gallery',
                              style: inter(
                                  size: 14, weight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GlassCard(
                radius: 22,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: TextField(
                  controller: _q,
                  minLines: 1,
                  maxLines: 3,
                  style: inter(size: 14.5),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Is photo ke bare me poochho...',
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Pressable(
                minSize: 52,
                onTap: _ask,
                child: Container(
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    gradient: LinearGradient(colors: [a.c1, a.c2]),
                    boxShadow: [
                      BoxShadow(
                          color: a.c1.withOpacity(0.4), blurRadius: 18),
                    ],
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.4, color: AppColors.onAcc),
                        )
                      : Text('Poochho',
                          style: sora(
                              size: 15,
                              weight: FontWeight.w700,
                              color: AppColors.onAcc)),
                ),
              ),
              if (_answer.isNotEmpty) ...[
                const SizedBox(height: 16),
                GlassCard(
                  radius: AppRadius.card,
                  border: a.c1,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('JAWAB',
                              style: label(size: 10, color: a.c1, em: 0.3)),
                          const Spacer(),
                          Pressable(
                            minSize: 44,
                            onTap: _speak,
                            child: const SizedBox(
                              width: 44,
                              height: 44,
                              child: Icon(Icons.volume_up_rounded, size: 22),
                            ),
                          ),
                        ],
                      ),
                      Text(_answer, style: inter(size: 15, height: 1.45)),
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
