import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_client.dart';
import '../../core/providers/app_state.dart';
import '../../core/router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/net_image.dart';

/// شاشة حسابي.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('حسابي'),
        centerTitle: false,
      ),
      body: state.isLoggedIn ? _loggedIn(context, state) : _guest(context),
    );
  }

  Widget _guest(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.account_circle_rounded,
                size: 80, color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              'سجل دخول عشان تنشر إعلانات ومفقودات، وتطلب دليفري، وتقيّم الحرفيين',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(context, Routes.phoneLogin),
              icon: const Icon(Icons.login_rounded, size: 18),
              label: const Text('تسجيل الدخول'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loggedIn(BuildContext context, AppState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: <Widget>[
        // بطاقة البروفايل
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Row(
            children: <Widget>[
              NetImage(url: state.user?.avatar, width: 60, height: 60, radius: 99),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(state.user?.name ?? '', style: Theme.of(context).textTheme.titleLarge),
                    Text(
                      state.user?.phone ?? '',
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (state.isAdmin)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: const Text(
                    'أدمن',
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        _item(context, Icons.edit_rounded, 'تعديل البروفايل',
            () => _editProfile(context)),
        _item(context, Icons.article_rounded, 'منشوراتي', () =>
            Navigator.pushNamed(context, Routes.myPosts)),
        _item(context, Icons.notifications_rounded, 'الإشعارات', () =>
            Navigator.pushNamed(context, Routes.notifications)),
        _item(context, Icons.dark_mode_rounded, 'المظهر', () => _themeSheet(context)),

        const SizedBox(height: 18),
        _item(
          context,
          Icons.logout_rounded,
          'تسجيل الخروج',
          () => _logout(context),
          color: AppColors.danger,
        ),

        const SizedBox(height: 26),
        Center(
          child: Text(
            'بهبشين - إصدار 1.0.0',
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ),
      ],
    );
  }

  Widget _item(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap, {
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Row(
              children: <Widget>[
                Icon(icon, size: 21, color: color ?? Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color),
                  ),
                ),
                Icon(
                  Icons.chevron_left_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _editProfile(BuildContext context) {
    final AppState state = context.read<AppState>();
    final TextEditingController name = TextEditingController(text: state.user?.name);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('تعديل الاسم', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(controller: name, decoration: const InputDecoration(hintText: 'الاسم')),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  try {
                    final Map<String, dynamic> res = await ApiClient.I.post(
                      '/auth/profile',
                      data: <String, dynamic>{'name': name.text.trim()},
                    );
                    await AppState.I.updateUser(
                      AppUser.fromJson(res['data'] as Map<String, dynamic>),
                    );
                    if (context.mounted) Navigator.pop(context);
                  } on ApiException catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.message), backgroundColor: AppColors.danger),
                      );
                    }
                  }
                },
                child: const Text('حفظ'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _themeSheet(BuildContext context) {
    final AppState state = context.read<AppState>();

    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('المظهر'),
            ),
            RadioGroup<ThemeMode>(
              groupValue: state.themeMode,
              onChanged: (ThemeMode? v) {
                if (v != null) state.setThemeMode(v);
                Navigator.pop(context);
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (final (ThemeMode mode, String label, IconData icon) in <(ThemeMode, String, IconData)>[
                    (ThemeMode.system, 'حسب النظام', Icons.brightness_auto_rounded),
                    (ThemeMode.light, 'فاتح', Icons.light_mode_rounded),
                    (ThemeMode.dark, 'داكن', Icons.dark_mode_rounded),
                  ])
                    RadioListTile<ThemeMode>(
                      value: mode,
                      secondary: Icon(icon),
                      title: Text(label),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _logout(BuildContext context) {
    final AppState state = context.read<AppState>();

    showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('متأكد إنك عايز تسجل خروج؟'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('خروج'),
          ),
        ],
      ),
    ).then((bool? confirm) async {
      if (confirm ?? false) {
        try {
          await ApiClient.I.post('/auth/logout');
        } catch (_) {}
        await state.logout();
      }
    });
  }
}
