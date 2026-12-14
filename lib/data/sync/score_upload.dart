import '../local/pending_score_local_source.dart';
import 'sync_coordinator.dart';

/// Sends each queued result and removes it once the cloud has it. One that
/// fails stays queued and does not hold back the others.
SyncTask uploadScores(
  PendingScoreLocalSource queue,
  Future<void> Function(String uid, PendingScore result) send,
) {
  return (uid) async {
    Object? failure;
    for (final result in await queue.pendingFor(uid)) {
      try {
        await send(uid, result);
        await queue.markUploaded(result.matchId);
      } catch (error) {
        failure = error;
        await queue.markFailed(result.matchId, error);
      }
    }
    if (failure != null) throw failure;
  };
}
