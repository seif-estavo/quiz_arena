import 'package:flutter/material.dart';

import 'data/local/preferences_source.dart';
import 'theme/app_theme.dart';
import 'views/splash/splash_screen.dart';
import 'views/widgets/theme_toggle.dart';

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.initialThemeMode = ThemeMode.light,
    this.navigatorKey,
  });

  /// Lets a tapped notification open a screen.
  final GlobalKey<NavigatorState>? navigatorKey;

  final ThemeMode initialThemeMode;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.initialThemeMode;
  }

  Future<void> _toggleTheme() async {
    setState(() {
      if (_themeMode == ThemeMode.light) {
        _themeMode = ThemeMode.dark;
      } else {
        _themeMode = ThemeMode.light;
      }
    });

    await PreferencesSource.saveDarkMode(_themeMode == ThemeMode.dark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quiz Arena',
      navigatorKey: widget.navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      builder: (context, child) =>
          ThemeToggle(toggle: _toggleTheme, child: child!),
      home: SplashScreen(onToggleTheme: _toggleTheme),
    );
  }
}
