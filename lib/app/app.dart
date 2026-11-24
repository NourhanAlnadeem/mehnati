import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../features/theme_preview/theme_preview_screen.dart';

/// The root widget of Mehnati.
///
/// It sets the language (Arabic), the direction (right-to-left)
/// and the visual theme for every screen in the app.
class MehnatiApp extends StatelessWidget {
  const MehnatiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,

      // Arabic only in version 1. Flutter makes the layout RTL automatically
      // because Arabic is a right-to-left language.
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // Temporary first screen for Day 1: shows the theme so we can compare
      // it with Figma. Replaced by the Splash / login flow on Day 2.
      home: const ThemePreviewScreen(),
    );
  }
}
