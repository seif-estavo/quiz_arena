import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'config/environment.dart';
import 'data/api/trivia_api_source.dart';
import 'data/api/trivia_dio.dart';
import 'data/cloud/firebase_auth_repository.dart';
import 'data/cloud/profile_cloud_source.dart';
import 'data/local/app_database.dart';
import 'data/local/player_local_source.dart';
import 'data/local/preferences_source.dart';
import 'data/local/question_local_source.dart';
import 'data/repositories/cached_trivia_repository.dart';
import 'data/repositories/trivia_repository.dart';
import 'firebase_options.dart';
import 'view_models/auth_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final database = await AppDatabase.open();
  final isDarkMode = await PreferencesSource.loadDarkMode();

  // Shared objects are created once and provided above every screen.
  final TriviaRepository trivia = CachedTriviaRepository(
    api: TriviaApiSource(createTriviaDio(Environment.current)),
    cache: QuestionLocalSource(database),
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<TriviaRepository>.value(value: trivia),
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(
            auth: FirebaseAuthRepository(FirebaseAuth.instance),
            players: PlayerLocalSource(database),
            profiles: ProfileCloudSource(FirebaseFirestore.instance),
          ),
        ),
      ],
      child: MyApp(
        initialThemeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      ),
    ),
  );
}
