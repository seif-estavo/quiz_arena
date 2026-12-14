import 'package:quiz_arena/models/friend_challenge.dart';

class SampleChallenges {
  // Display fixtures only; no questions have been sent to another player.
  static const records = [
    FriendChallenge(
      id: 'sample-received-pending',
      friendNickname: 'Mona',
      category: 'General Knowledge',
      difficulty: 'Easy',
      questionCount: 10,
      isReceived: true,
      status: ChallengeStatus.pending,
    ),
    FriendChallenge(
      id: 'sample-received-completed',
      friendNickname: 'Omar',
      category: 'Science',
      difficulty: 'Medium',
      questionCount: 10,
      isReceived: true,
      status: ChallengeStatus.completed,
      yourScore: 800,
      friendScore: 750,
    ),
    FriendChallenge(
      id: 'sample-sent-pending',
      friendNickname: 'Nour',
      category: 'History',
      difficulty: 'Hard',
      questionCount: 5,
      isReceived: false,
      status: ChallengeStatus.pending,
    ),
    FriendChallenge(
      id: 'sample-sent-completed',
      friendNickname: 'Mona',
      category: 'Sports',
      difficulty: 'Easy',
      questionCount: 10,
      isReceived: false,
      status: ChallengeStatus.completed,
      yourScore: 600,
      friendScore: 700,
    ),
  ];
}
