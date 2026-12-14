import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_arena/logic/game_rules.dart';
import 'package:quiz_arena/logic/game_session.dart';
import 'package:quiz_arena/logic/streak.dart';

import '../fakes/fake_trivia.dart';

GameSession _session([int questions = 3]) =>
    GameSession(sampleQuestions(questions))..start();

void _answerRight(GameSession session, {int secondsLeft = 30}) {
  session
    ..answer(0, secondsLeft: secondsLeft)
    ..next();
}

void main() {
  test('faster answers score more', () {
    expect(GameRules.points(secondsLeft: 30, streak: 0), 200);
    expect(GameRules.points(secondsLeft: 15, streak: 0), 150);
    expect(GameRules.points(secondsLeft: 0, streak: 0), 100);
  });

  test('a streak adds 10% per answer, up to 50%', () {
    expect(GameRules.points(secondsLeft: 0, streak: 1), 110);
    expect(GameRules.points(secondsLeft: 0, streak: 5), 150);
    expect(GameRules.points(secondsLeft: 0, streak: 20), 150);
  });

  test('a wrong answer scores nothing and ends the streak', () {
    final session = _session();
    _answerRight(session);
    expect(session.streak, 1);

    session.answer(1, secondsLeft: 30);

    expect(session.lastPoints, 0);
    expect(session.score, 200);
    expect(session.streak, 0);
  });

  test('a game goes from setup to playing to finished', () {
    final session = GameSession(sampleQuestions(2));
    expect(session.state, GameState.setup);

    session.start();
    expect(session.state, GameState.playing);

    _answerRight(session);
    _answerRight(session);
    expect(session.state, GameState.finished);
    expect(session.answers, hasLength(2));
  });

  test('a question is answered only once', () {
    final session = _session()..answer(1, secondsLeft: 20);

    session
      ..answer(0, secondsLeft: 20)
      ..timeOut();

    expect(session.score, 0);
    expect(session.answers.single.chosenAnswer, 'Venus');
    expect(session.answers.single.timeTakenSeconds, 10);
  });

  test('50/50 always removes two wrong answers, once', () {
    for (var seed = 0; seed < 50; seed++) {
      final session = _session()..useFiftyFifty(Random(seed));

      expect(session.removedOptions, hasLength(2));
      expect(session.removedOptions, isNot(contains(0)));
      expect(session.canUseFiftyFifty, isFalse);
    }
  });

  test('skip moves on once and keeps the streak', () {
    final session = _session(4);
    _answerRight(session);

    session.skip(secondsLeft: 25);

    expect(session.index, 2);
    expect(session.streak, 1);
    expect(session.canSkip, isFalse);
    expect(session.answers.last.chosenAnswer, isNull);
  });

  test('a streak counts days in a row, ending today or yesterday', () {
    final now = DateTime(2026, 12, 14, 9);
    DateTime day(int number) => DateTime(2026, 12, number, 23);

    expect(currentStreak([], now), 0);
    expect(currentStreak([day(14), day(14), day(13), day(12)], now), 3);
    expect(currentStreak([day(13), day(12)], now), 2);
    expect(currentStreak([day(12)], now), 0);
    expect(currentStreak([day(14), day(12)], now), 1);
  });
}
