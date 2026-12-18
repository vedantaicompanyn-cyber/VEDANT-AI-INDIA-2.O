import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService {
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;
  bool _fired = false;

  String locale = 'hi_IN';
  void Function(String)? onStatus;
  void Function(String)? onError;
  List<Map<String, String>> voices = [];

  Future<bool> init() async {
    if (_ready) return true;
    try {
      _ready = await _stt.initialize(
        onStatus: (s) => onStatus?.call(s),
        onError: (e) => onError?.call(e.errorMsg),
      );
      await _tts.awaitSpeakCompletion(true);
    } catch (_) {
      _ready = false;
    }
    return _ready;
  }

  Future<List<Map<String, String>>> loadVoices() async {
    if (voices.isNotEmpty) return voices;
    try {
      final r = await _tts.getVoices;
      final list = (r as List)
          .map<Map<String, String>>(
              (e) => {'name': '${e['name']}', 'locale': '${e['locale']}'})
          .toList();
      list.sort((a, b) {
        final c = a['locale']!.compareTo(b['locale']!);
        return c != 0 ? c : a['name']!.compareTo(b['name']!);
      });
      voices = list;
    } catch (_) {}
    return voices;
  }

  String? localeOf(String? name) {
    if (name == null) return null;
    for (final v in voices) {
      if (v['name'] == name) return v['locale'];
    }
    return null;
  }

  Future<void> listen({
    required void Function(String) onPartial,
    required void Function(String) onFinal,
  }) async {
    _fired = false;
    try {
      await _tts.stop();
      await _stt.listen(
        localeId: locale,
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
        ),
        onResult: (r) {
          final t = r.recognizedWords;
          if (r.finalResult) {
            if (_fired) return;
            _fired = true;
            onFinal(t);
          } else {
            onPartial(t);
          }
        },
      );
    } catch (_) {
      onError?.call('listen_failed');
    }
  }

  Future<void> speak(
    String text, {
    double rate = 0.5,
    double pitch = 1.0,
    String? voiceName,
  }) async {
    try {
      await _stt.stop();
      String lang;
      if (voiceName != null && voiceName.isNotEmpty) {
        if (voices.isEmpty) await loadVoices();
        lang = (localeOf(voiceName) ?? 'en-IN').replaceAll('_', '-');
        await _tts.setLanguage(lang);
        await _tts.setVoice({'name': voiceName, 'locale': lang});
      } else {
        final hasDeva = RegExp(r'[\u0900-\u097F]').hasMatch(text);
        await _tts.setLanguage(hasDeva ? 'hi-IN' : locale.replaceAll('_', '-'));
      }
      await _tts.setSpeechRate(rate);
      await _tts.setPitch(pitch);
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> stopAll() async {
    try {
      await _stt.cancel();
      await _tts.stop();
    } catch (_) {}
  }
}
