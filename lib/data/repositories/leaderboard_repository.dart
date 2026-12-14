import '../../models/leaderboard_entry.dart';

abstract class LeaderboardRepository {
  /// Keeps [score] on the global board and on the board of the week it was
  /// played, but only where it beats the player's saved best. Sending the same
  /// result again therefore changes nothing.
  Future<void> submit({
    required String uid,
    required String matchId,
    required int score,
    required DateTime completedAt,
  });

  /// The best scores of one board, highest first.
  Future<List<LeaderboardEntry>> top(String board);
}
