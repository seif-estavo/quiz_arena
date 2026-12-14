import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

import '../logic/game_rules.dart';
import '../logic/game_session.dart';
import '../logic/random_id.dart';
import '../models/game_mode.dart';
import '../models/game_setup.dart';
import '../models/match_record.dart';
import '../models/player_result.dart';

/// A running game: the question timer, turns in pass-and-play, and saving the
/// result. It outlives screen rotation, so nothing is lost.
class GameViewModel extends ChangeNotifier {
  GameViewModel(this.setup, {required this.onFinished}) {
    final players = setup.playerNames.isEmpty ? 1 : setup.playerNames.length;
    final perPlayer = setup.questions.length ~/ players;
    _sessions = [
      for (var player = 0; player < players; player++)
        GameSession(
          setup.questions.sublist(player * perPlayer, (player + 1) * perPlayer),
        ),
    ];
  }

  final GameSetup setup;

  /// Saves the result of a game that is kept in history.
  final Future<void> Function(MatchRecord match) onFinished;

  late final List<GameSession> _sessions;
  final _results = <PlayerResult>[];
  int _player = 0;
  int _secondsLeft = GameRules.secondsPerQuestion;
  DateTime? _deadline;
  Timer? _timer;
  bool _isFinished = false;

  GameSession get session => _sessions[_player];
  int get secondsLeft => _secondsLeft;
  bool get isFinished => _isFinished;
  List<PlayerResult> get results => List.unmodifiable(_results);

  String get playerName =>
      setup.playerNames.isEmpty ? '' : setup.playerNames[_player];

  /// True between turns, while the phone changes hands.
  bool get isWaitingForPlayer =>
      !_isFinished && session.state == GameState.setup;

  void startTurn() {
    session.start();
    if (session.state == GameState.playing) _startClock();
    notifyListeners();
  }

  void answer(int option) {
    _readClock();
    if (_secondsLeft == 0) return _timeOut();
    session.answer(option, secondsLeft: _secondsLeft);
    if (session.isAnswered) _timer?.cancel();
    notifyListeners();
  }

  void useFiftyFifty() {
    session.useFiftyFifty();
    notifyListeners();
  }

  void skip() {
    _readClock();
    if (!session.canSkip) return;
    session.skip(secondsLeft: _secondsLeft);
    _moveOn();
  }

  void next() {
    // A second tap after the last question must not save the game again.
    if (_isFinished || !session.isAnswered) return;
    session.next();
    _moveOn();
  }

  void _moveOn() {
    if (session.state == GameState.finished) {
      _endTurn();
    } else {
      _startClock();
    }
    notifyListeners();
  }

  void _endTurn() {
    _timer?.cancel();
    final match = MatchRecord(
      id: setup.matchId ?? newId(),
      category: setup.category,
      difficulty: setup.difficulty,
      mode: setup.mode,
      completedAt: clock.now(),
      score: session.score,
      answers: session.answers,
    );
    _results.add(PlayerResult(name: playerName, match: match));

    if (_player < _sessions.length - 1) {
      _player++;
      _secondsLeft = GameRules.secondsPerQuestion;
      return;
    }
    _isFinished = true;
    // Pass-and-play is shared between people, so it is not anyone's history.
    if (setup.mode != GameMode.passAndPlay) {
      unawaited(onFinished(match));
    }
  }

  // The time left comes from a deadline, so leaving the app does not stop it.
  void _startClock() {
    _timer?.cancel();
    _deadline = clock.now().add(
      const Duration(seconds: GameRules.secondsPerQuestion),
    );
    _secondsLeft = GameRules.secondsPerQuestion;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _readClock();
      if (_secondsLeft == 0) {
        _timeOut();
      } else {
        notifyListeners();
      }
    });
  }

  void _readClock() {
    if (_deadline == null || session.isAnswered) return;
    final milliseconds = _deadline!.difference(clock.now()).inMilliseconds;
    _secondsLeft = (milliseconds / 1000).ceil().clamp(
      0,
      GameRules.secondsPerQuestion,
    );
  }

  void _timeOut() {
    _timer?.cancel();
    session.timeOut();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
