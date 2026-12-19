import 'dart:io';
import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:url_launcher/url_launcher.dart';
import 'clock_service.dart';

class _App {
  final String name;
  final List<String> keys;
  final String package;
  final String scheme;
  final String web;
  const _App(this.name, this.keys, this.package, this.scheme, this.web);
}

class SocialService {
  static const _apps = [
    _App('YouTube', ['youtube', 'यूट्यूब', 'यूटयूब'], 'com.google.android.youtube',
        'vnd.youtube://', 'https://www.youtube.com'),
    _App('Facebook', ['facebook', 'फेसबुक'], 'com.facebook.katana',
        'fb://feed', 'https://www.facebook.com'),
    _App('Instagram', ['instagram', 'इंस्टाग्राम', 'insta'],
        'com.instagram.android', 'instagram://app', 'https://www.instagram.com'),
    _App(
        'WhatsApp',
        [
          'whatsapp', 'whatsap', 'watsapp', 'whatsup', 'whats app', 'whats up',
          'व्हाट्सएप', 'व्हाट्सऐप', 'वॉट्सऐप', 'वाट्सएप', 'वाट्सऐप',
          'व्हॉट्सएप', 'व्हाट्सअप', 'वॉट्सएप', 'वॉट्सअप', 'वाट्सअप',
          'व्हाट्स अप', 'व्हाट्स ऐप', 'वाट्स अप', 'वाट्स ऐप',
        ],
        'com.whatsapp',
        'whatsapp://send',
        'https://wa.me/'),
  ];

  static const _openWords = [
    'kholo', 'khol', 'open', 'chalu', 'start', 'खोल', 'खोलो', 'चालू', 'ओपन',
    'chalao', 'चलाओ', 'lagao', 'लगाओ', 'dikhao', 'दिखाओ', 'launch',
  ];
  static const _playWords = [
    'chalao', 'play', 'bajao', 'baja', 'sunao', 'lagao', 'चलाओ', 'बजाओ',
    'सुनाओ', 'लगाओ', 'प्ले'
  ];
  static const _songWords = [
    'gaana', 'gana', 'song', 'गाना', 'गाने', 'music', 'video'
  ];
  static const _filler = [
    'youtube', 'यूट्यूब', 'par', 'पर', 'mein', 'me', 'में', 'ka', 'ki', 'ke',
    'ko', 'ek', 'gaana', 'gana', 'song', 'गाना', 'गाने', 'music', 'video',
    'chalao', 'play', 'bajao', 'baja', 'sunao', 'चलाओ', 'बजाओ', 'सुनाओ',
    'lagao', 'लगाओ', 'प्ले', 'please', 'jarvis', 'friday', 'vedant',
  ];
  static const _callPhrases = [
    'call karo', 'call kar', 'call lagao', 'call laga', 'कॉल करो', 'कॉल कर',
    'कॉल लगाओ', 'phone lagao', 'phone karo', 'फोन लगाओ', 'फोन करो',
  ];

  static bool _has(String t, List<String> w) => w.any(t.contains);

  static _App? _appIn(String t) {
    final flat = t.replaceAll(' ', '');
    for (final a in _apps) {
      for (final k in a.keys) {
        if (t.contains(k) || flat.contains(k.replaceAll(' ', ''))) return a;
      }
    }
    return null;
  }

  static ClockCmd? parse(String text) {
    if (!Platform.isAndroid) return null;
    final t = text.toLowerCase().trim();
    final app = _appIn(t);
    final num = _number(t);

    if (app?.name == 'WhatsApp' && num != null) return _whatsappChat(t, num);

    if (num != null &&
        _has(t, ['call', 'कॉल', 'फोन', 'phone', 'dial', 'milao', 'मिलाओ'])) {
      return _call(num);
    }
    if (num == null && _has(t, _callPhrases)) {
      return ClockCmd('Dialer khol raha hoon, number daal lijiye.', () async {
        try {
          await AndroidIntent(action: 'android.intent.action.DIAL', data: 'tel:')
              .launch();
        } catch (_) {}
      });
    }

    if ((app?.name == 'YouTube' || _has(t, _songWords)) &&
        _has(t, _playWords)) {
      final q = _songQuery(t);
      if (q.isNotEmpty) return _youtubeSearch(q);
    }

    if (app != null) {
      if (_has(t, ['comment', 'कमेंट', 'reply', 'रिप्लाई', 'जवाब'])) {
        return ClockCmd(
            'Comment aur reply ka feature abhi nahi bana hai, ${app.name} khol deta hoon.',
            () => _open(app));
      }
      final words = t.split(RegExp(r'\s+'));
      // WhatsApp ke liye: ya to khulne wala shabd ho, ya chhota vakya,
      // ya vakya mein sirf app ka naam hi mukhya ho.
      if (_has(t, _openWords) || words.length <= 4 || app.name == 'WhatsApp') {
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
    final text = msg.isEmpty ? '' : '&text=${Uri.encodeComponent(msg)}';
    final direct = 'whatsapp://send?phone=$n$text';
    final web = msg.isEmpty
        ? 'https://wa.me/$n'
        : 'https://wa.me/$n?text=${Uri.encodeComponent(msg)}';
    return ClockCmd(
        msg.isEmpty
            ? 'WhatsApp par chat khol raha hoon.'
            : 'WhatsApp chat khol raha hoon, message likha hua hai, bhejna aapko hoga.',
        () async {
      // Pehle seedha whatsapp:// scheme, phir normal WhatsApp package, phir WhatsApp Business.
      if (await _tryLaunch(direct)) return;
      if (await _viewIntent(web, 'com.whatsapp')) return;
      if (await _viewIntent(web, 'com.whatsapp.w4b')) return;
      await _tryLaunch(web);
    });
  }

  static ClockCmd _call(String num) {
    return ClockCmd('Call laga raha hoon.', () async {
      var ok = false;
      try {
        final r = await FlutterPhoneDirectCaller.callNumber(num);
        ok = r == true;
      } catch (_) {}
      if (!ok) {
        try {
          await AndroidIntent(
                  action: 'android.intent.action.DIAL', data: 'tel:$num')
              .launch();
        } catch (_) {}
      }
    });
  }

  // canResolveActivity() hata diya gaya hai: Android 11+ par manifest mein
  // <queries> na ho to wo galat taur par false deta hai. Seedha launch karte
  // hain; app install na ho to exception aata hai aur false return hota hai.
  static Future<bool> _launcher(String pkg) async {
    try {
      await AndroidIntent(
        action: 'android.intent.action.MAIN',
        category: 'android.intent.category.LAUNCHER',
        package: pkg,
        flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
      ).launch();
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _tryLaunch(String url) async {
    try {
      return await launchUrl(Uri.parse(url),
          mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _viewIntent(String url, String package) async {
    try {
      await AndroidIntent(
        action: 'action_view',
        data: url,
        package: package,
        flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
      ).launch();
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _open(_App a) async {
    // Pehle seedha package se launcher intent.
    if (await _launcher(a.package)) return;
    if (a.name == 'WhatsApp' && await _launcher('com.whatsapp.w4b')) return;

    final schemes = <String>{
      a.scheme,
      '${a.name.toLowerCase()}://',
    };
    for (final s in schemes) {
      if (await _tryLaunch(s)) return;
    }
    await _tryLaunch(a.web);
  }

  static Future<void> _view(String url, String package) async {
    if (await _tryLaunch(url)) return;
    await _viewIntent(url, package);
  }
}
