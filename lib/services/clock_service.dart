import 'dart:io';
import 'package:android_intent_plus/android_intent.dart';

class ClockCmd {
  final String reply;
  final Future<void> Function() run;
  ClockCmd(this.reply, this.run);
}

class ClockService {
  static ClockCmd? parse(String text) {
    if (!Platform.isAndroid) return null;
    final t = text.toLowerCase();

    final isTimer = t.contains('timer') || t.contains('टाइमर');
    final isAlarm = t.contains('alarm') ||
        t.contains('अलार्म') ||
        t.contains('alaram');

    if (isTimer) return _timer(t);
    if (isAlarm) return _alarm(t);
    return null;
  }

  static ClockCmd? _timer(String t) {
    int total = 0;
    int grab(String pattern) {
      final m = RegExp(pattern).firstMatch(t);
      return m == null ? 0 : int.parse(m.group(1)!);
    }

    total += grab(r'(\d+)\s*(?:hour|hours|hr|ghante|ghanta|घंटे|घंटा)') * 3600;
    total += grab(r'(\d+)\s*(?:minute|minutes|mins|min|minat|मिनट)') * 60;
    total += grab(r'(\d+)\s*(?:second|seconds|sec|सेकंड|सेकण्ड)');

    if (total <= 0) return null;

    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    final label = [
      if (h > 0) '$h ghanta',
      if (m > 0) '$m minute',
      if (s > 0) '$s second',
    ].join(' ');

    return ClockCmd('Theek hai, $label ka timer laga raha hoon.', () async {
      await AndroidIntent(
        action: 'android.intent.action.SET_TIMER',
        arguments: <String, dynamic>{
          'android.intent.extra.alarm.LENGTH': total,
          'android.intent.extra.alarm.MESSAGE': 'VEDANT AI timer',
          'android.intent.extra.alarm.SKIP_UI': true,
        },
      ).launch();
    });
  }

  static ClockCmd? _alarm(String t) {
    final m = RegExp(r'(\d{1,2})(?:\s*[:.]\s*(\d{2}))?\s*(?:baje|बजे|am|pm|a\.m|p\.m)?')
        .firstMatch(t);
    if (m == null) return null;

    int h = int.parse(m.group(1)!);
    final min = m.group(2) != null ? int.parse(m.group(2)!) : 0;
    if (h > 23 || min > 59) return null;

    final pm = RegExp(r'\bp\.?m\b').hasMatch(t);
    final am = RegExp(r'\ba\.?m\b').hasMatch(t);
    final subah = t.contains('subah') || t.contains('सुबह') || t.contains('morning');
    final dopahar = t.contains('dopahar') || t.contains('दोपहर') || t.contains('afternoon');
    final shaam = t.contains('shaam') || t.contains('शाम') || t.contains('evening');
    final raat = t.contains('raat') || t.contains('रात') || t.contains('night');

    if (h <= 12) {
      if (pm || shaam || dopahar) {
        if (h < 12) h += 12;
      } else if (raat) {
        if (h == 12) {
          h = 0;
        } else if (h >= 6) {
          h += 12;
        }
      } else if ((am || subah) && h == 12) {
        h = 0;
      }
    }

    final hh = h.toString().padLeft(2, '0');
    final mm = min.toString().padLeft(2, '0');

    return ClockCmd('Theek hai, $hh:$mm baje ka alarm laga raha hoon.', () async {
      await AndroidIntent(
        action: 'android.intent.action.SET_ALARM',
        arguments: <String, dynamic>{
          'android.intent.extra.alarm.HOUR': h,
          'android.intent.extra.alarm.MINUTES': min,
          'android.intent.extra.alarm.MESSAGE': 'VEDANT AI alarm',
          'android.intent.extra.alarm.SKIP_UI': true,
        },
      ).launch();
    });
  }
}
