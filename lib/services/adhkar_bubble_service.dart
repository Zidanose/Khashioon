import 'dart:io';

import 'package:flutter/services.dart';

/// خدمة إظهار فقاعة الأذكار الجانبية (تشبه فقاعة ماسنجر) فوق شاشة الهاتف على أندرويد.
class AdhkarBubbleService {
  AdhkarBubbleService._();

  static const _channel = MethodChannel('com.fathakkir/adhkar_bubble');

  static Future<bool> hasOverlayPermission() async {
    if (!Platform.isAndroid) return false;
    try {
      return (await _channel.invokeMethod<bool>('hasOverlayPermission')) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> requestOverlayPermission() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('requestOverlayPermission');
    } catch (_) {}
  }

  static Future<bool> showSideBubble({
    required String text,
    int seconds = 5,
  }) async {
    if (!Platform.isAndroid) return false;
    try {
      return (await _channel.invokeMethod<bool>('showSideBubble', {
            'text': text,
            'seconds': seconds,
          })) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// جدولة التذكير الصوتي الخلفي («صلِّ على النبي» / «وحّد الله») كل فترة محددة.
  static Future<void> scheduleVoiceDhikr({
    required bool enabled,
    required int intervalMinutes,
  }) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('scheduleVoiceDhikr', {
        'enabled': enabled,
        'intervalMinutes': intervalMinutes,
      });
    } catch (_) {}
  }

  /// نطق تذكير فوري بالصلاة على النبي ﷺ وتوحيد الله للتجربة.
  static Future<void> speakVoiceDhikrNow({String? text}) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('speakVoiceDhikrNow', {
        'text': text ?? 'صلِّ على النبي محمد، وحّد الله، لا إله إلا الله',
      });
    } catch (_) {}
  }
}
