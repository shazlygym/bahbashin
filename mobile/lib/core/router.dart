import 'package:flutter/material.dart';

import '../features/ads/screens/ad_detail_screen.dart';
import '../features/ads/screens/ad_form_screen.dart';
import '../features/ads/screens/ads_list_screen.dart';
import '../features/auth/screens/name_screen.dart';
import '../features/auth/screens/otp_screen.dart';
import '../features/auth/screens/phone_screen.dart';
import '../features/craftsmen/screens/craftsman_detail_screen.dart';
import '../features/craftsmen/screens/craftsmen_list_screen.dart';
import '../features/deaths/screens/death_detail_screen.dart';
import '../features/deaths/screens/death_form_screen.dart';
import '../features/deaths/screens/deaths_list_screen.dart';
import '../features/delivery/screens/delivery_detail_screen.dart';
import '../features/delivery/screens/delivery_form_screen.dart';
import '../features/delivery/screens/delivery_list_screen.dart';
import '../features/doctors/screens/doctor_detail_screen.dart';
import '../features/doctors/screens/doctors_list_screen.dart';
import '../features/drivers/screens/driver_detail_screen.dart';
import '../features/drivers/screens/drivers_list_screen.dart';
import '../features/library/screens/library_item_detail_screen.dart';
import '../features/library/screens/library_item_form_screen.dart';
import '../features/library/screens/library_list_screen.dart';
import '../features/lost_items/screens/lost_item_detail_screen.dart';
import '../features/lost_items/screens/lost_item_form_screen.dart';
import '../features/lost_items/screens/lost_items_list_screen.dart';
import '../features/news/screens/news_detail_screen.dart';
import '../features/news/screens/news_form_screen.dart';
import '../features/news/screens/news_list_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/profile/my_posts_screen.dart';
import '../features/quran_teachers/screens/quran_teacher_detail_screen.dart';
import '../features/quran_teachers/screens/quran_teachers_list_screen.dart';
import '../features/search/search_screen.dart';
import '../features/shell/main_shell.dart';
import '../features/shops/screens/shop_detail_screen.dart';
import '../features/shops/screens/shops_list_screen.dart';
import '../features/transports/screens/transport_detail_screen.dart';
import '../features/transports/screens/transports_list_screen.dart';

/// كل مسارات التطبيق.
class Routes {
  static const String phoneLogin = '/login';
  static const String otp = '/login/otp';
  static const String name = '/login/name';
  static const String search = '/search';
  static const String notifications = '/notifications';
  static const String myPosts = '/profile/posts';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      '/shell' => const MainShell(),
      Routes.phoneLogin => const PhoneScreen(),
      Routes.otp => const OtpScreen(),
      Routes.name => const NameScreen(),
      Routes.search => const SearchScreen(),
      Routes.notifications => const NotificationsScreen(),
      Routes.myPosts => const MyPostsScreen(),

      // الأخبار
      '/news' => const NewsListScreen(),
      '/news/detail' => NewsDetailScreen(id: (settings.arguments as num).toInt()),
      '/news/form' => NewsFormScreen(editId: settings.arguments as int?),

      // الإعلانات
      '/ads' => const AdsListScreen(),
      '/ads/detail' => AdDetailScreen(id: (settings.arguments as num).toInt()),
      '/ads/form' => AdFormScreen(editId: settings.arguments as int?),

      // الحرفيين
      '/craftsmen' => const CraftsmenListScreen(),
      '/craftsmen/detail' => CraftsmanDetailScreen(id: (settings.arguments as num).toInt()),

      // محفظي القرآن
      '/quran-teachers' => const QuranTeachersListScreen(),
      '/quran-teachers/detail' => QuranTeacherDetailScreen(id: (settings.arguments as num).toInt()),

      // الأطباء
      '/doctors' => const DoctorsListScreen(),
      '/doctors/detail' => DoctorDetailScreen(id: (settings.arguments as num).toInt()),

      // السواقين
      '/drivers' => const DriversListScreen(),
      '/drivers/detail' => DriverDetailScreen(id: (settings.arguments as num).toInt()),

      // المحلات
      '/shops' => const ShopsListScreen(),
      '/shops/detail' => ShopDetailScreen(id: (settings.arguments as num).toInt()),

      // المواصلات
      '/transports' => const TransportsListScreen(),
      '/transports/detail' => TransportDetailScreen(id: (settings.arguments as num).toInt()),

      // المكتبة
      '/library' => const LibraryListScreen(),
      '/library/detail' => LibraryItemDetailScreen(id: (settings.arguments as num).toInt()),
      '/library/form' => LibraryItemFormScreen(editId: settings.arguments as int?),

      // المفقودات
      '/lost-items' => const LostItemsListScreen(),
      '/lost-items/detail' => LostItemDetailScreen(id: (settings.arguments as num).toInt()),
      '/lost-items/form' => LostItemFormScreen(editId: settings.arguments as int?),

      // الوفيات
      '/deaths' => const DeathsListScreen(),
      '/deaths/detail' => DeathDetailScreen(id: (settings.arguments as num).toInt()),
      '/deaths/form' => DeathFormScreen(editId: settings.arguments as int?),

      // الدليفري
      '/delivery' => const DeliveryListScreen(),
      '/delivery/detail' => DeliveryDetailScreen(id: (settings.arguments as num).toInt()),
      '/delivery/form' => DeliveryFormScreen(editId: settings.arguments as int?),

      _ => const SizedBox.shrink(),
    };

    return MaterialPageRoute<void>(
      builder: (_) => page,
      settings: settings,
    );
  }
}
