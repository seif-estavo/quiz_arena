import 'game_mode.dart';
import 'trivia_question.dart';

class GameSetup {
  GameSetup({
    required this.mode,
    required this.category,
    required this.difficulty,
    required this.questionCount,
    List<String> playerNames = const [],
    List<TriviaQuestion> questions = const [],
    this.matchId,
  }) : playerNames = List.unmodifiable(playerNames),
       questions = List.unmodifiable(questions);

  final GameMode mode;
  final String category;
  final String difficulty;
  final int questionCount;
  final List<String> playerNames;

  /// Set for games that may be played only once, such as a challenge.
  final String? matchId;

  /// Loaded before the game starts. In pass-and-play each player gets an
  /// equal share, in order.
  final List<TriviaQuestion> questions;
}
