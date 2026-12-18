import 'dart:io';
import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'clock_service.dart';

class _App {
  final String name;
  final List<String> keys;
  final String package;
  final String url;
  const _App(this.name, this.keys, this.package, this.url);
}

class SocialService {
  static const _apps = [
    _App('YouTube', ['youtube', 'यूट्यूब', 'यूट्यूब'], 'com.google.android.youtube',
        'https://www.youtube.com'),
    _App('Facebook', ['facebook', 'फेसबुक'], 'com.facebook.katana',
        'https://www.facebook.com'),
    _App('Instagram', ['instagram', 'इंस्टाग्राम', 'insta'],
        'com.instagram.android', 'https://www.instagram.com'),
    _App('WhatsApp', ['whatsapp', 'व्हाट्सएप', 'व्हाट्सऐप', 'whats app'],
        'com.whatsapp', 'https://wa.me/'),
  ];

  static const _openWords = [
    'kholo', 'khol', 'open', 'chalu', 'start', 'खोल', 'खोलो', 'चालू'
  ];
  static const _playWords = [
    'chalao', 'play', 'bajao', 'baja', 'sunao', 'चलाओ', 'बजाओ', 'सुनाओ', 'लगाओ', 'lagao'
  ];
  static const _songWords = ['gaana', 'gana', 'song', 'गाना', 'गाने', 'music', 'video'];
  static const _filler = [
    'youtube', 'यूट्यूब', 'par', 'पर', 'mein', 'me', 'में', 'ka', 'ki', 'ke',
    'ko', 'ek', 'gaana', 'gana', 'song', 'गाना', 'गाने', 'music', 'video',
    'chalao', 'play', 'bajao', 'baja', 'sunao', 'चलाओ', 'बजाओ', 'सुनाओ',
    'lagao', 'लगाओ', 'please', 'jarvis', 'friday', 'vedant',
  ];

  static bool _has(String t, List<String> w) => w.any(t.contains);

  static _App? _appIn(String t) {
    for (final a in _apps) {
      if (_has(t, a.keys)) return a;
    }
    return null;
  }

  static ClockCmd? parse(String text) {
    if (!Platform.isAndroid) return null;
    final t = text.toLowerCase();
    final app = _appIn(t);

    final num = _number(t);

    if (app?.name == 'WhatsApp' && num != null) return _whatsappChat(t, num);
    if (num != null && _has(t, ['call', 'कॉल', 'फोन', 'phone', 'dial', 'milao'])) {
      return _call(num);
    }

    if ((app?.name == 'YouTube' || _has(t, _songWords)) && _has(t, _playWords)) {
      final q = _songQuery(t);
      if (q.isNotEmpty) return _youtubeSearch(q);
    }

    if (app != null) {
      if (_has(t, ['comment', 'कमेंट', 'reply', 'रिप्लाई', 'जवाब'])) {
        return ClockCmd(
            'Comment aur reply ka feature abhi nahi bana hai, ${app.name} khol deta hoon.',
            () => _open(app));
      }
      if (_has(t, _openWords)) {
        return ClockCmd('${app.name} khol raha hoon.', () => _open(app));
      }
    }
    return null;
  }

  static String? _number(String t) {
    final m = RegExp(r'\+?\d[\d\s\-]{6,}\d').firstMatch(t);
    if (m == null) return null;
    final n = m.group(0)!.replaceAll(RegExp(r'[\s\-]'), '');
    return n.length >= 7 ? n : null;
  }

  static String _songQuery(String t) {
    var q = t;
    for (final w in _filler) {
      q = q.replaceAll(RegExp('(^|\\s)${RegExp.escape(w)}(?=\\s|\$)'), ' ');
    }
    return q.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static ClockCmd _youtubeSearch(String q) {
    final url =
        'https://www.youtube.com/results?search_query=${Uri.encodeQueryComponent(q)}';
    return ClockCmd('YouTube par $q dhundh raha hoon.', () async {
      await _view(url, 'com.google.android.youtube');
    });
  }

  static ClockCmd _whatsappChat(String t, String num) {
    var n = num.replaceAll('+', '');
    if (n.length == 10) n = '91$n';

    String msg = '';
    final m = RegExp(r'(message|msg|likho|मैसेज|लिखो)\s+(.+)$').firstMatch(t);
    if (m != null) {
      msg = m.group(2)!.replaceAll(RegExp(r'\d[\d\s\-]{6,}\d'), '').trim();
    }
    final url = msg.isEmpty
        ? 'https://wa.me/$n'
        : 'https://wa.me/$n?text=${Uri.encodeComponent(msg)}';
    return ClockCmd(
        msg.isEmpty
            ? 'WhatsApp par chat khol raha hoon.'
            : 'WhatsApp chat khol raha hoon, message likha hua hai, bhejna aapko hoga.',
        () async {
      await _view(url, 'com.whatsapp');
    });
  }

  static ClockCmd _call(String num) {
    return ClockCmd('Call laga raha hoon.', () async {
      try {
        await FlutterPhoneDirectCaller.callNumber(num);
      } catch (_) {}
    });
  }

  static Future<void> _open(_App a) => _view(a.url, a.package);

  static Future<void> _view(String url, String package) async {
    try {
      await AndroidIntent(
        action: 'action_view',
        data: url,
        package: package,
      ).launch();
    } catch (_) {
      try {
        await AndroidIntent(action: 'action_view', data: url).launch();
      } catch (_) {}
    }
  }
}
