import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// خدمة التحكم التلقائي بوضع الصامت / عدم الإزعاج على أندرويد.
/// على iOS والويب تعيد القيم الافتراضية بأمان دون أخطاء.
class DndService {
  DndService._();

  static const MethodChannel _channel = MethodChannel('com.fathakkir/dnd');

  static bool get isAndroidSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool get isIos =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static Future<bool> hasPolicyAccess() async {
    if (!isAndroidSupported) return false;
    try {
      final granted = await _channel.invokeMethod<bool>('hasPolicyAccess');
      return granted ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<void> openPolicySettings() async {
    if (!isAndroidSupported) return;
    try {
      await _channel.invokeMethod<bool>('openPolicySettings');
    } on PlatformException {
      // تجاهل آمن
    } on MissingPluginException {
      // تجاهل آمن
    }
  }

  /// تفعيل الصامت الكامل (عدم الإزعاج) عند بدء الصلاة.
  static Future<bool> enablePrayerDnd() async {
    if (!isAndroidSupported) return false;
    try {
      final ok = await _channel.invokeMethod<bool>('enablePrayerDnd');
      return ok ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// استعادة وضع الهاتف الطبيعي فور إنهاء الصلاة.
  static Future<bool> restoreDnd() async {
    if (!isAndroidSupported) return false;
    try {
      final ok = await _channel.invokeMethod<bool>('restoreDnd');
      return ok ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
