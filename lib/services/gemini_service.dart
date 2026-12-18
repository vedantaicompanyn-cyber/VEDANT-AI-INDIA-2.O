import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class GeminiService {
  static const _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const model = 'gemini-3.5-flash-lite';

  static const List<String> models = [
    'gemini-3.5-flash-lite',
    'gemini-3.8-flash',
    'gemini-3.6-flash',
    'gemini-3.1-flash-lite',
    'gemini-flash-latest',
  ];

  static String? _good;
  static String get current => _good ?? model;

  static bool _retryable(int code) =>
      code == 404 || code == 408 || code == 429 || code >= 500;

  Future<String> _post(Map<String, dynamic> body, int timeoutSec) async {
    if (_apiKey.isEmpty) {
      return 'API key set nahi hai (GEMINI_API_KEY secret check karo).';
    }

    final order = <String>[
      if (_good != null) _good!,
      ...models.where((m) => m != _good),
    ];

    String lastError = 'Jawab nahi mila';

    for (final m in order) {
      final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$m:generateContent');
      try {
        final res = await http
            .post(uri,
                headers: {
                  'Content-Type': 'application/json',
                  'x-goog-api-key': _apiKey,
                },
                body: jsonEncode(body))
            .timeout(Duration(seconds: timeoutSec));

        if (res.statusCode != 200) {
          lastError = 'Error ${res.statusCode}: ${res.body}';
          if (_retryable(res.statusCode)) {
            if (_good == m) _good = null;
            continue;
          }
          return lastError;
        }

        final data = jsonDecode(res.body);
        final parts = data['candidates']?[0]?['content']?['parts'];
        if (parts == null || (parts as List).isEmpty) {
          final block = data['promptFeedback']?['blockReason'];
          return block != null
              ? 'Ye sawaal block ho gaya ($block).'
              : 'Jawab khaali aaya, dobara try karo.';
        }
        final text = parts
            .map((p) => (p['text'] ?? '').toString())
            .join('')
            .trim();
        if (text.isEmpty) {
          lastError = 'Jawab khaali aaya.';
          continue;
        }
        _good = m;
        return text;
      } catch (e) {
        lastError = 'Network error: $e';
      }
    }
    return lastError;
  }

  Future<String> send({
    required List<Map<String, String>> history,
    required String systemPrompt,
    int timeoutSec = 30,
  }) {
    return _post({
      'system_instruction': {
        'parts': [
          {'text': systemPrompt}
        ]
      },
      'contents': history
          .map((m) => {
                'role': m['role'],
                'parts': [
                  {'text': m['text']}
                ]
              })
          .toList(),
    }, timeoutSec);
  }

  Future<String> askImage({
    required Uint8List bytes,
    required String mime,
    required String question,
    required String systemPrompt,
    int timeoutSec = 60,
  }) {
    return _post({
      'system_instruction': {
        'parts': [
          {'text': systemPrompt}
        ]
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': question},
            {
              'inline_data': {
                'mime_type': mime,
                'data': base64Encode(bytes),
              }
            }
          ]
        }
      ],
    }, timeoutSec);
  }
}
