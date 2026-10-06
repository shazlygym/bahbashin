import 'package:flutter/material.dart';

/// ألوان هوية تطبيق بهبشين.
class AppColors {
  AppColors._();

  // الأساسية
  static const Color primary = Color(0xFF2D5F3F); // أخضر زيتوني عميق
  static const Color secondary = Color(0xFFD4A93D); // ذهبي دافئ
  static const Color accent = Color(0xFF3DBFB0); // تركواز

  // الفاتح
  static const Color bgLight = Color(0xFFFAFAF7); // أبيض كريمي
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color textLight = Color(0xFF1F2937);
  static const Color textMutedLight = Color(0xFF6B7280);
  static const Color dividerLight = Color(0xFFE8E8E2);

  // الداكن
  static const Color bgDark = Color(0xFF131714);
  static const Color cardDark = Color(0xFF1D241F);
  static const Color textDark = Color(0xFFE8EAE6);
  static const Color textMutedDark = Color(0xFF9CA3AF);
  static const Color dividerDark = Color(0xFF2A322C);

  // دلالية
  static const Color success = Color(0xFF2E9E5B);
  static const Color danger = Color(0xFFDC2626);
  static const Color warning = Color(0xFFD97706);
  static const Color info = Color(0xFF3B82F6);

  /// خلفيات فاتحة ملونة لأيقونات الخدمات (بطاقات الشاشة الرئيسية).
  static const List<Color> serviceTints = [
    Color(0xFFE7F0EB), // أخضر فاتح
    Color(0xFFFBF3DF), // ذهبي فاتح
    Color(0xFFE0F5F2), // تركواز فاتح
    Color(0xFFEAE7F7), // بنفسجي فاتح
    Color(0xFFFDEBEC), // أحمر فاتح
    Color(0xFFE8F1FB), // أزرق فاتح
  ];

  /// ألوان أيقونات الخدمات المقابلة لـ serviceTints.
  static const List<Color> serviceIconColors = [
    Color(0xFF2D5F3F),
    Color(0xFFB08318),
    Color(0xFF2A9D8F),
    Color(0xFF6C5CE7),
    Color(0xFFD6455B),
    Color(0xFF3B82F6),
  ];
}
