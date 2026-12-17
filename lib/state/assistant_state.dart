import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/command_service.dart';
import '../services/voice_service.dart';
import 'chat_state.dart';

enum OrbState { idle, listening, thinking, speaking }

class AssistantState extends ChangeNotifier {
  AssistantState(this.chat) {
    _load();
  }

  final ChatState chat;
  final VoiceService voice = VoiceService();

  OrbState orb = OrbState.idle;
  String transcript = '';
  bool handsFree = false;
  bool _cancelled = false;

  Future<void> _load() async {
    try {
      final p = await SharedPreferences.getInstance();
      handsFree = p.getBool('handsFree') ?? false;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setHandsFree(bool v) async {
    handsFree = v;
    notifyListeners();
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool('handsFree', v);
    } catch (_) {}
  }

  Future<void> toggleMic() async {
    if (orb != OrbState.idle) {
      await stop();
      return;
    }
    _cancelled = false;
    await _listen();
  }

  Future<void> _listen() async {
    voice.onStatus = (s) {
      if ((s == 'done' || s == 'notListening') && orb == OrbState.listening) {
        Future.delayed(const Duration(milliseconds: 900), () {
          if (orb == OrbState.listening && !_cancelled) stop();
        });
      }
    };
    voice.onError = (_) {
      if (orb == OrbState.listening) stop();
    };

    final ok = await voice.init();
    if (!ok) {
      orb = OrbState.idle;
      transcript = 'Mic permission ya speech service nahi mili';
      notifyListeners();
      return;
    }

    orb = OrbState.listening;
    transcript = handsFree ? 'Sun raha hoon (hands-free)...' : 'Sun raha hoon...';
    notifyListeners();

    voice.locale = chat.locale;
    await voice.listen(
      onPartial: (t) {
        if (t.isNotEmpty) {
          transcript = t;
          notifyListeners();
        }
      },
      onFinal: _handleFinal,
    );
  }

  Future<void> _handleFinal(String text) async {
    if (_cancelled) return;
    final t = text.trim();
    if (t.isEmpty) {
      await stop();
      return;
    }
    if (handsFree && CommandService.isStop(t)) {
      await stop();
      return;
    }

    transcript = t;
    orb = OrbState.thinking;
    notifyListeners();

    final cmd = CommandService.parse(t, hindi: chat.locale == 'hi_IN');
    if (cmd != null) {
      orb = OrbState.speaking;
      transcript = cmd.reply;
      notifyListeners();
      await voice.speak(cmd.reply, rate: chat.rate, pitch: chat.pitch);
      if (_cancelled) return;
      await cmd.run();
      await stop();
      return;
    }

    final reply = await chat.sendMessage(t);
    if (_cancelled) return;
    if (reply.isEmpty) {
      await stop();
      return;
    }

    orb = OrbState.speaking;
    transcript = reply;
    notifyListeners();

    await voice.speak(reply, rate: chat.rate, pitch: chat.pitch);
    if (_cancelled) return;

    if (handsFree) {
      await _listen();
    } else {
      await stop();
    }
  }

  Future<void> stop() async {
    _cancelled = true;
    await voice.stopAll();
    orb = OrbState.idle;
    transcript = '';
    notifyListeners();
  }
}
