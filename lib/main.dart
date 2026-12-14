import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/cloud/firebase_auth_repository.dart';
import 'data/cloud/profile_cloud_source.dart';
import 'data/local/app_database.dart';
import 'data/local/player_local_source.dart';
import 'data/local/preferences_source.dart';
import 'firebase_options.dart';
import 'view_models/auth_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final database = await AppDatabase.open();
  final isDarkMode = await PreferencesSource.loadDarkMode();

  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthViewModel(
        auth: FirebaseAuthRepository(FirebaseAuth.instance),
        players: PlayerLocalSource(database),
        profiles: ProfileCloudSource(FirebaseFirestore.instance),
      ),
      child: MyApp(
        initialThemeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      ),
    ),
  );
}
