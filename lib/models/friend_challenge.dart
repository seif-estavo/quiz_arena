import 'trivia_question.dart';

enum ChallengeStatus { pending, completed }

class FriendChallenge {
  const FriendChallenge({
    required this.id,
    required this.friendNickname,
    required this.category,
    required this.difficulty,
    required this.questionCount,
    required this.isReceived,
    required this.status,
    this.yourScore,
    this.friendScore,
    this.yourSeconds,
    this.friendSeconds,
    this.questions = const [],
  });

  final String id;
  final String friendNickname;
  final String category;
  final String difficulty;
  final int questionCount;
  final bool isReceived;

  /// Completed once both players have a result.
  final ChallengeStatus status;
  final int? yourScore;
  final int? friendScore;
  final int? yourSeconds;
  final int? friendSeconds;

  /// The exact questions both players answer.
  final List<TriviaQuestion> questions;
}
