import 'package:quiz_arena/data/repositories/challenge_repository.dart';
import 'package:quiz_arena/data/repositories/leaderboard_repository.dart';
import 'package:quiz_arena/data/repositories/pack_repository.dart';
import 'package:quiz_arena/data/repositories/match_repository.dart';
import 'package:quiz_arena/models/cloud_failure.dart';
import 'package:quiz_arena/models/friend_challenge.dart';
import 'package:quiz_arena/models/question_pack.dart';
import 'package:quiz_arena/models/trivia_question.dart';
import 'package:quiz_arena/models/leaderboard_entry.dart';
import 'package:quiz_arena/models/match_record.dart';

/// Behaves like the cloud: keeps the best score of each match owner.
class FakeLeaderboardRepository implements LeaderboardRepository {
  final best = <String, int>{};
  final submitted = <String>[];
  bool online = true;

  /// The write reaches the cloud but the answer is lost on the way back.
  bool loseAnswer = false;

  @override
  Future<void> submit({
    required String uid,
    required String matchId,
    required int score,
    required DateTime completedAt,
  }) async {
    if (!online) throw const CloudFailure('No internet connection.');
    submitted.add(matchId);
    if (score > (best[uid] ?? -1)) best[uid] = score;
    if (loseAnswer) throw const CloudFailure('No internet connection.');
  }

  @override
  Future<List<LeaderboardEntry>> top(String board) async => [
    for (final entry in best.entries)
      LeaderboardEntry(nickname: entry.key, score: entry.value),
  ];
}

/// Match history kept in memory, standing in for SQLite.
class FakeMatchRepository implements MatchRepository {
  final saved = <String, List<MatchRecord>>{};

  @override
  Future<void> saveFinishedMatch(
    MatchRecord match, {
    required String playerId,
  }) async {
    final matches = saved.putIfAbsent(playerId, () => []);
    if (matches.every((other) => other.id != match.id)) {
      matches.insert(0, match);
    }
  }

  @override
  Future<List<MatchRecord>> getHistory(String playerId) async => [
    ...?saved[playerId],
  ];
}

class FakeChallengeRepository implements ChallengeRepository {
  List<FriendChallenge> challenges = [];
  final sentTo = <String>[];

  @override
  Future<void> send({
    required String fromUid,
    required String toNickname,
    required String category,
    required String difficulty,
    required List<TriviaQuestion> questions,
  }) async => sentTo.add(toNickname);

  @override
  Stream<List<FriendChallenge>> watch(String uid) => Stream.value(challenges);

  @override
  Future<void> submitResult({
    required String challengeId,
    required String uid,
    required int score,
    required int seconds,
  }) async {}
}

class FakePackRepository implements PackRepository {
  final saved = <QuestionPack>[];

  @override
  Future<List<QuestionPack>> myPacks(String playerId) async => [...saved];

  @override
  Future<List<QuestionPack>> community() async => [];

  @override
  Future<void> save(QuestionPack pack, {required String playerId}) async {
    saved
      ..removeWhere((other) => other.id == pack.id)
      ..add(pack);
  }

  @override
  Future<void> download(QuestionPack pack) async => saved.add(pack);
}
