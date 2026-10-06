import 'package:intl/intl.dart';

/// تنسيقات تواريخ عربية بسيطة.
class Formatters {
  Formatters._();

  static const List<String> _months = <String>[
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  /// 2026-09-25T18:00:00Z → "25 سبتمبر 2026"
  static String date(String? iso) {
    final DateTime? d = _parse(iso);
    if (d == null) return '';
    return '${d.day} ${_months[d.month - 1]} ${d.year}';
  }

  /// "2026-09-23" → "23 سبتمبر 2026" (تواريخ ناقصة بدون توقيت)
  static String simpleDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final DateTime? d = DateTime.tryParse(raw);
    if (d == null) return raw;
    return '${d.day} ${_months[d.month - 1]} ${d.year}';
  }

  /// → "25 سبتمبر، 6:30 م"
  static String dateTime(String? iso) {
    final DateTime? d = _parse(iso);
    if (d == null) return '';
    final String time = DateFormat('h:mm a').format(d);
    return '${d.day} ${_months[d.month - 1]}، $time';
  }

  /// "منذ 5 أيام" بالعربي.
  static String timeAgo(String? iso) {
    final DateTime? d = _parse(iso);
    if (d == null) return '';

    final Duration diff = DateTime.now().difference(d);

    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays < 7) return 'منذ ${diff.inDays} يوم';
    if (diff.inDays < 30) return 'منذ ${(diff.inDays / 7).floor()} أسبوع';
    return date(iso);
  }

  static String money(num? value) {
    if (value == null) return '';
    return '${NumberFormat('#,##0.##').format(value)} جنيه';
  }

  static DateTime? _parse(String? iso) {
    if (iso == null || iso.isEmpty) return null;
    return DateTime.tryParse(iso)?.toLocal();
  }
}
