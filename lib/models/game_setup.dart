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
  }) : playerNames = List.unmodifiable(playerNames),
       questions = List.unmodifiable(questions);

  final GameMode mode;
  final String category;
  final String difficulty;
  final int questionCount;
  final List<String> playerNames;

  /// Loaded before the game starts. Empty in layout previews.
  final List<TriviaQuestion> questions;
}
