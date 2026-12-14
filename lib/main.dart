import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/local/preferences_source.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final isDarkMode = await PreferencesSource.loadDarkMode();

  runApp(
    MyApp(initialThemeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light),
  );
}
