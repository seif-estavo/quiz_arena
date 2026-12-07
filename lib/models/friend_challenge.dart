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
  });

  final String id;
  final String friendNickname;
  final String category;
  final String difficulty;
  final int questionCount;
  final bool isReceived;
  final ChallengeStatus status;
  final int? yourScore;
  final int? friendScore;
}
