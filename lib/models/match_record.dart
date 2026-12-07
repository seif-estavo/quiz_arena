import 'game_mode.dart';
import 'match_answer.dart';

class MatchRecord {
  MatchRecord({
    required this.id,
    required this.category,
    required this.difficulty,
    required this.mode,
    required this.completedAt,
    required this.score,
    required List<MatchAnswer> answers,
  }) : answers = List.unmodifiable(answers);

  final String id;
  final String category;
  final String difficulty;
  final GameMode mode;
  final DateTime completedAt;
  final int score;
  final List<MatchAnswer> answers;

  int get correctCount => answers.where((answer) => answer.isCorrect).length;

  int get totalSeconds =>
      answers.fold(0, (total, answer) => total + answer.timeTakenSeconds);

  double get accuracyPercent =>
      answers.isEmpty ? 0 : correctCount / answers.length * 100;
}
