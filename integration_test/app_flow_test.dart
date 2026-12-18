// The main workflow on a real device: the encrypted database, the Dio client
// with its interceptors and the screens are real. The network and the Firebase
// account are replaced, so it runs without internet.
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

import 'package:quiz_arena/app.dart';
import 'package:quiz_arena/data/api/trivia_api_source.dart';
import 'package:quiz_arena/data/local/app_database.dart';
import 'package:quiz_arena/data/local/match_local_source.dart';
import 'package:quiz_arena/data/local/pending_score_local_source.dart';
import 'package:quiz_arena/data/local/player_local_source.dart';
import 'package:quiz_arena/data/local/question_local_source.dart';
import 'package:quiz_arena/data/repositories/cached_trivia_repository.dart';
import 'package:quiz_arena/data/repositories/trivia_repository.dart';
import 'package:quiz_arena/data/sync/score_upload.dart';
import 'package:quiz_arena/data/sync/sync_coordinator.dart';
import 'package:quiz_arena/models/trivia_category.dart';
import 'package:quiz_arena/services/notification_router.dart';
import 'package:quiz_arena/services/notification_service.dart';
import 'package:quiz_arena/services/voice_service.dart';
import 'package:quiz_arena/view_models/auth_view_model.dart';
import 'package:quiz_arena/view_models/progress_view_model.dart';
import 'package:quiz_arena/view_models/settings_view_model.dart';

import '../test/fakes/fake_account.dart';
import '../test/fakes/fake_cloud.dart';
import '../test/fakes/fake_device.dart';
import '../test/fakes/fake_network.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a solo game is saved in history and queued, also offline', (
    tester,
  ) async {
    const file = 'app_flow_test.db';
    await deleteDatabase('${await getDatabasesPath()}/$file');
    final db = await AppDatabase.open(fileName: file);

    var online = true;
    final texts = [for (var number = 1; number <= 5; number++) 'Q$number?'];
    final network = FakeNetwork((request) {
      if (!online) return DioExceptionType.connectionError;
      if (request.path == 'api_token.php') return tokenReply('token');
      if (request.path == 'api_category.php') return categoriesReply;
      return questionsReply(texts);
    });
    final trivia = CachedTriviaRepository(
      api: TriviaApiSource(network.dio()),
      cache: QuestionLocalSource(db),
    );

    final cloud = FakeLeaderboardRepository()..online = false;
    final auth = FakeAuthRepository();
    final sync = SyncCoordinator(
      currentUid: () => auth.currentUser?.uid,
      tasks: [
        uploadScores(
          PendingScoreLocalSource(db),
          (uid, result) => cloud.submit(
            uid: uid,
            matchId: result.matchId,
            score: result.score,
            completedAt: result.completedAt,
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<TriviaRepository>.value(value: trivia),
          Provider<VoiceService>.value(value: FakeVoiceService()),
          Provider<NotificationService>.value(value: FakeNotificationService()),
          Provider<NotificationRouter>(create: (_) => NotificationRouter()),
          ChangeNotifierProvider(
            create: (_) => SettingsViewModel(FakeSettingsRepository()),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                ProgressViewModel(MatchLocalSource(db), afterSave: sync.sync),
          ),
          ChangeNotifierProvider(
            create: (_) => AuthViewModel(
              auth: auth,
              players: PlayerLocalSource(db),
              profiles: FakeProfileRepository(),
            ),
          ),
        ],
        child: const MyApp(),
      ),
    );

    // Register.
    await tester.pumpAndSettle(); // the splash moves on by itself
    await _tap(tester, find.text('Create an account'));
    Finder field(String label) => find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
    );
    await tester.enterText(field('Nickname'), 'Tester');
    await tester.enterText(field('Email'), 'tester@example.com');
    await tester.enterText(field('Password'), 'secret1');
    await tester.enterText(field('Confirm password'), 'secret1');
    await _tap(tester, find.widgetWithText(ElevatedButton, 'Create account'));

    // Play a five-question solo game.
    Future<void> playSoloGame() async {
      await _tap(tester, find.text('Solo'));
      await _tap(tester, find.byType(DropdownButtonFormField<TriviaCategory>));
      await _tap(tester, find.text('Science').last);
      await _tap(tester, find.byType(DropdownButtonFormField<String>));
      await _tap(tester, find.text('Easy').last);
      await tester.enterText(field('Number of questions'), '5');
      await _tap(tester, find.text('Start game'));
      for (var question = 1; question <= 5; question++) {
        await _tap(tester, find.text('Right'));
        await _tap(
          tester,
          find.text(question == 5 ? 'Finish' : 'Next question'),
        );
      }
      expect(find.text('Final score'), findsOneWidget);
      expect(find.text('5 / 5'), findsOneWidget);
      await _tap(tester, find.text('Back to Home'));
    }

    await playSoloGame();

    // Saved in history and queued, because the cloud is unreachable.
    expect(await db.query('matches'), hasLength(1));
    expect(await db.query('match_answers'), hasLength(5));
    expect(await db.query('pending_scores'), hasLength(1));
    expect(find.text('1 day'), findsOneWidget);

    // Offline: the saved questions are played again, and also queued.
    online = false;
    await playSoloGame();
    expect(await db.query('matches'), hasLength(2));
    expect(await db.query('pending_scores'), hasLength(2));

    // The connection returns.
    cloud.online = true;
    await sync.sync();
    expect(await db.query('pending_scores'), isEmpty);
    expect(cloud.submitted, hasLength(2));

    await _tap(tester, find.byTooltip('Profile'));
    await _tap(tester, find.text('Matches played'));
    expect(find.textContaining('Science'), findsNWidgets(2));

    await tester.pumpWidget(const SizedBox.shrink());
    await db.close();
  });
}
