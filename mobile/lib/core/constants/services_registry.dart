import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// تعريف خدمة في التطبيق (تظهر في الشاشة الرئيسية وصفحة الخدمات).
class AppService {
  const AppService({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.listRoute,
    this.detailRoute,
    this.formRoute,
    this.tintIndex = 0,
  });

  final String key;
  final String title;
  final String subtitle;
  final IconData icon;
  final String listRoute;

  /// مسار تفاصيل افتراضي (يُمرر عليه id).
  final String? detailRoute;

  /// مسار نموذج الإضافة (لو المستخدم يقدر يضيف محتوى).
  final String? formRoute;

  /// فهرس اللون من AppColors.serviceTints.
  final int tintIndex;

  Color get tint => AppColors.serviceTints[tintIndex % AppColors.serviceTints.length];
  Color get iconColor => AppColors.serviceIconColors[tintIndex % AppColors.serviceIconColors.length];
}

/// الخدمات الـ 12 بتاعة القرية.
const List<AppService> appServices = <AppService>[
  AppService(
    key: 'quran_teachers',
    title: 'محفظي القرآن',
    subtitle: 'حفظة ومعلمين القرآن الكريم',
    icon: Icons.menu_book_rounded,
    listRoute: '/quran-teachers',
    detailRoute: '/quran-teachers/detail',
    tintIndex: 0,
  ),
  AppService(
    key: 'doctors',
    title: 'الأطباء',
    subtitle: 'دليل أطباء القرية ومواعيد العيادات',
    icon: Icons.medical_services_rounded,
    listRoute: '/doctors',
    detailRoute: '/doctors/detail',
    tintIndex: 5,
  ),
  AppService(
    key: 'library',
    title: 'المكتبة الخدمية',
    subtitle: 'كتب ومذكرات للطلاب - استعارة أو بيع',
    icon: Icons.local_library_rounded,
    listRoute: '/library',
    detailRoute: '/library/detail',
    formRoute: '/library/form',
    tintIndex: 2,
  ),
  AppService(
    key: 'ads',
    title: 'الإعلانات',
    subtitle: 'إعلانات عامة من أهل القرية',
    icon: Icons.campaign_rounded,
    listRoute: '/ads',
    detailRoute: '/ads/detail',
    formRoute: '/ads/form',
    tintIndex: 1,
  ),
  AppService(
    key: 'craftsmen',
    title: 'الحرفيين',
    subtitle: 'سباكين وكهربائيين وحدادين بالتقييم',
    icon: Icons.handyman_rounded,
    listRoute: '/craftsmen',
    detailRoute: '/craftsmen/detail',
    tintIndex: 3,
  ),
  AppService(
    key: 'drivers',
    title: 'السواقين',
    subtitle: 'سواقين وتوصيل بالمنطقة',
    icon: Icons.local_taxi_rounded,
    listRoute: '/drivers',
    detailRoute: '/drivers/detail',
    tintIndex: 4,
  ),
  AppService(
    key: 'shops',
    title: 'الخدمات والمحلات',
    subtitle: 'دليل محلات وأصحاب الحرف',
    icon: Icons.storefront_rounded,
    listRoute: '/shops',
    detailRoute: '/shops/detail',
    tintIndex: 0,
  ),
  AppService(
    key: 'lost_items',
    title: 'المفقودات',
    subtitle: 'إعلانات فقد أو عثور - أشياء وحيوانات',
    icon: Icons.travel_explore_rounded,
    listRoute: '/lost-items',
    detailRoute: '/lost-items/detail',
    formRoute: '/lost-items/form',
    tintIndex: 4,
  ),
  AppService(
    key: 'deaths',
    title: 'الوفيات',
    subtitle: 'نعي ومواعيد العزاء',
    icon: Icons.event_note_rounded,
    listRoute: '/deaths',
    detailRoute: '/deaths/detail',
    formRoute: '/deaths/form',
    tintIndex: 5,
  ),
  AppService(
    key: 'transports',
    title: 'المواصلات',
    subtitle: 'مواعيد وخطوط النقل للمدن المجاورة',
    icon: Icons.directions_bus_rounded,
    listRoute: '/transports',
    detailRoute: '/transports/detail',
    tintIndex: 2,
  ),
  AppService(
    key: 'news',
    title: 'الأخبار',
    subtitle: 'أخبار ومستجدات القرية',
    icon: Icons.newspaper_rounded,
    listRoute: '/news',
    detailRoute: '/news/detail',
    tintIndex: 1,
  ),
  AppService(
    key: 'delivery',
    title: 'الدليفري',
    subtitle: 'وصلي لحد البيت - طلب توصيل من المحلات',
    icon: Icons.delivery_dining_rounded,
    listRoute: '/delivery',
    detailRoute: '/delivery/detail',
    formRoute: '/delivery/form',
    tintIndex: 3,
  ),
];

AppService? serviceByKey(String key) {
  for (final AppService s in appServices) {
    if (s.key == key) return s;
  }
  return null;
}
