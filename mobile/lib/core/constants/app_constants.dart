import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

/// ثوابت عامة للتطبيق.
class AppConstants {
  AppConstants._();

  /// اسم التطبيق
  static const String appName = 'بهبشين';

  /// بورت السيرفر المحلي
  static const int serverPort = 8000;

  /// IP الكمبيوتر المشغّل للسيرفر على الشبكة المحلية.
  /// لو الـ IP اتغير (شبكة تانية مثلاً) عدّل الرقم ده.
  static const String lanServerIp = '172.20.10.4';

  /// خليها true لو بتختبر على محاكي Android
  /// (المحاكي بيشوف الكمبيوتر على 10.0.2.2)
  static const bool useEmulator = false;

  /// كود مصر للواتساب
  static const String whatsappPhonePrefix = '2';

  /// عنوان الـ API حسب المنصة:
  /// - ويندوز / ويب: localhost
  /// - محاكي Android: 10.0.2.2
  /// - موبايل Android حقيقي: IP الكمبيوتر على الشبكة (نفس الواي فاي)
  static String get baseUrl {
    if (kIsWeb || Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      return 'http://127.0.0.1:$serverPort/api';
    }

    if (useEmulator) {
      return 'http://10.0.2.2:$serverPort/api';
    }

    return 'http://$lanServerIp:$serverPort/api';
  }
}
