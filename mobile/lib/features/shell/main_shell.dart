import 'package:flutter/material.dart';

import '../home/home_screen.dart';
import '../news/screens/news_list_screen.dart';
import '../profile/profile_screen.dart';
import '../services_index/services_screen.dart';

/// الشل الرئيسي: بوتوم نافيجيشن بمؤشر علوي للعنصر النشط.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const List<Widget> _tabs = <Widget>[
    HomeScreen(),
    ServicesScreen(),
    NewsListScreen(embedded: true),
    ProfileScreen(),
  ];

  static const List<IconData> _icons = <IconData>[
    Icons.home_rounded,
    Icons.widgets_rounded,
    Icons.newspaper_rounded,
    Icons.person_rounded,
  ];

  static const List<String> _labels = <String>['الرئيسية', 'الخدمات', 'الأخبار', 'حسابي'];

  @override
  Widget build(BuildContext context) {
    final Color primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            border: Border(
              top: BorderSide(color: Theme.of(context).dividerColor),
            ),
          ),
          child: Row(
            children: <Widget>[
              for (int i = 0; i < _tabs.length; i++) _navItem(i, primary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int i, Color primary) {
    final bool active = _index == i;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _index = i),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // المؤشر العلوي للعنصر النشط
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              height: 3,
              width: 34,
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: active ? primary : Colors.transparent,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 5),
            Icon(
              _icons[i],
              size: 22,
              color: active ? primary : Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 3),
            Text(
              _labels[i],
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? primary : Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
