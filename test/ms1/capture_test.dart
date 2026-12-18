import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_account.dart';
import '../fakes/fake_cloud.dart';
import '../fakes/fake_trivia.dart';
import '../fakes/samples/sample_challenges.dart';
import '../fakes/samples/sample_matches.dart';
import '../fakes/samples/sample_packs.dart';
import 'font_support.dart';

import 'package:quiz_arena/models/game_mode.dart';
import 'package:quiz_arena/models/game_setup.dart';
import 'package:quiz_arena/theme/app_theme.dart';
import 'package:quiz_arena/views/auth/login_screen.dart';
import 'package:quiz_arena/views/auth/recovery_screen.dart';
import 'package:quiz_arena/views/auth/register_screen.dart';
import 'package:quiz_arena/views/challenges/challenge_details_screen.dart';
import 'package:quiz_arena/views/challenges/challenges_screen.dart';
import 'package:quiz_arena/views/challenges/create_challenge_screen.dart';
import 'package:quiz_arena/views/game/question_screen.dart';
import 'package:quiz_arena/views/game/turn_handoff_screen.dart';
import 'package:quiz_arena/views/home/daily_challenge_screen.dart';
import 'package:quiz_arena/views/home/home_screen.dart';
import 'package:quiz_arena/views/leaderboards/leaderboards_screen.dart';
import 'package:quiz_arena/views/packs/pack_details_screen.dart';
import 'package:quiz_arena/views/packs/pack_editor_screen.dart';
import 'package:quiz_arena/views/packs/packs_screen.dart';
import 'package:quiz_arena/views/packs/share_pack_screen.dart';
import 'package:quiz_arena/views/profile/accuracy_view.dart';
import 'package:quiz_arena/views/profile/match_history_screen.dart';
import 'package:quiz_arena/views/profile/profile_screen.dart';
import 'package:quiz_arena/views/results/results_screen.dart';
import 'package:quiz_arena/views/results/review_screen.dart';
import 'package:quiz_arena/views/settings/settings_screen.dart';
import 'package:quiz_arena/views/setup/game_setup_screen.dart';
import 'package:quiz_arena/views/splash/splash_screen.dart';

const _capture = bool.fromEnvironment('CAPTURE_MS1');
const _extraLayouts = bool.fromEnvironment('MS1_EXTRA_LAYOUTS');
void _noop() {}

class _Screen {
  const _Screen(this.name, this.build, [this.prepare]);
  final String name;
  final Widget Function() build;
  final Future<void> Function(WidgetTester)? prepare;
}

GameSetup _setup([GameMode mode = GameMode.solo]) => GameSetup(
  mode: mode,
  category: 'General Knowledge',
  difficulty: 'Easy',
  questionCount: 10,
  playerNames: mode == GameMode.passAndPlay ? ['Seif', 'Yousif'] : [],
  questions: sampleQuestions(20),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
}

