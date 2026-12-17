import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService {
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  String locale = 'hi_IN';

  void Function(String status)? onStatus;
  void Function(String error)? onError;

  Future<bool> init() async {
    if (_ready) return true;
    _ready = await _stt.initialize(
      onStatus: (s) => onStatus?.call(s),
      onError: (e) => onError?.call(e.errorMsg),
    );
    await _tts.awaitSpeakCompletion(true);
    return _ready;
  }

  Future<void> listen({
    required void Function(String) onPartial,
    required void Function(String) onFinal,
  }) async {
    await _stt.listen(
      localeId: locale,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
      ),
      onResult: (r) {
        if (r.finalResult) {
          onFinal(r.recognizedWords);
        } else {
          onPartial(r.recognizedWords);
        }
      },
    );
  }

  Future<void> speak(String text,
      {double rate = 0.5, double pitch = 1.0}) async {
    final clean = text.replaceAll(RegExp(r'[*#`_>]'), '').trim();
    if (clean.isEmpty) return;
    final isHindi = RegExp(r'[\u0900-\u097F]').hasMatch(clean);
    await _tts.setLanguage(isHindi ? 'hi-IN' : 'en-IN');
    await _tts.setSpeechRate(rate);
    await _tts.setPitch(pitch);
    await _tts.speak(clean);
  }

  Future<void> stopAll() async {
    await _stt.cancel();
    await _tts.stop();
  }
}
