import 'package:flutter/material.dart';

import 'app.dart';
import 'data/local/preferences_source.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final isDarkMode = await PreferencesSource.loadDarkMode();

  runApp(
    MyApp(initialThemeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light),
  );
}
