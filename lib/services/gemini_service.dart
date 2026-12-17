import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class GeminiService {
  static const _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const model = 'gemini-3.5-flash-lite';

  Future<String> _post(Map<String, dynamic> body, int timeoutSec) async {
    if (_apiKey.isEmpty) {
      return 'API key set nahi hai (GEMINI_API_KEY secret check karo).';
    }
    final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent');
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
        return 'Error ${res.statusCode}: ${res.body}';
      }
      final data = jsonDecode(res.body);
      return data['candidates'][0]['content']['parts'][0]['text'] as String;
    } catch (e) {
      return 'Network error: $e';
    }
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
