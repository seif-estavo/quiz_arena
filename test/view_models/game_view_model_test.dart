import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_arena/models/game_mode.dart';
import 'package:quiz_arena/models/game_setup.dart';
import 'package:quiz_arena/models/match_record.dart';
import 'package:quiz_arena/view_models/game_view_model.dart';

import '../fakes/fake_trivia.dart';

void main() {
  late List<MatchRecord> saved;

  GameViewModel game({
    GameMode mode = GameMode.solo,
    List<String> players = const [],
    int questions = 2,
  }) {
    saved = [];
    return GameViewModel(
      GameSetup(
        mode: mode,
        category: 'Science',
        difficulty: 'Easy',
        questionCount: questions,
        playerNames: players,
        questions: sampleQuestions(
          questions * (players.isEmpty ? 1 : players.length),
        ),
      ),
      onFinished: (match) async => saved.add(match),
    );
  }

  testWidgets('running out of time records no answer', (tester) async {
    final model = game()..startTurn();

    await tester.pump(const Duration(seconds: 31));

    expect(model.secondsLeft, 0);
    expect(model.session.isAnswered, isTrue);
    expect(model.session.answers.single.chosenAnswer, isNull);
    model.dispose();
  });

  testWidgets('a finished solo game is saved once', (tester) async {
    final model = game()..startTurn();

    await tester.pump(const Duration(seconds: 3));
    model
      ..answer(0)
      ..next()
      ..answer(0)
      ..next()
      ..next();

    expect(model.isFinished, isTrue);
    expect(saved.single.score, 190 + 220);
    expect(saved.single.totalSeconds, 3);
    model.dispose();
  });

  testWidgets('pass-and-play gives each player a turn and saves nothing', (
    tester,
  ) async {
    final model = game(
      mode: GameMode.passAndPlay,
      players: ['Seif', 'Yousif'],
      questions: 1,
    );
    expect(model.isWaitingForPlayer, isTrue);

    model
      ..startTurn()
      ..answer(0)
      ..next();
    expect(model.isWaitingForPlayer, isTrue);
    expect(model.playerName, 'Yousif');

    model
      ..startTurn()
      ..answer(1)
      ..next();

    expect(model.results.map((result) => result.name), ['Seif', 'Yousif']);
    expect(model.results.map((result) => result.match.score), [200, 0]);
    expect(saved, isEmpty);
    model.dispose();
  });
}
