import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'config/environment.dart';
import 'data/api/trivia_api_source.dart';
import 'data/api/trivia_dio.dart';
import 'data/cloud/challenge_cloud_source.dart';
import 'data/cloud/firebase_auth_repository.dart';
import 'data/cloud/leaderboard_cloud_source.dart';
import 'data/cloud/pack_cloud_source.dart';
import 'data/cloud/profile_cloud_source.dart';
import 'data/local/app_database.dart';
import 'data/local/match_local_source.dart';
import 'data/local/pack_local_source.dart';
import 'data/local/pending_score_local_source.dart';
import 'data/local/player_local_source.dart';
import 'data/local/preferences_settings.dart';
import 'data/local/preferences_source.dart';
import 'data/local/question_local_source.dart';
import 'data/repositories/cached_trivia_repository.dart';
import 'data/repositories/challenge_repository.dart';
import 'data/repositories/leaderboard_repository.dart';
import 'data/repositories/pack_repository.dart';
import 'data/repositories/synced_pack_repository.dart';
import 'data/repositories/trivia_repository.dart';
import 'data/sync/pack_upload.dart';
import 'data/sync/score_upload.dart';
import 'data/sync/sync_coordinator.dart';
import 'firebase_options.dart';
import 'logic/match_ids.dart';
import 'models/game_mode.dart';
import 'services/challenge_watcher.dart';
import 'services/notification_router.dart';
import 'services/notification_service.dart';
import 'services/reminder_coordinator.dart';
import 'services/voice_service.dart';
import 'view_models/auth_view_model.dart';
import 'view_models/progress_view_model.dart';
import 'view_models/settings_view_model.dart';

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

  final firestore = FirebaseFirestore.instance;
  final LeaderboardRepository leaderboards = LeaderboardCloudSource(firestore);
  final ChallengeRepository challenges = ChallengeCloudSource(firestore);
  final packLocal = PackLocalSource(database);
  final packCloud = PackCloudSource(firestore);
  final sync = SyncCoordinator(
    currentUid: () => FirebaseAuth.instance.currentUser?.uid,
    tasks: [
      uploadScores(
        PendingScoreLocalSource(database),
        (uid, result) => result.mode == GameMode.challenge
            ? challenges.submitResult(
                challengeId: challengeIdOf(result.matchId),
                uid: uid,
                score: result.score,
                seconds: result.totalSeconds,
              )
            : leaderboards.submit(
                uid: uid,
                matchId: result.matchId,
                score: result.score,
                completedAt: result.completedAt,
              ),
      ),
      uploadPacks(packLocal, packCloud),
    ],
  )..start();
  final PackRepository packs = SyncedPackRepository(
    local: packLocal,
    cloud: packCloud,
    afterSave: sync.sync,
  );

  final preferences = PreferencesSettings();
  final settings = SettingsViewModel(preferences);
  await settings.load();
  final progress = ProgressViewModel(
    MatchLocalSource(database),
    afterSave: sync.sync,
  );

  final router = NotificationRouter();
  final notifications = LocalNotificationService();
  final openedBy = await notifications.initialise(router.open);
  if (openedBy != null) router.open(openedBy);
  ReminderCoordinator(notifications, settings, progress).update();
  final watcher = ChallengeWatcher(
    challenges: challenges,
    notifications: notifications,
    settings: preferences,
    router: router,
  );
  // Watches the challenges of whoever is signed in.
  FirebaseAuth.instance.authStateChanges().listen(
    (user) => watcher.follow(user?.uid),
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<TriviaRepository>.value(value: trivia),
        Provider<LeaderboardRepository>.value(value: leaderboards),
        Provider<ChallengeRepository>.value(value: challenges),
        Provider<PackRepository>.value(value: packs),
        Provider<VoiceService>(create: (_) => DeviceVoiceService()),
        Provider<NotificationService>.value(value: notifications),
        Provider<NotificationRouter>.value(value: router),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: progress),
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(
            auth: FirebaseAuthRepository(FirebaseAuth.instance),
            players: PlayerLocalSource(database),
            profiles: ProfileCloudSource(firestore),
          )..addListener(sync.sync),
        ),
      ],
      child: MyApp(
        initialThemeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
        navigatorKey: router.navigatorKey,
      ),
    ),
  );
}