void main() {
  final screens = <_Screen>[
    _Screen('splash', () => const SplashScreen(onToggleTheme: _noop)),
    _Screen('login', () => const LoginScreen(onToggleTheme: _noop)),
    _Screen('register', () => const RegisterScreen()),
    _Screen('recovery', () => const RecoveryScreen()),
    _Screen('login_errors', () => const LoginScreen(onToggleTheme: _noop), (
      t,
    ) async {
      await _tap(t, find.widgetWithText(ElevatedButton, 'Sign in'));
      await t.pumpAndSettle();
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    }),
    _Screen('home', () => const HomeScreen(onToggleTheme: _noop)),
    _Screen('daily', () => const DailyChallengeScreen()),
    _Screen('setup_solo', () => const GameSetupScreen()),
    _Screen(
      'setup_pass',
      () => const GameSetupScreen(mode: GameMode.passAndPlay),
    ),
    _Screen(
      'handoff',
      () => const TurnHandoffScreen(
        playerName: 'Seif',
        players: ['Seif', 'Yousif'],
        onReady: _noop,
      ),
    ),
    _Screen('question_solo', () => QuestionScreen(setup: _setup())),
    _Screen(
      'question_pass',
      () => QuestionScreen(setup: _setup(GameMode.passAndPlay)),
    ),
    _Screen('results', () => ResultsScreen(match: SampleMatches.records.first)),
    _Screen(
      'review',
      () => ReviewScreen(answers: SampleMatches.records.first.answers),
    ),
    _Screen('rankings_global', () => const LeaderboardsScreen()),
    _Screen(
      'rankings_weekly',
      () => const LeaderboardsScreen(),
      (t) => _tap(t, find.text('Weekly')),
    ),
    _Screen('profile', () => const ProfileScreen(onToggleTheme: _noop)),
    _Screen(
      'history',
      () => MatchHistoryScreen(matches: SampleMatches.records),
    ),
    _Screen('accuracy', () => AccuracyView(matches: SampleMatches.records)),
    _Screen('settings', () => const SettingsScreen(onToggleTheme: _noop)),
    _Screen('challenges_received', () => const ChallengesScreen()),
    _Screen(
      'challenges_sent',
      () => const ChallengesScreen(),
      (t) => _tap(t, find.text('Sent')),
    ),
    _Screen(
      'challenge_pending',
      () => ChallengeDetailsScreen(challenge: SampleChallenges.records.first),
    ),
    _Screen(
      'challenge_completed',
      () => ChallengeDetailsScreen(challenge: SampleChallenges.records[1]),
    ),
    _Screen('challenge_create', () => const CreateChallengeScreen()),
    _Screen('packs_personal', () => const PacksScreen()),
    _Screen(
      'packs_community',
      () => const PacksScreen(),
      (t) => _tap(t, find.text('Community')),
    ),
    _Screen(
      'pack_owned',
      () => PackDetailsScreen(pack: SamplePacks.records.first),
    ),
    _Screen(
      'pack_community',
      () => PackDetailsScreen(pack: SamplePacks.records.last),
    ),
    _Screen('pack_create', () => const PackEditorScreen()),
    _Screen('pack_create_bottom', () => const PackEditorScreen(), (t) async {
      await t.ensureVisible(find.widgetWithText(ElevatedButton, 'Save pack'));
      await t.pump();
    }),
    _Screen(
      'pack_edit',
      () => PackEditorScreen(pack: SamplePacks.records.first),
    ),
    _Screen(
      'pack_edit_bottom',
      () => PackEditorScreen(pack: SamplePacks.records.first),
      (t) async {
        await t.ensureVisible(find.widgetWithText(ElevatedButton, 'Save pack'));
        await t.pump();
      },
    ),
    _Screen(
      'pack_share',
      () => SharePackScreen(pack: SamplePacks.records.first),
    ),
    _Screen(
      'voice_help',
      () => const HomeScreen(onToggleTheme: _noop),
      (t) => _tap(t, find.byTooltip('Voice command help')),
    ),
  ];
  final captured = <Map<String, Object>>[];
  if (_capture || _extraLayouts) setUpAll(loadMs1Fonts);
  if (_capture) {
    tearDownAll(() {
      File('submissions/MS1/screenshots/rendered/manifest.json').writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert({
          'capture_type': 'Actual Flutter widget-test render, not an Android device screenshot',
          'viewports': {
            'phone': [390, 844],
            'tablet': [1024, 768],
          },
          'captures': captured,
        }),
      );
    });
  }
  for (final layout
      in (_extraLayouts
              ? {
                  'small_phone': const Size(320, 640),
                  'phone_landscape': const Size(844, 390),
                  'tablet_portrait': const Size(768, 1024),
                }
              : {
                  'phone': const Size(390, 844),
                  'tablet': const Size(1024, 768),
                })
          .entries) {
    for (final dark in [false, true]) {
      for (final screen in screens) {
        final theme = dark ? 'dark' : 'light';
        final id = '${screen.name}_${layout.key}_$theme';
        testWidgets(id, (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = layout.value;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final boundaryKey = GlobalKey();
          await tester.pumpWidget(
            withFakes(
              signedIn: true,
              challenges: FakeChallengeRepository()
                ..challenges = SampleChallenges.records,
              packs: FakePackRepository()..saved.addAll(SamplePacks.records),
              RepaintBoundary(
                key: boundaryKey,
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: dark ? AppTheme.dark : AppTheme.light,
                  routes: {'/': (_) => screen.build()},
                  onGenerateInitialRoutes: (_) => [
                    if (![
                      'splash',
                      'login',
                      'login_errors',
                      'home',
                      'voice_help',
                    ].contains(screen.name))
                      MaterialPageRoute<void>(builder: (_) => const Scaffold()),
                    MaterialPageRoute<void>(builder: (_) => screen.build()),
                  ],
                ),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 200));
          if (screen.prepare != null) await screen.prepare!(tester);
          await tester.pump();
          expect(tester.takeException(), isNull, reason: 'Layout error: $id');
          if (_capture) {
            await tester.runAsync(() async {
              final boundary =
                  boundaryKey.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              final image = await boundary.toImage();
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final path = 'submissions/MS1/screenshots/rendered/$id.png';
              File(path).parent.createSync(recursive: true);
              await File(path).writeAsBytes(bytes!.buffer.asUint8List());
              image.dispose();
              captured.add({
                'id': id,
                'screen': screen.name,
                'layout': layout.key,
                'theme': theme,
                'width': layout.value.width.toInt(),
                'height': layout.value.height.toInt(),
                'path': path,
              });
            });
          }
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
        }, skip: !_capture && !_extraLayouts);
      }
    }
  }
}
