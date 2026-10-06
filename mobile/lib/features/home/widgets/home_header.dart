import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/router.dart';
import '../../../core/theme/app_colors.dart';

/// هيدر الشاشة الرئيسية بخلفية متدرجة: الاسم + إشعارات + قائمة.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();

    return SliverToBoxAdapter(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: <Color>[AppColors.primary, Color(0xFF3A7A52)],
          ),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
        ),
        padding: EdgeInsets.fromLTRB(
          20,
          MediaQuery.of(context).padding.top + 14,
          20,
          40,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    AppConstants.appName,
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    state.isLoggedIn
                        ? 'أهلاً ${state.user?.name ?? ''}'
                        : 'خدمات مجتمعية لقرية بهبشين',
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => Navigator.pushNamed(context, Routes.notifications),
              icon: const Icon(Icons.notifications_rounded, color: Colors.white),
              tooltip: 'الإشعارات',
            ),
            IconButton(
              onPressed: () => _openMenu(context),
              icon: const Icon(Icons.menu_rounded, color: Colors.white),
              tooltip: 'القائمة',
            ),
          ],
        ),
      ),
    );
  }

  void _openMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.search_rounded, color: AppColors.accent),
              title: const Text('البحث الشامل'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, Routes.search);
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_rounded, color: AppColors.accent),
              title: const Text('الإشعارات'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, Routes.notifications);
              },
            ),
            ListTile(
              leading: const Icon(Icons.newspaper_rounded, color: AppColors.accent),
              title: const Text('آخر الأخبار'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/news');
              },
            ),
            ListTile(
              leading: const Icon(Icons.directions_bus_rounded, color: AppColors.accent),
              title: const Text('مواعيد المواصلات'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/transports');
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
