import 'dart:io';
import 'package:android_intent_plus/android_intent.dart';
import 'package:torch_light/torch_light.dart';
import 'package:volume_controller/volume_controller.dart';
import 'clock_service.dart';

class PhoneService {
  static bool _torchOn = false;

  static bool _has(String t, List<String> words) =>
      words.any((w) => t.contains(w));

  static ClockCmd? parse(String text) {
    if (!Platform.isAndroid) return null;
    final t = text.toLowerCase();

    if (_has(t, ['torch', 'flashlight', 'flash light', 'टॉर्च', 'फ्लैशलाइट'])) {
      return _torch(t);
    }
    if (_has(t, ['volume', 'वॉल्यूम', 'awaaz', 'आवाज़'])) {
      final v = _volume(t);
      if (v != null) return v;
    }
    if (_has(t, ['bluetooth', 'ब्लूटूथ'])) {
      return _settings('android.settings.BLUETOOTH_SETTINGS', 'Bluetooth');
    }
    if (_has(t, ['wifi', 'wi-fi', 'wi fi', 'वाईफाई', 'वाई-फाई'])) {
      return _settings('android.settings.WIFI_SETTINGS', 'WiFi');
    }
    if (_has(t, ['airplane', 'flight mode', 'एयरप्लेन'])) {
      return _settings('android.settings.AIRPLANE_MODE_SETTINGS', 'Airplane mode');
    }
    if (_has(t, ['location', 'gps', 'लोकेशन'])) {
      return _settings('android.settings.LOCATION_SOURCE_SETTINGS', 'Location');
    }
    if (_has(t, ['brightness', 'ब्राइटनेस'])) {
      return _settings('android.settings.DISPLAY_SETTINGS', 'Display aur brightness');
    }
    return null;
  }

  static ClockCmd _torch(String t) {
    final off = _has(t, ['off', 'band', 'bandh', 'बंद', 'बन्द', 'bujha', 'बुझा']);
    if (off) {
      return ClockCmd('Torch band kar raha hoon.', () async {
        try {
          await TorchLight.disableTorch();
          _torchOn = false;
        } catch (_) {}
      });
    }
    return ClockCmd('Torch on kar raha hoon.', () async {
      try {
        await TorchLight.enableTorch();
        _torchOn = true;
      } catch (_) {}
    });
  }

  static ClockCmd? _volume(String t) {
    final vc = VolumeController.instance;

    if (_has(t, ['mute', 'silent', 'म्यूट', 'chup', 'चुप'])) {
      return ClockCmd('Volume mute kar raha hoon.', () async {
        await vc.setMute(true);
      });
    }
    if (_has(t, ['unmute', 'अनम्यूट'])) {
      return ClockCmd('Volume wapas chalu kar raha hoon.', () async {
        await vc.setMute(false);
      });
    }
    if (_has(t, ['full', 'max', 'poora', 'pura', 'पूरा', 'फुल'])) {
      return ClockCmd('Volume full kar raha hoon.', () async {
        await vc.setVolume(1.0);
      });
    }

    final n = RegExp(r'(\d{1,3})').firstMatch(t);
    if (n != null) {
      final p = int.parse(n.group(1)!).clamp(0, 100);
      return ClockCmd('Volume $p percent kar raha hoon.', () async {
        await vc.setVolume(p / 100);
      });
    }
    if (_has(t, ['badhao', 'badha', 'increase', 'up', 'zyada', 'tez', 'बढ़ा', 'बढ़ाओ'])) {
      return ClockCmd('Volume badha raha hoon.', () async {
        final c = await vc.getVolume();
        await vc.setVolume((c + 0.2).clamp(0.0, 1.0));
      });
    }
    if (_has(t, ['kam', 'ghatao', 'ghata', 'decrease', 'down', 'dheema', 'कम', 'घटा'])) {
      return ClockCmd('Volume kam kar raha hoon.', () async {
        final c = await vc.getVolume();
        await vc.setVolume((c - 0.2).clamp(0.0, 1.0));
      });
    }
    return null;
  }

  static ClockCmd _settings(String action, String name) {
    return ClockCmd('$name ki settings khol raha hoon.', () async {
      try {
        await AndroidIntent(action: action).launch();
      } catch (_) {}
    });
  }
}
