import '../models/friend_challenge.dart';

/// Something about a challenge worth telling the player once.
class ChallengeEvent {
  const ChallengeEvent({
    required this.key,
    required this.challengeId,
    required this.title,
    required this.body,
  });

  /// Remembered, so the same news is not shown twice.
  final String key;
  final String challengeId;
  final String title;
  final String body;
}

List<ChallengeEvent> newChallengeEvents(
  List<FriendChallenge> challenges,
  Set<String> shown,
) {
  return [
    for (final challenge in challenges) ...[
      if (challenge.isReceived &&
          challenge.yourScore == null &&
          !shown.contains('received:${challenge.id}'))
        ChallengeEvent(
          key: 'received:${challenge.id}',
          challengeId: challenge.id,
          title: '${challenge.friendNickname} challenged you',
          body: '${challenge.category}, ${challenge.questionCount} questions',
        ),
      if (challenge.status == ChallengeStatus.completed &&
          !shown.contains('result:${challenge.id}'))
        ChallengeEvent(
          key: 'result:${challenge.id}',
          challengeId: challenge.id,
          title: 'Challenge result is ready',
          body: 'You and ${challenge.friendNickname} have both played.',
        ),
    ],
  ];
}
