import '../../models/friend_challenge.dart';
import '../../models/trivia_question.dart';

abstract class ChallengeRepository {
  Future<void> send({
    required String fromUid,
    required String toNickname,
    required String category,
    required String difficulty,
    required List<TriviaQuestion> questions,
  });

  /// Sent and received challenges, newest first, updating as they change.
  Stream<List<FriendChallenge>> watch(String uid);

  /// Only the first result of a player is kept.
  Future<void> submitResult({
    required String challengeId,
    required String uid,
    required int score,
    required int seconds,
  });
}
