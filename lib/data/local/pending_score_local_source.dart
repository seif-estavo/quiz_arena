import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../models/game_mode.dart';

/// A finished result that has not reached the cloud yet.
class PendingScore {
  const PendingScore({
    required this.matchId,
    required this.mode,
    required this.score,
    required this.totalSeconds,
    required this.completedAt,
  });

  final String matchId;
  final GameMode mode;
  final int score;
  final int totalSeconds;
  final DateTime completedAt;
}

/// The upload queue. It is the app's own, so results survive being offline
/// and the app being closed.
class PendingScoreLocalSource {
  PendingScoreLocalSource(this._db);

  final Database _db;

  /// Only the results of this account, oldest first. Another account signed in
  /// on the same phone never uploads them.
  Future<List<PendingScore>> pendingFor(String uid) async {
    final rows = await _db.rawQuery(
      '''
      SELECT m.id, m.mode, m.score, m.completed_at,
             COALESCE(SUM(a.time_taken_seconds), 0) AS total_seconds
      FROM pending_scores q
      JOIN matches m ON m.id = q.match_id
      JOIN players p ON p.id = m.player_id
      LEFT JOIN match_answers a ON a.match_id = m.id
      WHERE p.firebase_uid = ?
      GROUP BY m.id
      ORDER BY m.completed_at''',
      [uid],
    );
    return [
      for (final row in rows)
        PendingScore(
          matchId: row['id'] as String,
          mode: GameMode.values.byName(row['mode'] as String),
          score: row['score'] as int,
          totalSeconds: row['total_seconds'] as int,
          completedAt: DateTime.fromMillisecondsSinceEpoch(
            row['completed_at'] as int,
          ),
        ),
    ];
  }

  /// Called only after the cloud has confirmed the write.
  Future<void> markUploaded(String matchId) =>
      _db.delete('pending_scores', where: 'match_id = ?', whereArgs: [matchId]);

  Future<void> markFailed(String matchId, Object error) => _db.rawUpdate(
    'UPDATE pending_scores SET attempts = attempts + 1, last_error = ? '
    'WHERE match_id = ?',
    ['$error', matchId],
  );
}
