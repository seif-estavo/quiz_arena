import '../../models/match_record.dart';

abstract class MatchRepository {
  /// Stores the match and its answers, and queues the score for upload.
  /// Either all of it is saved or none of it.
  ///
  /// Saving the same [MatchRecord.id] again must not count it twice.
  Future<void> saveFinishedMatch(MatchRecord match, {required String playerId});

  /// The player's matches, newest first.
  Future<List<MatchRecord>> getHistory(String playerId);
}
