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
  static const List<String> _models = [
    'gemini-3.8-flash',
    'gemini-3.6-flash',
    'gemini-3.5-flash-lite',
    'gemini-3.1-flash-lite',
    'gemini-flash-latest',
  ];
  static String? _goodModel;

  final _picker = ImagePicker();
  final _q =
      TextEditingController(text: 'Is image me kya hai? Hinglish me batao.');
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

  Future<String> _callModel(String model, String b64) async {
    final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent');
    final res = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': _key,
          },
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': _q.text.trim()},
                  {
                    'inline_data': {
                      'mime_type': 'image/jpeg',
                      'data': b64,
                    }
                  },
                ]
              }
            ]
          }),
        )
        .timeout(const Duration(seconds: 60));
    if (res.statusCode != 200) {
      throw _ModelError(res.statusCode, res.body);
    }
    final j = jsonDecode(res.body);
    final t = j['candidates']?[0]?['content']?['parts']?[0]?['text'];
    if (t == null) throw _ModelError(204, 'Jawab nahi mila');
    return t.toString().trim();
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
      final b64 = base64Encode(await _img!.readAsBytes());
      final order = <String>[
        if (_goodModel != null) _goodModel!,
        ..._models.where((m) => m != _goodModel),
      ];
      String? lastErr;
      String? result;
      for (final m in order) {
        try {
          result = await _callModel(m, b64);
          _goodModel = m;
          break;
        } on _ModelError catch (e) {
          lastErr = 'Error ${e.code}: ${e.body}';
          if (e.code == 400 || e.code == 401 || e.code == 403) break;
        } catch (e) {
          lastErr = 'Network error: $e';
        }
      }
      setState(() => _answer = result ?? (lastErr ?? 'Jawab nahi mila'));
    } catch (e) {
      setState(() => _answer = 'Error: $e');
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

class _ModelError implements Exception {
  final int code;
  final String body;
  _ModelError(this.code, this.body);
}
