import 'game_mode.dart';

class GameSetup {
  GameSetup({
    required this.mode,
    required this.category,
    required this.difficulty,
    required this.questionCount,
    List<String> playerNames = const [],
  }) : playerNames = List.unmodifiable(playerNames);

  final GameMode mode;
  final String category;
  final String difficulty;
  final int questionCount;
  final List<String> playerNames;
}
