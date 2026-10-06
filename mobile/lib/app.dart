import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/providers/app_state.dart';
import 'core/router.dart';
import 'core/theme/app_theme.dart';

/// جذر التطبيق: ثيم + RTL + مسارات.
class BahbashinApp extends StatelessWidget {
  const BahbashinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>.value(
      value: AppState.I,
      child: Consumer<AppState>(
        builder: (BuildContext context, AppState state, _) {
          return MaterialApp(
            title: 'بهبشين',
            debugShowCheckedModeBanner: false,

            // عربي كامل مع RTL
            locale: const Locale('ar'),
            supportedLocales: const <Locale>[Locale('ar')],
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],

            themeMode: state.themeMode,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),

            // الشل الأساسي (بوتوم نافيجيشن) هو البداية
            initialRoute: '/shell',
            onGenerateRoute: Routes.onGenerateRoute,
          );
        },
      ),
    );
  }
}
