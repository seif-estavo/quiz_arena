import 'dart:math';

import '../models/match_answer.dart';
import '../models/trivia_question.dart';
import 'game_rules.dart';

enum GameState { setup, playing, finished }

/// One player's run through a set of questions. Plain Dart, with no timers or
/// widgets, so every rule can be tested.
class GameSession {
  GameSession(this.questions);

  final List<TriviaQuestion> questions;
  final _answers = <MatchAnswer>[];

  GameState _state = GameState.setup;
  int _index = 0;
  int _score = 0;
  int _streak = 0;
  int _lastPoints = 0;
  bool _isAnswered = false;
  int? _chosenOption;
  Set<int> _removedOptions = {};
  bool _usedFiftyFifty = false;
  bool _usedSkip = false;

  GameState get state => _state;
  int get index => _index;
  TriviaQuestion get question => questions[_index];
  int get score => _score;
  int get streak => _streak;
  int get lastPoints => _lastPoints;
  bool get isAnswered => _isAnswered;
  int? get chosenOption => _chosenOption;
  Set<int> get removedOptions => _removedOptions;
  bool get canUseFiftyFifty => _canAnswer && !_usedFiftyFifty;
  bool get canSkip => _canAnswer && !_usedSkip;
  bool get isLastQuestion => _index == questions.length - 1;
  List<MatchAnswer> get answers => List.unmodifiable(_answers);

  bool get _canAnswer => _state == GameState.playing && !_isAnswered;

  void start() {
    if (_state != GameState.setup || questions.isEmpty) return;
    _state = GameState.playing;
  }

  void answer(int option, {required int secondsLeft}) {
    if (!_canAnswer || _removedOptions.contains(option)) return;
    final isCorrect = option == question.correctOption;
    _lastPoints = isCorrect
        ? GameRules.points(secondsLeft: secondsLeft, streak: _streak)
        : 0;
    _score += _lastPoints;
    _streak = isCorrect ? _streak + 1 : 0;
    _record(option, secondsLeft);
  }

  void timeOut() {
    if (!_canAnswer) return;
    _lastPoints = 0;
    _streak = 0;
    _record(null, 0);
  }

  /// Moves on without points and without breaking the streak. Once per game.
  void skip({required int secondsLeft}) {
    if (!canSkip) return;
    _usedSkip = true;
    _lastPoints = 0;
    _record(null, secondsLeft);
    next();
  }

  /// Removes two of the three wrong answers. Once per game.
  void useFiftyFifty([Random? random]) {
    if (!canUseFiftyFifty) return;
    _usedFiftyFifty = true;
    final wrong = [
      for (var option = 0; option < question.options.length; option++)
        if (option != question.correctOption) option,
    ]..shuffle(random);
    _removedOptions = wrong.take(2).toSet();
  }

  void next() {
    if (_state != GameState.playing || !_isAnswered) return;
    if (isLastQuestion) {
      _state = GameState.finished;
      return;
    }
    _index++;
    _isAnswered = false;
    _chosenOption = null;
    _removedOptions = {};
  }

  void _record(int? option, int secondsLeft) {
    _isAnswered = true;
    _chosenOption = option;
    _answers.add(
      MatchAnswer(
        question: question.text,
        chosenAnswer: option == null ? null : question.options[option],
        correctAnswer: question.options[question.correctOption],
        timeTakenSeconds: GameRules.secondsPerQuestion - secondsLeft,
      ),
    );
  }
}
